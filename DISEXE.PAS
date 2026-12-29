{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/dev-cools)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2 (-Mtp))
  @description: DISEXE - desassembleur de fichiers .EXE (MZ DOS 16 bits
                et PE 32 bits) qui produit un source .ASM (syntaxe MASM),
                porte de DISEXE.PAS du depot DEV-COOLS pour OS2-Zero.
  @license: MIT
}

{ ================================================================
  DISEXE.PAS - Desassembleur de fichiers EXE (MZ et PE)
  ================================================================

  Commande en mode texte (Fenetre OS/2, plein ecran OS/2 ou CMD.EXE),
  venue du depot DEV-COOLS (DISEXE.PAS) et portee pour OS2-Zero. Elle
  lit un executable et ecrit un fichier .ASM qu'on peut relire ou
  modifier :

    - MZ (MS-DOS, 16 bits) : l'image chargee (apres l'en-tete) est
      relogee comme le ferait DOS (table de relogement MZ), puis
      desassemblee en 8086/80286/80386 ; le point d'entree CS:IP et la
      pile SS:SP sont notes en tete ;
    - PE (Win32, et donc les .EXE et .DLL d'OS2-Zero produits par
      OS2PC) : les sections sont placees a leur RVA, les importations
      (IAT) et les exportations deviennent des EXTRN et PUBLIC, les
      relogements de base sont lus ; la section de code qui contient le
      point d'entree est desassemblee en 32 bits.

  Syntaxe : DISEXE [options] fichier.exe

    -16, -32          force le mode 16 bits (DOS) ou 32 bits (PE)
    -o fichier        fichier .ASM de sortie (aussi /O:fichier)
    -map fichier      lit un fichier .MAP (adresse nom) pour nommer les
                      sous-programmes (aussi /MAP:fichier)
    -v                mode detaille (en-tetes, labels, references)
    -hex              octets de chaque instruction en commentaire
    -h, /?            aide

  Les options s'ecrivent avec - ou / et sans egard a la casse.

  Analyse :
    1. flux de controle : balayage lineaire de la section de code (PE)
       ou du module (MZ) ; chaque CALL relatif cree un sous-programme
       sub_xxxx, chaque saut une etiquette loc_xxxx, avec references
       croisees ;
    2. procedures : recherche des prologues PUSH BP/EBP + MOV BP,SP ;
    3. discrimination code/donnees : chaque etiquette est suivie jusqu'a
       un saut inconditionnel ou un retour ; les octets jamais atteints
       deviennent des donnees (DB), les chaines ASCII et Pascal, les
       tables de saut et le remplissage (NOP, INT 3, 00h) sont reconnus ;
    4. ecriture du .ASM : directives (.MODEL SMALL ou .386/.MODEL FLAT),
       EXTRN/PUBLIC, code avec annotations (fonctions DOS de INT 21h,
       role des fonctions importees), donnees, rapport final.

  Adaptations du portage (OS2-Zero) :
    - OS2PC (-COS2) et Free Pascal (-Mtp, essais sous Linux) : la meme
      source, sans unite ; sous Free Pascal les fichiers texte sont
      ecrits avec CR LF comme sous OS/2, si bien que le .ASM produit
      sous Linux est identique octet pour octet a celui d'OS2-Zero ;
    - nouveau decodeur d'instructions (voir plus bas) : 8086 a P6, x87,
      prefixes (segment, 66h, 67h, REP, LOCK), ModR/M et SIB, formes
      'BYTE PTR' et 'DS:[adresse]' de MASM ;
    - un PE est analyse depuis le debut de sa section de code (les
      procedures placees avant le point d'entree ont maintenant leurs
      etiquettes de saut) et un MZ depuis le debut du module ;
    - si le .ASM ne peut pas etre cree a cote du programme (CD-ROM), il
      est ecrit dans le repertoire courant, puis en D:\ ou C:\ ; le
      nom choisi est affiche ;
    - options aussi en forme OS/2 (/O:, /MAP:, /V, /HEX, /?), sans
      argument la commande affiche l'aide ;
    - messages en francais avec les accents de la page de code 850.

  Code de retour : 0 si le .ASM est produit, 1 si le fichier ne peut
  pas etre lu ou n'est pas un EXE, 2 si le .ASM ne peut pas etre cree.

  Limites : un PE de plus de 16 Mo n'est pas charge ; les instructions
  MMX/SSE ne sont pas decodees (DB) ; le .ASM est fait pour etre lu,
  il n'est pas garanti reassemblable tel quel.
  ================================================================ }

Program DISEXE;

{$IFDEF FPC}
 {$MODE TP}
 {$H-}
{$ENDIF}

{$A-}
{$R-,S-,I-}

{$IFDEF OS2PC}
{ Programmes compresses d'OS2-Zero (format OS2Z de MKZEXE) : le noyau lit
  le programme d'origine (KrnTaskCtl 131 : compresse ? ; 130 : lire a une
  position donnee ; 132 : rendre la copie decompressee) }
Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
{$ENDIF}

{ Aucune unite : tout est dans ce fichier (OS2PC et Free Pascal). }

{ ============================================================
  CONSTANTES GLOBALES
  ============================================================ }
Const
  DISEXE_VERSION = '1.0';
  DISEXE_DATE    = '2026-03-24';

  { Signature MZ pour les fichiers EXE DOS }
  MZ_SIGNATURE   = $5A4D;  { 'MZ' }
  ZM_SIGNATURE   = $4D5A;  { 'ZM' variante }

  { Signature PE pour les fichiers Windows 32 bits }
  PE_SIGNATURE   = $00004550;  { 'PE\0\0' }

  { Machine types pour IMAGE_FILE_HEADER }
  IMAGE_FILE_MACHINE_I386 = $014C;

  { Magic pour IMAGE_OPTIONAL_HEADER }
  PE32_MAGIC     = $010B;  { PE32 (32 bits) }

  { Section characteristics flags }
  IMAGE_SCN_CNT_CODE               = $00000020;
  IMAGE_SCN_CNT_INITIALIZED_DATA   = $00000040;
  IMAGE_SCN_CNT_UNINITIALIZED_DATA = $00000080;
  IMAGE_SCN_MEM_EXECUTE            = $20000000;
  IMAGE_SCN_MEM_READ               = $40000000;
  IMAGE_SCN_MEM_WRITE              = LongInt($80000000); { cast requis : depasse LongInt signe }

  { Types de relogement PE (Base Relocation) }
  IMAGE_REL_BASED_ABSOLUTE = 0;   { padding, ignorer }
  IMAGE_REL_BASED_HIGHLOW  = 3;   { ajuster un DWORD 32 bits }

  { Limites des tableaux internes }
  MAX_SECTIONS   = 64;
  MAX_IMPORTS    = 4096;
  MAX_EXPORTS    = 4096;
  MAX_RELOCS     = 65536;
  MAX_LABELS     = 65536;
  MAX_XREFS      = 65536;
  BUFFER_SIZE    = 65536;

  { Nombre d'entrees dans le DataDirectory PE }
  MAX_DATA_DIRS  = 16;

  { Taille maximale de l'image en memoire (16 Mo) }
  MAX_IMAGE_SIZE = 16 * 1024 * 1024;

{ ============================================================
  TYPES
  ============================================================ }
Type
  TString = String;

  { Tampon dynamique pour l'image en memoire }
  TByteArray = Array[0..($7FFFFFFF - 1)] Of Byte;
  PByteArray = ^TByteArray;

  { Entete MZ (DOS EXE header - 28 octets minimum) }
  TMZHeader = Record
    Signature    : Word;    { $5A4D = 'MZ' }
    LastPageSize : Word;    { octets dans la derniere page }
    PageCount    : Word;    { nombre de pages de 512 octets }
    RelocCount   : Word;    { nombre d'entrees de relogement }
    HeaderSize   : Word;    { taille de l'entete en paragraphes (16 octets) }
    MinAlloc     : Word;    { paragraphes minimum requis }
    MaxAlloc     : Word;    { paragraphes maximum requis }
    InitSS       : Word;    { valeur initiale de SS }
    InitSP       : Word;    { valeur initiale de SP }
    Checksum     : Word;    { somme de controle }
    InitIP       : Word;    { valeur initiale de IP }
    InitCS       : Word;    { valeur initiale de CS }
    RelocOfs     : Word;    { offset de la table de relogement }
    OverlayNum   : Word;    { numero d'overlay }
  End;

  { Entete PE - IMAGE_FILE_HEADER (20 octets) }
  TPEFileHeader = Record
    Machine              : Word;
    NumberOfSections     : Word;
    TimeDateStamp        : LongInt;
    PointerToSymbolTable : LongInt;
    NumberOfSymbols      : LongInt;
    SizeOfOptionalHeader : Word;
    Characteristics      : Word;
  End;

  { Entete PE - IMAGE_OPTIONAL_HEADER32 (premiers champs) }
  TPEOptionalHeader = Record
    Magic                : Word;
    MajorLinkerVersion   : Byte;
    MinorLinkerVersion   : Byte;
    SizeOfCode           : LongInt;
    SizeOfInitializedData   : LongInt;
    SizeOfUninitializedData : LongInt;
    AddressOfEntryPoint  : LongInt;
    BaseOfCode           : LongInt;
    BaseOfData           : LongInt;
    ImageBase            : LongInt;
    SectionAlignment     : LongInt;
    FileAlignment        : LongInt;
    MajorOSVersion       : Word;
    MinorOSVersion       : Word;
    MajorImageVersion    : Word;
    MinorImageVersion    : Word;
    MajorSubsysVersion   : Word;
    MinorSubsysVersion   : Word;
    Win32VersionValue    : LongInt;
    SizeOfImage          : LongInt;
    SizeOfHeaders        : LongInt;
    CheckSum             : LongInt;
    Subsystem            : Word;
    DllCharacteristics   : Word;
    SizeOfStackReserve   : LongInt;
    SizeOfStackCommit    : LongInt;
    SizeOfHeapReserve    : LongInt;
    SizeOfHeapCommit     : LongInt;
    LoaderFlags          : LongInt;
    NumberOfRvaAndSizes  : LongInt;
  End;

  { Entree du DataDirectory PE (8 octets) }
  TDataDirectory = Record
    VirtualAddress : LongInt;
    Size           : LongInt;
  End;

  { Section PE - IMAGE_SECTION_HEADER (40 octets) }
  TPESectionHeader = Record
    Name            : Array[0..7] Of Char;
    VirtualSize     : LongInt;
    VirtualAddress  : LongInt;
    SizeOfRawData   : LongInt;
    PointerToRawData: LongInt;
    PointerToRelocs : LongInt;
    PointerToLineNums : LongInt;
    NumberOfRelocs  : Word;
    NumberOfLineNums: Word;
    Characteristics : LongInt;
  End;

  { Entree de relogement DOS (segment:offset) }
  TMZReloc = Record
    Offset  : Word;
    Segment : Word;
  End;

  { Information de label/symbole }
  TLabelInfo = Record
    Address  : LongInt;   { adresse dans l'image }
    Name     : TString;   { nom du label }
    IsProc   : Boolean;   { est-ce un sous-programme ? }
    IsImport : Boolean;   { est-ce un import ? }
    IsExport : Boolean;   { est-ce un export ? }
  End;

  { Reference croisee }
  TXRef = Record
    FromAddr : LongInt;   { adresse source }
    ToAddr   : LongInt;   { adresse cible }
    IsCall   : Boolean;   { CALL (True) ou JMP/Jcc (False) }
  End;

  { Entree d'importation PE }
  TImportEntry = Record
    DLLName   : TString;    { nom de la DLL }
    FuncName  : TString;    { nom de la fonction (vide si par ordinal) }
    IATAddr   : LongInt;    { RVA de l'entree IAT }
    Hint      : Word;       { hint index }
    Ordinal   : Word;       { ordinal (si importation par ordinal) }
    ByOrdinal : Boolean;    { True si importation par ordinal }
  End;

  { Entree d'exportation PE }
  TExportEntry = Record
    FuncName  : TString;    { nom de la fonction (vide si par ordinal seul) }
    Ordinal   : Word;       { ordinal de la fonction }
    FuncRVA   : LongInt;    { RVA de la fonction }
    HasName   : Boolean;    { True si la fonction a un nom }
  End;

  { Entree de relogement PE }
  TPERelocEntry = Record
    Address   : LongInt;    { RVA de l'adresse a reloger }
    RelocType : Byte;       { type de relogement (0=ABS, 3=HIGHLOW) }
  End;

Var
  { Fichiers }
  InputFileName  : TString;
  OutputFileName : TString;
  MapFileName    : TString;
  InFile         : File;
  OutFile        : Text;

  { Options }
  OptForce16     : Boolean;   { forcer mode 16 bits }
  OptForce32     : Boolean;   { forcer mode 32 bits }
  OptVerbose     : Boolean;   { mode verbose }
  OptHex         : Boolean;   { inclure octets hex en commentaire }
  OptUseMap      : Boolean;   { utiliser un fichier .MAP }

  { Entetes }
  MZHeader       : TMZHeader;
  PEFileHeader   : TPEFileHeader;
  PEOptHeader    : TPEOptionalHeader;
  IsPEFile       : Boolean;   { True si fichier PE detecte }
  PEOffset       : LongInt;   { offset de la signature PE }
  DataDirs       : Array[0..MAX_DATA_DIRS - 1] Of TDataDirectory;

  { Sections }
  Sections       : Array[0..MAX_SECTIONS - 1] Of TPESectionHeader;
  SectionCount   : Integer;

  { Image en memoire }
  ImageBuffer    : PByteArray;  { tampon de l'image en memoire }
  {$IFDEF OS2PC}
  ZComp          : Boolean;     { programme compresse (OS2Z) }
  ZName          : Array[0..259] Of Byte;
  ZBlk           : Array[0..3] Of LongInt;
  {$ENDIF}
  ImageSize      : LongInt;
  EntryCS        : Word;        { CS du point d'entree }
  EntryIP        : Word;        { IP du point d'entree }
  EntrySS        : Word;        { SS initial }
  EntrySP        : Word;        { SP initial }
  BaseSegment    : Word;        { segment de base pour relogement }
  PEEntryPointRVA : LongInt;    { RVA du point d'entree PE 32 bits }

  { Labels et references croisees }
  Labels         : Array[0..MAX_LABELS - 1] Of TLabelInfo;
  LabelCount     : LongInt;
  XRefs          : Array[0..MAX_XREFS - 1] Of TXRef;
  XRefCount      : LongInt;

  { Statistiques }
  InstrCount     : LongInt;  { nombre d'instructions desassemblees }
  ProcCount      : LongInt;  { nombre de sous-programmes detectes }
  DataBytes      : LongInt;  { nombre d'octets de donnees }
  ImportCount    : LongInt;  { nombre d'imports }
  ExportCount    : LongInt;  { nombre d'exports }
  Imports        : Array[0..MAX_IMPORTS - 1] Of TImportEntry;
  ExportList     : Array[0..MAX_EXPORTS - 1] Of TExportEntry;
  ExportDLLName  : TString;   { nom de la DLL exportee }
  IterI          : Integer;  { variable d'iteration generale }

  { Relogements DOS MZ }
  MZRelocs       : Array[0..MAX_RELOCS - 1] Of TMZReloc;
  MZRelocCount   : LongInt;  { nombre d'entrees de relogement lues }
  RelocFlags     : PByteArray; { 1 octet par octet de l'image : 1 = position relogee }

  { Relogements PE }
  PERelocs       : Array[0..MAX_RELOCS - 1] Of TPERelocEntry;
  PERelocCount   : LongInt;  { nombre d'entrees de relogement PE }

  { Discrimination code/donnees }
  ByteFlags      : PByteArray; { 1 octet par octet de l'image : BF_xxx }
  StringCount    : LongInt;  { nombre de chaines ASCII detectees }
  StringRefCount : LongInt;  { immediats MOV resolus vers des chaines }
  JumpTblCount   : LongInt;  { nombre de tables de saut detectees }
  CodeStart      : LongInt;  { debut de la zone de code analysee }
  CodeEnd        : LongInt;  { fin de la zone de code analysee }

{ ============================================================
  FONCTIONS UTILITAIRES
  ============================================================ }

Function UpCaseStr(S : TString) : TString;
Var
 I : Integer;
Begin
 For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
 UpCaseStr := S;
End;

Function HexByte(B : Byte) : TString;
Const
 HexDigits : Array[0..15] Of Char = '0123456789ABCDEF';
Begin
 HexByte := HexDigits[B Shr 4] + HexDigits[B And $0F];
End;

Function HexWord(W : Word) : TString;
Begin
 HexWord := HexByte(Hi(W)) + HexByte(Lo(W));
End;

Function HexDWord(D : LongInt) : TString;
Begin
 HexDWord := HexWord(Word(D Shr 16)) + HexWord(Word(D And $FFFF));
End;

{ HexH - Nombre hexadecimal de N chiffres en syntaxe MASM : suffixe h,
  precede d'un 0 s'il commence par une lettre (0FFh et non FFh) }
Function HexH(V : LongInt; N : Byte) : TString;
Const
 Digits : String[16] = '0123456789ABCDEF';
Var
 S : TString;
 I : Integer;
Begin
 S := '';
 For I := N - 1 DownTo 0 Do
  S := S + Digits[((V Shr (I * 4)) And 15) + 1];
 If S[1] > '9' Then S := '0' + S;
 HexH := S + 'h';
End;

Function ChangeFileExt(Const FileName, NewExt : TString) : TString;
Var
 I : Integer;
 Base : TString;
Begin
 Base := FileName;
 For I := Length(FileName) DownTo 1 Do Begin
  If FileName[I] = '.' Then Begin
   Base := Copy(FileName, 1, I - 1);
   Break;
  End;
  If (FileName[I] = '\') Or (FileName[I] = '/') Then Break;
 End;
 ChangeFileExt := Base + NewExt;
End;

{ NameOnly - Nom de fichier sans son repertoire }
Function NameOnly(Const S : TString) : TString;
Var
 I : Integer;
Begin
 I := Length(S);
 While (I > 0) And Not (S[I] In ['\', '/', ':']) Do Dec(I);
 NameOnly := Copy(S, I + 1, 255);
End;

{ OutCandidate - Emplacements essayes pour le fichier de sortie : le nom
  demande, puis le repertoire courant, puis D:\ et C:\ }
Function OutCandidate(Const S : TString; K : Integer) : TString;
Begin
 Case K Of
  0 : OutCandidate := S;
  1 : OutCandidate := NameOnly(S);
  2 : OutCandidate := 'D:\' + NameOnly(S);
 Else
  OutCandidate := 'C:\' + NameOnly(S);
 End;
End;

Function OutLast : Integer;
Begin
 {$IFDEF UNIX}
 OutLast := 1;
 {$ELSE}
 OutLast := 3;
 {$ENDIF}
End;

Function IntToStr(N : LongInt) : TString;
Var
 S : TString;
Begin
 Str(N, S);
 IntToStr := S;
End;

Function FileExists(Const FileName : TString) : Boolean;
Var
 F : File;
Begin
 Assign(F, FileName);
 Reset(F, 1);
 If IOResult = 0 Then Begin
  Close(F);
  FileExists := True;
 End Else
  FileExists := False;
End;

Function GetSectionName(Const Hdr : TPESectionHeader) : TString;
Var
 I : Integer;
 S : TString;
Begin
 S := '';
 For I := 0 To 7 Do Begin
  If Hdr.Name[I] = #0 Then Break;
  S := S + Hdr.Name[I];
 End;
 GetSectionName := S;
End;

Function SectionFlagsStr(Chars : LongInt) : TString;
Var
 S : TString;
Begin
 S := '';
 If (Chars And IMAGE_SCN_CNT_CODE) <> 0 Then S := S + 'CODE ';
 If (Chars And IMAGE_SCN_CNT_INITIALIZED_DATA) <> 0 Then S := S + 'IDATA ';
 If (Chars And IMAGE_SCN_CNT_UNINITIALIZED_DATA) <> 0 Then S := S + 'UDATA ';
 If (Chars And IMAGE_SCN_MEM_EXECUTE) <> 0 Then S := S + 'EXEC ';
 If (Chars And IMAGE_SCN_MEM_READ) <> 0 Then S := S + 'READ ';
 If (Chars And IMAGE_SCN_MEM_WRITE) <> 0 Then S := S + 'WRITE ';
 If S = '' Then S := '-';
 SectionFlagsStr := S;
End;

{ ============================================================
  FONCTIONS D'ACCES A L'IMAGE EN MEMOIRE
  ============================================================ }

Function ReadImageByte(RVA : LongInt) : Byte;
Begin
 If (RVA >= 0) And (RVA < ImageSize) And (ImageBuffer <> Nil) Then
  ReadImageByte := ImageBuffer^[RVA]
 Else
  ReadImageByte := 0;
End;

Function ReadImageWord(RVA : LongInt) : Word;
Begin
 If (RVA >= 0) And (RVA + 1 < ImageSize) And (ImageBuffer <> Nil) Then
  ReadImageWord := ImageBuffer^[RVA] Or (Word(ImageBuffer^[RVA + 1]) Shl 8)
 Else
  ReadImageWord := 0;
End;

Function ReadImageDWord(RVA : LongInt) : LongInt;
Begin
 If (RVA >= 0) And (RVA + 3 < ImageSize) And (ImageBuffer <> Nil) Then
  ReadImageDWord := LongInt(ImageBuffer^[RVA])
                 Or (LongInt(ImageBuffer^[RVA + 1]) Shl 8)
                 Or (LongInt(ImageBuffer^[RVA + 2]) Shl 16)
                 Or (LongInt(ImageBuffer^[RVA + 3]) Shl 24)
 Else
  ReadImageDWord := 0;
End;

Function ReadImageString(RVA : LongInt) : TString;
Var
 S : TString;
 B : Byte;
Begin
 S := '';
 If (RVA >= 0) And (RVA < ImageSize) And (ImageBuffer <> Nil) Then Begin
  While (RVA < ImageSize) And (Length(S) < 255) Do Begin
   B := ImageBuffer^[RVA];
   If B = 0 Then Break;
   S := S + Chr(B);
   Inc(RVA);
  End;
 End;
 ReadImageString := S;
End;

{ ============================================================
  ANALYSE DU FLUX DE CONTROLE ET REFERENCES CROISEES
  ============================================================ }

{ AddLabel - Ajoute un label a la table des labels.
  Si l'adresse existe deja, ne fait rien (evite les doublons).
  Parametres :
    Addr   : adresse dans l'image
    AName  : nom du label (vide pour auto-generation)
    Proc   : True si c'est un sous-programme (cible de CALL)
    Imp    : True si c'est un import
    Exp    : True si c'est un export
  Retourne True si le label a ete ajoute, False si deja present ou table pleine. }
Function AddLabel(Addr : LongInt; AName : TString;
                  Proc, Imp, Exp : Boolean) : Boolean;
Var
  I : LongInt;
Begin
  { Verifier si l'adresse existe deja }
  For I := 0 To LabelCount - 1 Do Begin
    If Labels[I].Address = Addr Then Begin
      { Mettre a jour les flags si necessaire }
      If Proc Then Labels[I].IsProc := True;
      If Imp Then Labels[I].IsImport := True;
      If Exp Then Labels[I].IsExport := True;
      If (AName <> '') And (Labels[I].Name = '') Then
        Labels[I].Name := AName;
      AddLabel := False;
      Exit;
    End;
  End;
  { Verifier si la table est pleine }
  If LabelCount >= MAX_LABELS Then Begin
    AddLabel := False;
    Exit;
  End;
  { Ajouter le nouveau label }
  Labels[LabelCount].Address  := Addr;
  Labels[LabelCount].Name     := AName;
  Labels[LabelCount].IsProc   := Proc;
  Labels[LabelCount].IsImport := Imp;
  Labels[LabelCount].IsExport := Exp;
  Inc(LabelCount);
  AddLabel := True;
End;

{ FindLabel - Recherche un label par adresse.
  Retourne l'indice dans Labels[] ou -1 si non trouve. }
Function FindLabel(Addr : LongInt) : LongInt;
Var
  I : LongInt;
Begin
  For I := 0 To LabelCount - 1 Do Begin
    If Labels[I].Address = Addr Then Begin
      FindLabel := I;
      Exit;
    End;
  End;
  FindLabel := -1;
End;

{ AddXRef - Ajoute une reference croisee a la table.
  Parametres :
    FromA  : adresse source (adresse de l'instruction de branchement)
    ToA    : adresse cible (destination du saut/appel)
    IsCALL : True si c'est un CALL, False si c'est un JMP/Jcc/LOOP
  Retourne True si ajoute, False si table pleine. }
Function AddXRef(FromA, ToA : LongInt; IsCALL : Boolean) : Boolean;
Begin
  If XRefCount >= MAX_XREFS Then Begin
    AddXRef := False;
    Exit;
  End;
  XRefs[XRefCount].FromAddr := FromA;
  XRefs[XRefCount].ToAddr   := ToA;
  XRefs[XRefCount].IsCall   := IsCALL;
  Inc(XRefCount);
  AddXRef := True;
End;

{ SortLabels - Tri des labels par adresse croissante (tri a bulles simple). }
Procedure SortLabels;
Var
  I, J  : LongInt;
  Tmp   : TLabelInfo;
Begin
  For I := 0 To LabelCount - 2 Do
    For J := 0 To LabelCount - 2 - I Do
      If Labels[J].Address > Labels[J + 1].Address Then Begin
        Tmp := Labels[J];
        Labels[J] := Labels[J + 1];
        Labels[J + 1] := Tmp;
      End;
End;

{ SortXRefs - Tri des references croisees par adresse cible croissante. }
Procedure SortXRefs;
Var
  I, J : LongInt;
  Tmp  : TXRef;
Begin
  For I := 0 To XRefCount - 2 Do
    For J := 0 To XRefCount - 2 - I Do
      If XRefs[J].ToAddr > XRefs[J + 1].ToAddr Then Begin
        Tmp := XRefs[J];
        XRefs[J] := XRefs[J + 1];
        XRefs[J + 1] := Tmp;
      End;
End;

{ ============================================================
  DECODEUR D'INSTRUCTIONS x86 (portage OS2-Zero)
  ============================================================
  Le decodeur d'origine (tables d'opcodes TOpcodeEntry) se trompait
  sur l'ordre des operandes de LEA, sur la taille des operandes
  octets (88h MOV r/m8,r8 affiche avec EAX), sur l'adresse des
  immediats (MOV EAX,imm32 lu un octet trop tot), sur les formes
  C6h/C7h (MOV r/m,imm) et ignorait le coprocesseur x87 ; il est
  remplace par un decodeur pilote par des tables au format du manuel
  d'Intel, verifie instruction par instruction contre objdump sur
  les executables du CD d'OS2-Zero (meme longueur pour chaque
  instruction de OS2KRNL, SORT.EXE et MOUCALLS.DLL). }

Function FormatImmediateOperand(Value : LongWord;
                                Mode32 : Boolean) : TString; Forward;

Function XRead(A : LongInt) : Byte;
Begin
  XRead := ReadImageByte(A);
End;

{ Cible d'un saut ou d'un appel relatif : nom du label s'il existe }
Function XTgtStr(T : LongInt) : TString;
Var
  LblIdx : LongInt;
Begin
  LblIdx := FindLabel(T);
  If LblIdx >= 0 Then
    XTgtStr := Labels[LblIdx].Name
  Else If IsPEFile Then
    XTgtStr := HexH(T, 8)
  Else
    XTgtStr := HexH(Word(T), 4);
End;

Function XImmStr(V : LongInt) : TString;
Begin
  XImmStr := FormatImmediateOperand(LongWord(V), True);
End;

{ Adresse memoire absolue d'un PE : label de donnees s'il existe }
Function XAbsStr(V : LongInt) : TString;
Var
  LblIdx : LongInt;
Begin
  XAbsStr := '';
  If IsPEFile And (V - PEOptHeader.ImageBase >= 0) And
     (V - PEOptHeader.ImageBase < ImageSize) Then Begin
    LblIdx := FindLabel(V - PEOptHeader.ImageBase);
    If LblIdx >= 0 Then
      XAbsStr := Labels[LblIdx].Name;
  End;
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

{ ComputeInstrSize - Calcule la taille totale d'une instruction a
  l'offset donne (prefixes compris), par le decodeur. }
Function ComputeInstrSize(Offset : LongInt; Mode32 : Boolean) : Integer;
Var
  Mn, Ops : TString;
  Len     : Integer;
Begin
  XEnd := ImageSize;
  X86Decode(Offset, Mode32, Mn, Ops, Len);
  ComputeInstrSize := Len;
End;


{ BranchType constants for classification }
Const
  BT_NONE     = 0;  { pas une instruction de branchement }
  BT_JCC_REL8 = 1;  { saut conditionnel court (Jcc rel8, LOOP, JCXZ) }
  BT_JMP_REL8 = 2;  { saut inconditionnel court (JMP rel8) }
  BT_JCC_REL  = 3;  { saut conditionnel near (0F 80..8F rel16/rel32) }
  BT_JMP_REL  = 4;  { saut inconditionnel near (JMP rel16/rel32) }
  BT_JMP_FAR  = 5;  { saut far (JMP far) }
  BT_CALL_REL = 6;  { appel near relatif (CALL rel16/rel32) }
  BT_CALL_FAR = 7;  { appel far (CALL far) }
  BT_CALL_IND = 8;  { appel indirect (GRP5 reg=2 ou 3) }
  BT_JMP_IND  = 9;  { saut indirect (GRP5 reg=4 ou 5) }
  BT_RET      = 10; { retour near (RET) }
  BT_RETF     = 11; { retour far (RETF) }
  BT_IRET     = 12; { retour d'interruption (IRET) }

{ ByteFlags - Marqueurs pour la discrimination code/donnees }
  BF_UNKNOWN = 0;  { octet non classifie }
  BF_CODE    = 1;  { octet d'instruction }
  BF_DATA    = 2;  { octet de donnees (DB) }
  BF_STRING  = 3;  { octet de chaine ASCII }
  BF_JUMPTBL = 4;  { entree de table de saut }
  BF_PADDING = 5;  { padding/alignement (NOP, INT3, 00) }
  BF_PSTRING = 6;  { chaine Pascal : longueur sur un octet + caracteres }
{ ClassifyInstruction - Classifie une instruction selon son type de flux.
  Parametres :
    Offset : position du premier octet de l'instruction (prefixes compris)
    Mode32 : True si mode 32 bits
  Retourne une constante BT_xxx. }
Function ClassifyInstruction(Offset : LongInt; Mode32 : Boolean) : Integer;
Var
  Mn, Ops : TString;
  Len     : Integer;
  Opc     : Byte;
Begin
  XEnd := ImageSize;
  X86Decode(Offset, Mode32, Mn, Ops, Len);
  Opc := XOpc;
  Case XKind Of
    XK_JCC   : If Opc >= $80 Then ClassifyInstruction := BT_JCC_REL
                             Else ClassifyInstruction := BT_JCC_REL8;
    XK_JMP   : If Opc = $EB Then ClassifyInstruction := BT_JMP_REL8
                            Else ClassifyInstruction := BT_JMP_REL;
    XK_CALL  : ClassifyInstruction := BT_CALL_REL;
    XK_JMPF  : ClassifyInstruction := BT_JMP_FAR;
    XK_CALLF : ClassifyInstruction := BT_CALL_FAR;
    XK_CALLI : ClassifyInstruction := BT_CALL_IND;
    XK_JMPI  : ClassifyInstruction := BT_JMP_IND;
    XK_RET   : ClassifyInstruction := BT_RET;
    XK_RETF  : ClassifyInstruction := BT_RETF;
    XK_IRET  : ClassifyInstruction := BT_IRET;
  Else
    ClassifyInstruction := BT_NONE;
  End;
End;

{ ComputeBranchTarget - Calcule l'adresse cible d'une instruction de branchement.
  Parametres :
    Offset     : position du premier octet de l'instruction dans l'image
    Mode32     : True si mode 32 bits
    BranchType : type de branchement (BT_xxx) retourne par ClassifyInstruction
  Retourne l'adresse cible, ou -1 si impossible a calculer (indirect, far). }
Function ComputeBranchTarget(Offset : LongInt; Mode32 : Boolean;
                             BranchType : Integer) : LongInt;
Var
  Mn, Ops : TString;
  Len     : Integer;
Begin
  XEnd := ImageSize;
  X86Decode(Offset, Mode32, Mn, Ops, Len);
  If XHasTgt Then
    ComputeBranchTarget := XTarget
  Else
    ComputeBranchTarget := -1;
End;


{ GenerateLabelName - Genere un nom automatique pour un label.
  Parametres :
    Addr   : adresse du label
    IsProc : True si c'est un sous-programme
    Mode32 : True si mode 32 bits (noms longs) }
Function GenerateLabelName(Addr : LongInt; IsProc : Boolean;
                           Mode32 : Boolean) : TString;
Begin
  If IsProc Then Begin
    If Mode32 Then
      GenerateLabelName := 'sub_' + HexDWord(Addr)
    Else
      GenerateLabelName := 'sub_' + HexWord(Word(Addr));
  End Else Begin
    If Mode32 Then
      GenerateLabelName := 'loc_' + HexDWord(Addr)
    Else
      GenerateLabelName := 'loc_' + HexWord(Word(Addr));
  End;
End;

{ AnalyzeControlFlow - Premiere passe de desassemblage lineaire.
  Parcourt le code a partir du point d'entree et identifie :
  - Les instructions de saut (JMP, Jcc, LOOP) et d'appel (CALL)
  - Les adresses cibles -> ajoutees comme labels et references croisees
  - Les instructions de retour (RET, RETF, IRET)
  Construit la table des labels et des XRefs.
  Parametres :
    StartOffset : adresse du premier octet de code dans l'image
    EndOffset   : adresse apres le dernier octet de code
    Mode32      : True si mode 32 bits
}
Procedure AnalyzeControlFlow(StartOffset, EndOffset : LongInt;
                             Mode32 : Boolean);
Var
  CurOffset  : LongInt;
  ISize      : Integer;
  BType      : Integer;
  Target     : LongInt;
  LabelName  : TString;
  BadCount   : Integer;  { compteur d'instructions invalides consecutives }
Begin
  { Ajouter le point d'entree comme label en premier }
  LabelName := GenerateLabelName(StartOffset, True, Mode32);
  AddLabel(StartOffset, LabelName, True, False, False);

  CurOffset := StartOffset;
  BadCount := 0;
  While CurOffset < EndOffset Do Begin
    { Verifier les bornes }
    If CurOffset >= ImageSize Then Break;
    If CurOffset < 0 Then Break;

    { Calculer la taille de l'instruction courante }
    ISize := ComputeInstrSize(CurOffset, Mode32);
    If ISize <= 0 Then Begin
      ISize := 1; { securite }
      Inc(BadCount);
      If BadCount > 16 Then Break; { eviter boucle infinie }
    End Else
      BadCount := 0;

    { Classifier l'instruction }
    BType := ClassifyInstruction(CurOffset, Mode32);

    If BType <> BT_NONE Then Begin
      { Calculer l'adresse cible }
      Target := ComputeBranchTarget(CurOffset, Mode32, BType);

      If Target >= 0 Then Begin
        { Verifier que la cible est dans les bornes de l'image }
        If (Target >= 0) And (Target < ImageSize) Then Begin
          { Determiner si c'est un appel (CALL) ou un saut (JMP/Jcc) }
          If (BType = BT_CALL_REL) Then Begin
            { Cible de CALL : marquer comme sous-programme }
            LabelName := GenerateLabelName(Target, True, Mode32);
            AddLabel(Target, LabelName, True, False, False);
            AddXRef(CurOffset, Target, True);
            Inc(ProcCount);
          End Else If (BType >= BT_JCC_REL8) And (BType <= BT_JMP_REL) Then Begin
            { Cible de saut : marquer comme label de code }
            LabelName := GenerateLabelName(Target, False, Mode32);
            AddLabel(Target, LabelName, False, False, False);
            AddXRef(CurOffset, Target, False);
          End;
        End;
      End;

      { Pour les sauts inconditionnels et les retours, noter la fin du bloc }
      { (les adresses suivantes pourraient etre des donnees) }
    End;

    { Compter l'instruction }
    Inc(InstrCount);

    { Avancer a l'instruction suivante }
    CurOffset := CurOffset + ISize;
  End;

  { Ajouter les labels pour les imports PE }
  If IsPEFile Then Begin
    For IterI := 0 To ImportCount - 1 Do Begin
      If Imports[IterI].IATAddr > 0 Then Begin
        If Imports[IterI].FuncName <> '' Then
          AddLabel(Imports[IterI].IATAddr, Imports[IterI].FuncName, True, True, False)
        Else
          AddLabel(Imports[IterI].IATAddr, 'ord_' + HexWord(Imports[IterI].Ordinal),
                   True, True, False);
      End;
    End;
  End;

  { Ajouter les labels pour les exports PE }
  If IsPEFile Then Begin
    For IterI := 0 To ExportCount - 1 Do Begin
      If ExportList[IterI].FuncRVA > 0 Then Begin
        If ExportList[IterI].HasName And (ExportList[IterI].FuncName <> '') Then
          AddLabel(ExportList[IterI].FuncRVA, ExportList[IterI].FuncName, True, False, True)
        Else
          AddLabel(ExportList[IterI].FuncRVA,
                   'export_' + HexWord(ExportList[IterI].Ordinal),
                   True, False, True);
      End;
    End;
  End;

  { Trier les labels et les XRefs pour un acces efficace }
  SortLabels;
  SortXRefs;
End;

{ ============================================================
  DETECTION DES PROCEDURES, FONCTIONS ET POINTS D'ENTREE
  ============================================================ }

{ IsProloguePattern - Detecte un pattern de prologue de fonction.
  Mode 16 bits : PUSH BP ($55) suivi de MOV BP,SP ($8B $EC ou $89 $E5)
  Mode 32 bits : PUSH EBP ($55) suivi de MOV EBP,ESP ($8B $EC ou $89 $E5)
  Note : en mode 32 bits, $55 = PUSH EBP et les encodages MOV sont
  identiques a ceux du mode 16 bits car reg/rm utilisent les memes
  champs pour BP/SP et EBP/ESP selon la taille d'operande effective.
  Retourne True si un pattern de prologue est detecte a Offset. }
Function IsProloguePattern(Offset : LongInt; Mode32 : Boolean) : Boolean;
Var
  B0, B1, B2 : Byte;
Begin
  IsProloguePattern := False;
  If (Offset < 0) Or (Offset + 2 >= ImageSize) Then Exit;
  B0 := ReadImageByte(Offset);
  B1 := ReadImageByte(Offset + 1);
  B2 := ReadImageByte(Offset + 2);
  { PUSH BP/EBP = $55 }
  If B0 <> $55 Then Exit;
  { MOV BP,SP / MOV EBP,ESP }
  { Encodage 1 : $8B $EC (MOV reg,r/m avec reg=BP/EBP, r/m=SP/ESP) }
  { Encodage 2 : $89 $E5 (MOV r/m,reg avec r/m=BP/EBP, reg=SP/ESP) }
  If ((B1 = $8B) And (B2 = $EC)) Or
     ((B1 = $89) And (B2 = $E5)) Then
    IsProloguePattern := True;
End;

{ IsEpiloguePattern - Detecte un pattern d'epilogue de fonction.
  Patterns reconnus :
  1. POP BP/EBP ($5D) + RET ($C3)
  2. POP BP/EBP ($5D) + RET imm16 ($C2)
  3. LEAVE ($C9) + RET ($C3)
  4. LEAVE ($C9) + RET imm16 ($C2)
  5. RET seul ($C3) - fin de procedure sans frame pointer
  6. RET imm16 seul ($C2) - fin de procedure avec nettoyage de pile
  Retourne True si un pattern d'epilogue est detecte a Offset. }
Function IsEpiloguePattern(Offset : LongInt; Mode32 : Boolean) : Boolean;
Var
  B0, B1 : Byte;
Begin
  IsEpiloguePattern := False;
  If (Offset < 0) Or (Offset >= ImageSize) Then Exit;
  B0 := ReadImageByte(Offset);
  { Pattern 1 & 2 : POP BP/EBP ($5D) suivi de RET ($C3) ou RET imm ($C2) }
  If B0 = $5D Then Begin
    If Offset + 1 < ImageSize Then Begin
      B1 := ReadImageByte(Offset + 1);
      If (B1 = $C3) Or (B1 = $C2) Then Begin
        IsEpiloguePattern := True;
        Exit;
      End;
    End;
  End;
  { Pattern 3 & 4 : LEAVE ($C9) suivi de RET ($C3) ou RET imm ($C2) }
  If B0 = $C9 Then Begin
    If Offset + 1 < ImageSize Then Begin
      B1 := ReadImageByte(Offset + 1);
      If (B1 = $C3) Or (B1 = $C2) Then Begin
        IsEpiloguePattern := True;
        Exit;
      End;
    End;
  End;
  { Pattern 5 & 6 : RET ($C3) ou RET imm ($C2) seuls }
  If (B0 = $C3) Or (B0 = $C2) Then
    IsEpiloguePattern := True;
End;

{ FindProcEnd - Cherche la fin d'une procedure.
  Parcourt les instructions a partir de StartOffset et retourne
  l'adresse du premier octet apres la derniere instruction de retour
  (RET/RETF/IRET) trouvee. Retourne -1 si aucun retour n'est
  trouve dans la limite de MaxScan instructions. }
Function FindProcEnd(StartOffset, EndOffset : LongInt;
                     Mode32 : Boolean) : LongInt;
Const
  MaxScan = 10000;
Var
  CurOffset  : LongInt;
  ISize      : Integer;
  BType      : Integer;
  ScanCount  : Integer;
Begin
  FindProcEnd := -1;
  CurOffset := StartOffset;
  ScanCount := 0;
  While (CurOffset < EndOffset) And (CurOffset < ImageSize) And
        (ScanCount < MaxScan) Do Begin
    ISize := ComputeInstrSize(CurOffset, Mode32);
    If ISize <= 0 Then Exit;
    BType := ClassifyInstruction(CurOffset, Mode32);
    If (BType = BT_RET) Or (BType = BT_RETF) Or (BType = BT_IRET) Then Begin
      FindProcEnd := CurOffset + ISize;
      Exit;
    End;
    CurOffset := CurOffset + ISize;
    Inc(ScanCount);
  End;
End;

{ DetectProcedures - Seconde passe pour identifier les procedures.
  Actions :
  1. Pour chaque label marque IsProc (cible de CALL), verifier la
     presence d'un pattern de prologue et chercher l'epilogue.
  2. Scanner le code pour des prologues non encore detectes et
     les ajouter comme nouvelles procedures.
  3. Reutiliser les noms d'imports et d'exports comme noms de labels.
  4. Generer les noms automatiques manquants (sub_XXXX / loc_XXXX).
  Parametres :
    StartOffset : debut de la zone de code
    EndOffset   : fin de la zone de code
    Mode32      : True si mode 32 bits }
Procedure DetectProcedures(StartOffset, EndOffset : LongInt;
                           Mode32 : Boolean);
Var
  I          : LongInt;
  CurOffset  : LongInt;
  LIdx       : LongInt;
  NewProcs   : Integer;
  ProlProcs  : Integer;
  LabelName  : TString;
Begin
  NewProcs := 0;
  ProlProcs := 0;

  { Passe 1 : Verifier les prologues pour les labels deja marques IsProc }
  For I := 0 To LabelCount - 1 Do Begin
    If Labels[I].IsProc And (Not Labels[I].IsImport) Then Begin
      If IsProloguePattern(Labels[I].Address, Mode32) Then
        Inc(ProlProcs);
    End;
  End;

  { Passe 2 : Scanner l'image octet par octet pour les prologues non encore
    detectes. Un parcours depuis le seul point d'entree perd ses frontieres
    des qu'un compilateur melange code et constantes dans le meme segment;
    il ignorait alors toutes les procedures situees apres ces donnees. }
  { Les procedures peuvent preceder le point d'entree (cas habituel des
    programmes Turbo Pascal). Scanner toute l'image chargee. }
  CurOffset := 0;
  While CurOffset < EndOffset Do Begin
    If CurOffset >= ImageSize Then Break;
    If CurOffset < 0 Then Break;

    { Verifier s'il y a un prologue a cette adresse }
    If IsProloguePattern(CurOffset, Mode32) Then Begin
      LIdx := FindLabel(CurOffset);
      If LIdx < 0 Then Begin
        { Nouveau sous-programme detecte par pattern de prologue }
        LabelName := GenerateLabelName(CurOffset, True, Mode32);
        AddLabel(CurOffset, LabelName, True, False, False);
        Inc(NewProcs);
        Inc(ProcCount);
      End Else Begin
        { Label existant : s'assurer qu'il est marque comme proc }
        If Not Labels[LIdx].IsProc Then Begin
          Labels[LIdx].IsProc := True;
          { Renommer de loc_XXXX a sub_XXXX si le nom est auto-genere }
          If (Labels[LIdx].Name <> '') And
             (Copy(Labels[LIdx].Name, 1, 4) = 'loc_') Then Begin
            Labels[LIdx].Name := GenerateLabelName(CurOffset, True, Mode32);
          End;
          Inc(NewProcs);
          Inc(ProcCount);
        End;
      End;
    End;

    Inc(CurOffset);
  End;

  { Passe 3 : Assurer que les imports et exports ont leurs vrais noms.
    Les imports PE utilisent le nom de la fonction importee (DLL!func).
    Les exports PE utilisent le nom de la fonction exportee. }
  If IsPEFile Then Begin
    For I := 0 To ImportCount - 1 Do Begin
      If Imports[I].IATAddr > 0 Then Begin
        If Imports[I].FuncName <> '' Then
          AddLabel(Imports[I].IATAddr, Imports[I].FuncName,
                   True, True, False);
      End;
    End;
    For I := 0 To ExportCount - 1 Do Begin
      If ExportList[I].FuncRVA > 0 Then Begin
        If ExportList[I].HasName And (ExportList[I].FuncName <> '') Then
          AddLabel(ExportList[I].FuncRVA, ExportList[I].FuncName,
                   True, False, True);
      End;
    End;
  End;

  { Passe 4 : Generer les noms manquants pour tous les labels }
  For I := 0 To LabelCount - 1 Do Begin
    If Labels[I].Name = '' Then Begin
      Labels[I].Name := GenerateLabelName(Labels[I].Address,
                                          Labels[I].IsProc, Mode32);
    End;
  End;

  { Re-trier les labels si de nouveaux ont ete ajoutes }
  If NewProcs > 0 Then
    SortLabels;

  If OptVerbose Then Begin
    WriteLn('Detection des procedures terminee :');
    WriteLn('  Procedures avec prologue confirme  : ', ProlProcs);
    WriteLn('  Nouvelles procedures par prologue  : ', NewProcs);
    WriteLn('  Total sous-programmes              : ', ProcCount);
  End;
End;

{ ============================================================
  DISCRIMINATION CODE/DONNEES
  ============================================================ }

{ IsAsciiPrintable - Teste si un octet est un caractere ASCII imprimable
  ou un caractere de controle courant (tab, CR, LF). }
Function IsAsciiPrintable(B : Byte) : Boolean;
Begin
  IsAsciiPrintable := (B >= 32) And (B <= 126)
                   Or (B = 9) Or (B = 10) Or (B = 13);
End;

{ MarkCodeBytes - Premiere passe : marque tous les octets des instructions
  accessibles comme BF_CODE en suivant le flux de controle lineaire.
  Utilise les labels generes par AnalyzeControlFlow comme
  points de depart et trace chaque bloc d'instructions jusqu'a un
  saut inconditionnel ou un retour. }
Procedure MarkCodeBytes(StartOffset, EndOffset : LongInt;
                        Mode32 : Boolean);
Var
  I, J       : LongInt;
  CurOffset  : LongInt;
  ISize      : Integer;
  BType      : Integer;
  BadCount   : Integer;
  Visited    : Boolean;
  TraceProc  : Boolean;
Begin
  { Passe 1 : Tracer le code depuis chaque label connu }
  For I := 0 To LabelCount - 1 Do Begin
    CurOffset := Labels[I].Address;
    { Verifier que le label est dans les bornes }
    If (CurOffset < 0) Or (CurOffset >= EndOffset) Then Continue;
    If CurOffset >= ImageSize Then Continue;
    TraceProc := Labels[I].IsProc;
    { Les procedures sont retracees meme si leur prologue etait deja marque :
      le premier parcours a pu s'arreter sur un JMP interne. }
    If(ByteFlags^[CurOffset]=BF_CODE)and(Not TraceProc)Then Continue;

    BadCount := 0;
    While CurOffset < EndOffset Do Begin
      If CurOffset >= ImageSize Then Break;
      If CurOffset < 0 Then Break;
      { Si deja marque comme code, le bloc a deja ete trace }
      If(ByteFlags^[CurOffset]=BF_CODE)and(Not TraceProc)Then Break;

      { Calculer la taille de l'instruction }
      ISize := ComputeInstrSize(CurOffset, Mode32);
      If ISize <= 0 Then Begin
        ISize := 1;
        Inc(BadCount);
        If BadCount > 16 Then Break;
      End Else
        BadCount := 0;

      { Marquer tous les octets de cette instruction comme code }
      For J := 0 To ISize - 1 Do Begin
        If (CurOffset + J >= 0) And (CurOffset + J < ImageSize) Then
          ByteFlags^[CurOffset + J] := BF_CODE;
      End;

      { Classifier l'instruction pour detecter les fins de bloc }
      BType := ClassifyInstruction(CurOffset, Mode32);

      CurOffset := CurOffset + ISize;

      { Arreter le tracage apres un saut inconditionnel ou un retour }
      If ((Not TraceProc) And
         ((BType = BT_JMP_REL8) Or (BType = BT_JMP_REL) Or
          (BType = BT_JMP_FAR) Or (BType = BT_JMP_IND))) Or
         (BType = BT_RET) Or (BType = BT_RETF) Or
         (BType = BT_IRET) Then
        Break;
    End;
  End;

  { Passe 2 : Marquer le padding (NOP=$90, INT3=$CC, $00) entre les blocs de code }
  For I := 0 To ImageSize - 1 Do Begin
    If ByteFlags^[I] = BF_UNKNOWN Then Begin
      If (ReadImageByte(I) = $90) Or (ReadImageByte(I) = $CC) Or
         (ReadImageByte(I) = $00) Then Begin
        { Verifier qu'il est entre deux zones de code }
        Visited := False;
        If I > 0 Then Begin
          If (ByteFlags^[I - 1] = BF_CODE) Or (ByteFlags^[I - 1] = BF_PADDING) Then
            Visited := True;
        End;
        If Visited Then
          ByteFlags^[I] := BF_PADDING;
      End;
    End;
  End;
End;

{ MarkSectionFlags - Pour les fichiers PE, utilise les flags de section
  pour classifier les octets. Les sections sans flag CODE ni EXECUTE sont
  marquees comme BF_DATA. Les sections .rdata sont marquees comme BF_DATA. }
Procedure MarkSectionFlags;
Var
  I, J       : LongInt;
  SecStart   : LongInt;
  SecEnd     : LongInt;
  SecName    : TString;
  IsCode     : Boolean;
Begin
  If Not IsPEFile Then Exit;

  For I := 0 To SectionCount - 1 Do Begin
    SecStart := Sections[I].VirtualAddress;
    If Sections[I].VirtualSize > 0 Then
      SecEnd := SecStart + Sections[I].VirtualSize
    Else
      SecEnd := SecStart + Sections[I].SizeOfRawData;
    If SecEnd > ImageSize Then SecEnd := ImageSize;
    SecName := GetSectionName(Sections[I]);

    { Verifier si c'est une section de code }
    IsCode := ((Sections[I].Characteristics And IMAGE_SCN_CNT_CODE) <> 0) Or
              ((Sections[I].Characteristics And IMAGE_SCN_MEM_EXECUTE) <> 0);

    If Not IsCode Then Begin
      { Section de donnees : marquer tous les octets inconnus comme BF_DATA }
      For J := SecStart To SecEnd - 1 Do Begin
        If (J >= 0) And (J < ImageSize) Then Begin
          If ByteFlags^[J] = BF_UNKNOWN Then
            ByteFlags^[J] := BF_DATA;
        End;
      End;
    End;
  End;
End;

{ DetectAsciiStrings - Recherche les chaines ASCII (terminee par 0) dans
  les zones non classifiees ou marquees comme donnees.
  Une chaine est detectee si elle contient au moins 4 caracteres imprimables
  consecutifs suivis d'un octet nul. }
Procedure DetectAsciiStrings;
Var
  I, J       : LongInt;
  RunStart   : LongInt;
  RunLen     : LongInt;
  B          : Byte;
  InRun      : Boolean;
Begin
  StringCount := 0;
  InRun := False;
  RunStart := 0;
  RunLen := 0;

  For I := 0 To ImageSize - 1 Do Begin
    B := ReadImageByte(I);

    If (ByteFlags^[I] = BF_UNKNOWN) Or (ByteFlags^[I] = BF_DATA) Then Begin
      If IsAsciiPrintable(B) Then Begin
        If Not InRun Then Begin
          RunStart := I;
          RunLen := 0;
          InRun := True;
        End;
        Inc(RunLen);
      End Else If (B = 0) And InRun And (RunLen >= 4) Then Begin
        { Chaine terminee par nul : marquer comme BF_STRING }
        For J := RunStart To I Do Begin
          If (J >= 0) And (J < ImageSize) Then
            ByteFlags^[J] := BF_STRING;
        End;
        Inc(StringCount);
        { Creer un label pour la chaine si aucun n'existe }
        If FindLabel(RunStart) < 0 Then
          AddLabel(RunStart, 'aStr_' + HexDWord(RunStart), False, False, False);
        InRun := False;
        RunLen := 0;
      End Else Begin
        InRun := False;
        RunLen := 0;
      End;
    End Else Begin
      InRun := False;
      RunLen := 0;
    End;
  End;
End;

{ DetectPascalStrings - Recherche les chaines Pascal courtes dans les zones
  de donnees. Leur premier octet contient le nombre de caracteres (1..255),
  sans terminateur NUL. On accepte aussi les options courtes (par ex. /h),
  ce qui permet de conserver l'alignement d'une suite de chaines Pascal. }
Procedure DetectPascalStrings;
Var
  I, J       : LongInt;
  StrLen     : Integer;
  LetterCount: Integer;
  Valid      : Boolean;
  B          : Byte;
Begin
  I := 0;
  While I < ImageSize Do Begin
    If (ByteFlags^[I] = BF_UNKNOWN) Or (ByteFlags^[I] = BF_DATA) Then Begin
      StrLen := ReadImageByte(I);
      Valid := (StrLen >= 2) And (I + StrLen < ImageSize);
      LetterCount := 0;

      If Valid Then Begin
        For J := I + 1 To I + StrLen Do Begin
          B := ReadImageByte(J);
          If Not ((ByteFlags^[J] = BF_UNKNOWN) Or
                  (ByteFlags^[J] = BF_DATA)) Or
             Not IsAsciiPrintable(B) Then Begin
            Valid := False;
            Break;
          End;
          If ((B >= Ord('A')) And (B <= Ord('Z'))) Or
             ((B >= Ord('a')) And (B <= Ord('z'))) Then
            Inc(LetterCount);
        End;
        If ((StrLen < 4) And (LetterCount < 1) And
            Not ((StrLen = 2) And
                 ((ReadImageByte(I + 1) = Ord('/')) Or
                  (ReadImageByte(I + 1) = Ord('-'))))) Or
           ((StrLen >= 4) And (LetterCount < 3)) Then
          Valid := False;
      End;

      If Valid Then Begin
        For J := I To I + StrLen Do
          ByteFlags^[J] := BF_PSTRING;
        Inc(StringCount);
        If FindLabel(I) < 0 Then
          AddLabel(I, 'pStr_' + HexDWord(I), False, False, False);
        I := I + StrLen + 1;
      End Else
        Inc(I);
    End Else
      Inc(I);
  End;
End;

{ DetectStringReferences - Recherche dans les zones encore considerees comme
  donnees les MOV registre,immediat qui chargent exactement l'adresse d'une
  chaine deja detectee. Les compilateurs 16 bits melangent frequemment code
  et constantes dans le meme segment; cette passe recupere ces references
  meme lorsque le bloc englobant n'a pas ete atteint par le suivi de flux. }
Procedure DetectStringReferences(Mode32:Boolean);
Var
 I,J,Cur,RecoverStart,RecoverEnd:LongInt;
 InstrSize  :Integer;
 RecoverSize:Integer;
 BType      :Integer;
 Target     :LongInt;
 Value      :LongWord;
 ValidBytes :Boolean;
Begin
 StringRefCount:=0;
 I:=0;
 If Mode32 Then InstrSize:=5 Else InstrSize:=3;

 While I+InstrSize<=ImageSize do Begin
  If(ReadImageByte(I)>=$B8)and(ReadImageByte(I)<=$BF)Then Begin
   ValidBytes:=True;
   For J:=0 to InstrSize-1 do
    If(ByteFlags^[I+J]<>BF_UNKNOWN)and(ByteFlags^[I+J]<>BF_DATA)Then Begin
     ValidBytes:=False;
     Break;
    End;

   If ValidBytes Then Begin
    { Confirmer le motif de pointeur FAR utilise par Turbo Pascal :
      MOV reg,offset / PUSH segment / PUSH meme_reg. En mode 32 bits,
      accepter au minimum le PUSH immediat du meme registre. }
    If Mode32 Then Begin
     ValidBytes:=(I+InstrSize<ImageSize)and
      (ReadImageByte(I+InstrSize)=$50+(ReadImageByte(I)-$B8));
    End Else Begin
     ValidBytes:=(I+InstrSize+1<ImageSize)and
      (ReadImageByte(I+InstrSize) in [$06,$0E,$16,$1E])and
      (ReadImageByte(I+InstrSize+1)=$50+(ReadImageByte(I)-$B8));
    End;
   End;

   If ValidBytes Then Begin
    If Mode32 Then Value:=LongWord(ReadImageDWord(I+1))
              Else Value:=LongWord(ReadImageWord(I+1));
    Target:=LongInt(Value);
    If Mode32 And IsPEFile And
      (Value>=LongWord(PEOptHeader.ImageBase))and
      (Value-LongWord(PEOptHeader.ImageBase)<LongWord(ImageSize))Then
     Target:=LongInt(Value-LongWord(PEOptHeader.ImageBase));

    If(Target>=0)and(Target<ImageSize)and
      ((ByteFlags^[Target]=BF_STRING)or
       (ByteFlags^[Target]=BF_PSTRING))and(FindLabel(Target)>=0)Then Begin
     RecoverStart:=I;
     { Inclure la selection du fichier Output placee juste avant le
       chargement de chaine : MOV DI,088Ah / PUSH DS / PUSH DI. }
     If(Not Mode32)and(I>=5)and(ReadImageByte(I-5)=$BF)and
       (ReadImageWord(I-4)=$088A)and(ReadImageByte(I-2)=$1E)and
       (ReadImageByte(I-1)=$57)Then
      RecoverStart:=I-5;

     { Suivre lineairement l'ilot de code revele par cette reference.
       Arreter sur une vraie chaine, un saut inconditionnel ou un retour. }
     Cur:=RecoverStart;
     { Une procedure Turbo Pascal peut contenir plusieurs sorties et
       liberations consecutives; laisser le suivi continuer jusqu'a 4096
       octets, tout en conservant les arrets structurels ci-dessous. }
     RecoverEnd:=RecoverStart+4096;
     If RecoverEnd>ImageSize Then RecoverEnd:=ImageSize;
     While Cur<RecoverEnd do Begin
      If(ByteFlags^[Cur]=BF_STRING)or(ByteFlags^[Cur]=BF_PSTRING)Then Break;
      RecoverSize:=ComputeInstrSize(Cur,Mode32);
      If RecoverSize<=0 Then Break;
      ValidBytes:=True;
      For J:=0 to RecoverSize-1 do
       If(Cur+J>=ImageSize)or(ByteFlags^[Cur+J]=BF_STRING)or
         (ByteFlags^[Cur+J]=BF_PSTRING)Then Begin
        ValidBytes:=False;
        Break;
       End;
      If Not ValidBytes Then Break;
      For J:=0 to RecoverSize-1 do ByteFlags^[Cur+J]:=BF_CODE;
      BType:=ClassifyInstruction(Cur,Mode32);
      Cur:=Cur+RecoverSize;
      If(BType=BT_JMP_REL8)or(BType=BT_JMP_REL)or
        (BType=BT_JMP_FAR)or(BType=BT_JMP_IND)or
        (BType=BT_RET)or(BType=BT_RETF)or(BType=BT_IRET)Then Break;
     End;
     Inc(StringRefCount);
     I:=Cur;
     Continue;
    End;
   End;
  End;
  Inc(I);
 End;

 { Les references situees dans du code deja atteint par l'analyse de flux
   n'ont pas besoin d'etre recuperees, mais elles doivent tout de meme etre
   comptees. Parcourir les ilots BF_CODE instruction par instruction evite
   de confondre un octet B8..BF contenu dans un operande avec un opcode. }
 StringRefCount:=0;
 I:=0;
 While I<ImageSize do Begin
  If ByteFlags^[I]<>BF_CODE Then Begin Inc(I); Continue; End;
  InstrSize:=ComputeInstrSize(I,Mode32);
  If InstrSize<=0 Then Begin Inc(I); Continue; End;
  If(ReadImageByte(I)>=$B8)and(ReadImageByte(I)<=$BF)Then Begin
   ValidBytes:=False;
   If Mode32 Then Begin
    ValidBytes:=(InstrSize>=5)and(I+5<ImageSize)and
      (ReadImageByte(I+5)=$50+(ReadImageByte(I)-$B8));
    If ValidBytes Then Value:=LongWord(ReadImageDWord(I+1));
   End Else Begin
    ValidBytes:=(InstrSize>=3)and(I+4<ImageSize)and
      (ReadImageByte(I+3) in [$06,$0E,$16,$1E])and
      (ReadImageByte(I+4)=$50+(ReadImageByte(I)-$B8));
    If ValidBytes Then Value:=LongWord(ReadImageWord(I+1));
   End;
   If ValidBytes Then Begin
    Target:=LongInt(Value);
    If Mode32 And IsPEFile And
      (Value>=LongWord(PEOptHeader.ImageBase))and
      (Value-LongWord(PEOptHeader.ImageBase)<LongWord(ImageSize))Then
     Target:=LongInt(Value-LongWord(PEOptHeader.ImageBase));
    If(Target>=0)and(Target<ImageSize)and
      ((ByteFlags^[Target]=BF_STRING)or
       (ByteFlags^[Target]=BF_PSTRING))and(FindLabel(Target)>=0)Then
     Inc(StringRefCount);
   End;
  End;
  Inc(I,InstrSize);
 End;
End;

{ DetectJumpTables - Recherche les tables de saut (switch/case) dans les
  zones non classifiees. Une table de saut est une sequence d'adresses
  (16 ou 32 bits) qui pointent toutes vers des labels connus dans les
  sections de code. Elle est detectee apres un JMP indirect. }
Procedure DetectJumpTables(Mode32 : Boolean);
Var
  I, J, K    : LongInt;
  Addr       : LongInt;
  EntrySize  : Integer;
  EntryCount : Integer;
  AllValid   : Boolean;
Begin
  JumpTblCount := 0;

  If Mode32 Then
    EntrySize := 4
  Else
    EntrySize := 2;

  { Chercher les tables de saut apres les JMP indirects dans les XRefs }
  For I := 0 To XRefCount - 1 Do Begin
    { Verifier s'il y a un JMP indirect dont la cible pourrait etre
      suivie d'une table de saut }
  End;

  { Approche heuristique : chercher des sequences d'adresses alignees
    dans les zones inconnues qui pointent vers des labels connus }
  I := 0;
  While I < ImageSize - EntrySize Do Begin
    If (ByteFlags^[I] = BF_UNKNOWN) Or (ByteFlags^[I] = BF_DATA) Then Begin
      { Tester si c'est le debut d'une table de saut }
      EntryCount := 0;
      AllValid := True;
      K := I;
      While (K + EntrySize <= ImageSize) And AllValid Do Begin
        If Mode32 Then
          Addr := ReadImageDWord(K)
        Else
          Addr := ReadImageWord(K);
        { Verifier que l'adresse pointe vers un label connu. BOGUE REEL     }
        { CORRIGE (2026-09-07, demande explicite de l utilisateur) :        }
        { Addr=0 est REJETE explicitement - le point d entree du programme  }
        { est (InitCS=InitIP=0 pour la plupart des .EXE) presque toujours   }
        { l adresse 0 de l image, donc un label EXISTE bel et bien a cette  }
        { adresse (FindLabel(0)>=0 est vrai) - mais une longue plage de     }
        { donnees NON-INITIALISEES (BSS, remplissage) contient typiquement  }
        { des dizaines/centaines de mots nuls consecutifs, qui se faisaient }
        { donc TOUS confirmer a tort comme "pointeurs valides vers le       }
        { point d entree" par ce seul test d egalite d adresse - de vraies  }
        { zones de donnees entieres etaient reclassees BF_JUMPTBL et        }
        { rendues comme des dizaines d entrees "DD OFFSET sub_0000"         }
        { factices (confirme sur TURBO.EXE : 384 entrees sub_0000 sur les   }
        { 46 "tables de saut" detectees). Une vraie table de saut ne pointe }
        { pour ainsi dire jamais vers l adresse 0 elle-meme. }
        If (Addr <> 0) And (FindLabel(Addr) >= 0) Then Begin
          Inc(EntryCount);
          K := K + EntrySize;
        End Else
          AllValid := False;
      End;

      If EntryCount >= 3 Then Begin
        { Marquer comme table de saut }
        For J := I To I + (EntryCount * EntrySize) - 1 Do Begin
          If (J >= 0) And (J < ImageSize) Then
            ByteFlags^[J] := BF_JUMPTBL;
        End;
        Inc(JumpTblCount);
        { Creer un label pour la table }
        If FindLabel(I) < 0 Then
          AddLabel(I, 'jtbl_' + HexDWord(I), False, False, False);
        I := I + EntryCount * EntrySize;
      End Else
        Inc(I);
    End Else
      Inc(I);
  End;
End;

{ DetectDataPatterns - Marque les zones restantes inconnues comme donnees.
  Detecte les motifs courants : sequences de zeros (BSS), pointeurs
  alignes et constantes numeriques. }
Procedure DetectDataPatterns;
Var
  I          : LongInt;
Begin
  { Marquer tous les octets encore inconnus comme donnees }
  DataBytes := 0;
  For I := 0 To ImageSize - 1 Do Begin
    If ByteFlags^[I] = BF_UNKNOWN Then Begin
      ByteFlags^[I] := BF_DATA;
    End;
    { Compter les octets de donnees }
    If (ByteFlags^[I] = BF_DATA) Or (ByteFlags^[I] = BF_STRING) Or
       (ByteFlags^[I] = BF_PSTRING) Or
       (ByteFlags^[I] = BF_JUMPTBL) Then
      Inc(DataBytes);
  End;
End;

{ DiscriminateCodeData - Procedure principale pour la discrimination
  code/donnees. Orchestre les differentes passes. }
Procedure DiscriminateCodeData(StartOffset, EndOffset : LongInt;
                               Mode32 : Boolean);
Var
  CodeBytes   : LongInt;
  PadBytes    : LongInt;
  I           : LongInt;
Begin
  { Allouer et initialiser ByteFlags }
  If ImageSize <= 0 Then Exit;
  GetMem(ByteFlags, ImageSize);
  FillChar(ByteFlags^, ImageSize, BF_UNKNOWN);

  WriteLn('Discrimination code/donnees...');

  { Passe 1 : Marquer les octets de code via le flux de controle }
  MarkCodeBytes(StartOffset, EndOffset, Mode32);

  { Passe 2 : Pour PE, utiliser les flags de section }
  MarkSectionFlags;

  { Passe 3 : Detecter les chaines ASCII }
  DetectAsciiStrings;

  { Passe 4 : Detecter les chaines Pascal (longueur + caracteres) }
  DetectPascalStrings;

  { Passe 5 : Retrouver les chargements d'adresse de chaines dans les blocs
    que le suivi de flux n'avait pas classes comme code }
  DetectStringReferences(Mode32);

  { Passe 6 : Detecter les tables de saut }
  DetectJumpTables(Mode32);

  { Passe 7 : Marquer les zones restantes comme donnees }
  DetectDataPatterns;

  { Calculer les statistiques }
  CodeBytes := 0;
  PadBytes := 0;
  For I := 0 To ImageSize - 1 Do Begin
    Case ByteFlags^[I] Of
      BF_CODE    : Inc(CodeBytes);
      BF_PADDING : Inc(PadBytes);
    End;
  End;

  WriteLn('Discrimination terminee :');
  WriteLn('  Octets de code      : ', CodeBytes);
  WriteLn('  Octets de donnees   : ', DataBytes);
  WriteLn('  Chaines ASCII       : ', StringCount);
  WriteLn('  References chaines  : ', StringRefCount);
  WriteLn('  Tables de saut      : ', JumpTblCount);
  WriteLn('  Octets de padding   : ', PadBytes);
End;

{ ============================================================
  GENERATION DU FICHIER .ASM : EN-TETE, DIRECTIVES, SEGMENTS
  ============================================================ }

{ Ecrit l'en-tete du fichier .ASM avec des commentaires :
  nom du fichier source, date, outil. }
Procedure WriteASMHeader(Var F : Text);
Begin
  WriteLn(F, '; ============================================================');
  WriteLn(F, '; Fichier genere par DISEXE v', DISEXE_VERSION, ' (', DISEXE_DATE, ')');
  WriteLn(F, '; Source : ', InputFileName);
  If IsPEFile Then
    WriteLn(F, '; Format : PE 32 bits (Portable Executable)')
  Else
    WriteLn(F, '; Format : MZ DOS 16 bits');
  WriteLn(F, '; ============================================================');
  WriteLn(F);
End;

{ Ecrit les directives EXTRN pour les fonctions importees (PE). }
Procedure WriteASMExterns(Var F : Text);
Var
  I : LongInt;
Begin
  If ImportCount <= 0 Then Exit;
  WriteLn(F, '; --- Fonctions importees ---');
  For I := 0 To ImportCount - 1 Do Begin
    If Imports[I].ByOrdinal Then
      WriteLn(F, 'EXTRN ord_', IntToStr(Imports[I].Ordinal),
              ':PROC  ; ', Imports[I].DLLName)
    Else
      WriteLn(F, 'EXTRN ', Imports[I].FuncName, ':PROC');
  End;
  WriteLn(F);
End;

{ Ecrit les directives PUBLIC pour les fonctions exportees (PE). }
Procedure WriteASMPublics(Var F : Text);
Var
  I : LongInt;
Begin
  If ExportCount <= 0 Then Exit;
  WriteLn(F, '; --- Fonctions exportees ---');
  For I := 0 To ExportCount - 1 Do Begin
    If ExportList[I].HasName Then
      WriteLn(F, 'PUBLIC ', ExportList[I].FuncName)
    Else
      WriteLn(F, 'PUBLIC ord_', IntToStr(ExportList[I].Ordinal));
  End;
  WriteLn(F);
End;

{ ============================================================
  GENERATION DU FICHIER .ASM : SECTION DE CODE
  ============================================================ }
{ DisassembleInstruction - Decode une instruction a l'adresse donnee.
  Parametres :
    Offset : position dans ImageBuffer
    Mode32 : True si mode 32 bits
  Resultats :
    Mnem     : mnemonique de l'instruction (avec ses prefixes REP, LOCK)
    Operands : chaine des operandes
    BytesUsed : nombre total d'octets consommes
}
Procedure DisassembleInstruction(Offset : LongInt; Mode32 : Boolean;
                                  Var Mnem : TString; Var Operands : TString;
                                  Var BytesUsed : Integer);
Begin
  XEnd := ImageSize;
  X86Decode(Offset, Mode32, Mnem, Operands, BytesUsed);
End;

{ FormatHexBytes - Formate les octets hexadecimaux d'une instruction
  pour un commentaire ASM. }
Function FormatHexBytes(Offset : LongInt; Count : Integer) : TString;
Var
  S : TString;
  I : Integer;
Begin
  S := '';
  For I := 0 To Count - 1 Do Begin
    If I > 0 Then S := S + ' ';
    If Offset + I < ImageSize Then
      S := S + HexByte(ReadImageByte(Offset + I))
    Else
      S := S + '??';
    { Limiter la longueur pour eviter debordement }
    If Length(S) > 40 Then Begin
      S := S + '...';
      Break;
    End;
  End;
  FormatHexBytes := S;
End;

{ ============================================================
  COMMENTAIRES ET ANNOTATIONS DANS LE FICHIER .ASM
  ============================================================ }

{ GetINTDescription - Retourne un commentaire descriptif pour un numero
  d'interruption connu. Les principales interruptions DOS et BIOS sont
  documentees. Retourne une chaine vide si l'interruption est inconnue. }
Function GetINTDescription(IntNum : Byte) : TString;
Begin
  Case IntNum Of
    $10 : GetINTDescription := 'BIOS video service';
    $11 : GetINTDescription := 'BIOS equipment list';
    $12 : GetINTDescription := 'BIOS memory size';
    $13 : GetINTDescription := 'BIOS disk service';
    $14 : GetINTDescription := 'BIOS serial port service';
    $15 : GetINTDescription := 'BIOS miscellaneous service';
    $16 : GetINTDescription := 'BIOS keyboard service';
    $17 : GetINTDescription := 'BIOS printer service';
    $19 : GetINTDescription := 'BIOS bootstrap loader';
    $1A : GetINTDescription := 'BIOS time service';
    $20 : GetINTDescription := 'DOS terminate program';
    $21 : GetINTDescription := 'DOS function call';
    $22 : GetINTDescription := 'DOS terminate address';
    $23 : GetINTDescription := 'DOS Ctrl-C handler';
    $24 : GetINTDescription := 'DOS critical error handler';
    $25 : GetINTDescription := 'DOS absolute disk read';
    $26 : GetINTDescription := 'DOS absolute disk write';
    $27 : GetINTDescription := 'DOS terminate and stay resident';
    $2F : GetINTDescription := 'DOS multiplex interrupt';
    $33 : GetINTDescription := 'Mouse driver';
    $67 : GetINTDescription := 'EMS (Expanded Memory)';
  Else
    GetINTDescription := '';
  End;
End;

{ GetImportFuncDescription - Retourne un commentaire descriptif pour une
  fonction importee connue de Windows. Couvre les fonctions les plus
  courantes de KERNEL32, USER32, GDI32, ADVAPI32 et MSVCRT. }
Function GetImportFuncDescription(FuncName : TString) : TString;
Var
  UName : TString;
Begin
  UName := UpCaseStr(FuncName);
  { KERNEL32 - Gestion des processus }
  If UName = 'EXITPROCESS' Then GetImportFuncDescription := 'terminate process'
  Else If UName = '_EXITPROCESS@4' Then GetImportFuncDescription := 'terminate process'
  Else If UName = 'GETMODULEHANDLEA' Then GetImportFuncDescription := 'get module handle (ANSI)'
  Else If UName = '_GETMODULEHANDLEA@4' Then GetImportFuncDescription := 'get module handle (ANSI)'
  Else If UName = 'GETMODULEHANDLEW' Then GetImportFuncDescription := 'get module handle (Unicode)'
  Else If UName = 'GETPROCADDRESS' Then GetImportFuncDescription := 'get function address'
  Else If UName = '_GETPROCADDRESS@8' Then GetImportFuncDescription := 'get function address'
  Else If UName = 'LOADLIBRARYA' Then GetImportFuncDescription := 'load DLL (ANSI)'
  Else If UName = '_LOADLIBRARYA@4' Then GetImportFuncDescription := 'load DLL (ANSI)'
  Else If UName = 'LOADLIBRARYW' Then GetImportFuncDescription := 'load DLL (Unicode)'
  Else If UName = 'FREELIBRARY' Then GetImportFuncDescription := 'free DLL'
  Else If UName = '_FREELIBRARY@4' Then GetImportFuncDescription := 'free DLL'
  Else If UName = 'GETLASTERROR' Then GetImportFuncDescription := 'get last error code'
  Else If UName = '_GETLASTERROR@0' Then GetImportFuncDescription := 'get last error code'
  Else If UName = 'SETLASTERROR' Then GetImportFuncDescription := 'set last error code'
  { KERNEL32 - Gestion de la memoire }
  Else If UName = 'GLOBALALLOC' Then GetImportFuncDescription := 'allocate global memory'
  Else If UName = 'GLOBALFREE' Then GetImportFuncDescription := 'free global memory'
  Else If UName = 'GLOBALLOCK' Then GetImportFuncDescription := 'lock global memory'
  Else If UName = 'GLOBALUNLOCK' Then GetImportFuncDescription := 'unlock global memory'
  Else If UName = 'LOCALALLOC' Then GetImportFuncDescription := 'allocate local memory'
  Else If UName = 'LOCALFREE' Then GetImportFuncDescription := 'free local memory'
  Else If UName = 'HEAPALLOC' Then GetImportFuncDescription := 'allocate heap memory'
  Else If UName = 'HEAPFREE' Then GetImportFuncDescription := 'free heap memory'
  Else If UName = 'GETPROCESSHEAP' Then GetImportFuncDescription := 'get process heap handle'
  Else If UName = '_GETPROCESSHEAP@0' Then GetImportFuncDescription := 'get process heap handle'
  Else If UName = 'VIRTUALALLOC' Then GetImportFuncDescription := 'allocate virtual memory'
  Else If UName = 'VIRTUALFREE' Then GetImportFuncDescription := 'free virtual memory'
  Else If UName = 'VIRTUALPROTECT' Then GetImportFuncDescription := 'change memory protection'
  { KERNEL32 - Fichiers }
  Else If UName = 'CREATEFILEA' Then GetImportFuncDescription := 'create/open file (ANSI)'
  Else If UName = '_CREATEFILEA@28' Then GetImportFuncDescription := 'create/open file (ANSI)'
  Else If UName = 'CREATEFILEW' Then GetImportFuncDescription := 'create/open file (Unicode)'
  Else If UName = 'READFILE' Then GetImportFuncDescription := 'read from file'
  Else If UName = '_READFILE@20' Then GetImportFuncDescription := 'read from file'
  Else If UName = 'WRITEFILE' Then GetImportFuncDescription := 'write to file'
  Else If UName = '_WRITEFILE@20' Then GetImportFuncDescription := 'write to file'
  Else If UName = 'CLOSEHANDLE' Then GetImportFuncDescription := 'close handle'
  Else If UName = '_CLOSEHANDLE@4' Then GetImportFuncDescription := 'close handle'
  Else If UName = 'DELETEFILEA' Then GetImportFuncDescription := 'delete file (ANSI)'
  Else If UName = 'DELETEFILEW' Then GetImportFuncDescription := 'delete file (Unicode)'
  Else If UName = 'GETFILESIZE' Then GetImportFuncDescription := 'get file size'
  Else If UName = 'SETFILEPOINTER' Then GetImportFuncDescription := 'set file pointer'
  Else If UName = 'FINDFIRSTFILEA' Then GetImportFuncDescription := 'find first file (ANSI)'
  Else If UName = 'FINDNEXTFILEA' Then GetImportFuncDescription := 'find next file (ANSI)'
  Else If UName = 'FINDCLOSE' Then GetImportFuncDescription := 'close find handle'
  { KERNEL32 - Console }
  Else If UName = 'GETSTDHANDLE' Then GetImportFuncDescription := 'get standard handle'
  Else If UName = '_GETSTDHANDLE@4' Then GetImportFuncDescription := 'get standard handle'
  Else If UName = 'WRITECONSOLEA' Then GetImportFuncDescription := 'write to console (ANSI)'
  Else If UName = 'READCONSOLEA' Then GetImportFuncDescription := 'read from console (ANSI)'
  Else If UName = 'SETCONSOLETITLEA' Then GetImportFuncDescription := 'set console title (ANSI)'
  Else If UName = 'ALLOCCONSOLE' Then GetImportFuncDescription := 'allocate console'
  Else If UName = 'FREECONSOLE' Then GetImportFuncDescription := 'free console'
  { KERNEL32 - Chaines }
  Else If UName = 'LSTRLENA' Then GetImportFuncDescription := 'string length (ANSI)'
  Else If UName = 'LSTRLENW' Then GetImportFuncDescription := 'string length (Unicode)'
  Else If UName = 'LSTRCPYA' Then GetImportFuncDescription := 'string copy (ANSI)'
  Else If UName = 'LSTRCATA' Then GetImportFuncDescription := 'string concatenate (ANSI)'
  Else If UName = 'LSTRCMPIA' Then GetImportFuncDescription := 'case-insensitive string compare (ANSI)'
  Else If UName = 'MULTIBYTETOWIDECHAR' Then GetImportFuncDescription := 'convert ANSI to Unicode'
  Else If UName = 'WIDECHARTOMULTIBYTE' Then GetImportFuncDescription := 'convert Unicode to ANSI'
  { KERNEL32 - Threads et synchronisation }
  Else If UName = 'CREATETHREAD' Then GetImportFuncDescription := 'create thread'
  Else If UName = 'TERMINATETHREAD' Then GetImportFuncDescription := 'terminate thread'
  Else If UName = 'SLEEP' Then GetImportFuncDescription := 'suspend thread'
  Else If UName = '_SLEEP@4' Then GetImportFuncDescription := 'suspend thread'
  Else If UName = 'WAITFORSINGLEOBJECT' Then GetImportFuncDescription := 'wait for object'
  Else If UName = 'WAITFORMULTIPLEOBJECTS' Then GetImportFuncDescription := 'wait for multiple objects'
  Else If UName = 'CREATEMUTEXA' Then GetImportFuncDescription := 'create mutex (ANSI)'
  Else If UName = 'RELEASEMUTEX' Then GetImportFuncDescription := 'release mutex'
  Else If UName = 'CREATEEVENTA' Then GetImportFuncDescription := 'create event (ANSI)'
  Else If UName = 'SETEVENT' Then GetImportFuncDescription := 'set event'
  Else If UName = 'RESETEVENT' Then GetImportFuncDescription := 'reset event'
  Else If UName = 'ENTERCRITICALSECTION' Then GetImportFuncDescription := 'enter critical section'
  Else If UName = 'LEAVECRITICALSECTION' Then GetImportFuncDescription := 'leave critical section'
  Else If UName = 'INITIALIZECRITICALSECTION' Then GetImportFuncDescription := 'initialize critical section'
  Else If UName = 'DELETECRITICALSECTION' Then GetImportFuncDescription := 'delete critical section'
  { KERNEL32 - Divers }
  Else If UName = 'GETCOMMANDLINEA' Then GetImportFuncDescription := 'get command line (ANSI)'
  Else If UName = '_GETCOMMANDLINEA@0' Then GetImportFuncDescription := 'get command line (ANSI)'
  Else If UName = 'GETCOMMANDLINEW' Then GetImportFuncDescription := 'get command line (Unicode)'
  Else If UName = 'GETENVIRONMENTSTRINGS' Then GetImportFuncDescription := 'get environment strings'
  Else If UName = 'GETTICKCOUNT' Then GetImportFuncDescription := 'get tick count'
  Else If UName = '_GETTICKCOUNT@0' Then GetImportFuncDescription := 'get tick count'
  Else If UName = 'GETCURRENTPROCESSID' Then GetImportFuncDescription := 'get current process ID'
  Else If UName = 'GETCURRENTTHREADID' Then GetImportFuncDescription := 'get current thread ID'
  Else If UName = 'GETCURRENTPROCESS' Then GetImportFuncDescription := 'get current process handle'
  Else If UName = 'GETVERSION' Then GetImportFuncDescription := 'get Windows version'
  Else If UName = 'GETVERSIONEXA' Then GetImportFuncDescription := 'get Windows version (extended)'
  Else If UName = 'GETSYSTEMDIRECTORYA' Then GetImportFuncDescription := 'get system directory (ANSI)'
  Else If UName = 'GETWINDOWSDIRECTORYA' Then GetImportFuncDescription := 'get Windows directory (ANSI)'
  Else If UName = 'OUTPUTDEBUGSTRINGA' Then GetImportFuncDescription := 'output debug string (ANSI)'
  { USER32 - Fenetres }
  Else If UName = 'MESSAGEBOXA' Then GetImportFuncDescription := 'show message box (ANSI)'
  Else If UName = '_MESSAGEBOXA@16' Then GetImportFuncDescription := 'show message box (ANSI)'
  Else If UName = 'MESSAGEBOXW' Then GetImportFuncDescription := 'show message box (Unicode)'
  Else If UName = '_MESSAGEBOXW@16' Then GetImportFuncDescription := 'show message box (Unicode)'
  Else If UName = 'CREATEWINDOWEXA' Then GetImportFuncDescription := 'create window (extended, ANSI)'
  Else If UName = 'CREATEWINDOWEXW' Then GetImportFuncDescription := 'create window (extended, Unicode)'
  Else If UName = 'DESTROYWINDOW' Then GetImportFuncDescription := 'destroy window'
  Else If UName = 'SHOWWINDOW' Then GetImportFuncDescription := 'show/hide window'
  Else If UName = 'UPDATEWINDOW' Then GetImportFuncDescription := 'update window'
  Else If UName = 'GETMESSAGEA' Then GetImportFuncDescription := 'get message (ANSI)'
  Else If UName = 'GETMESSAGEW' Then GetImportFuncDescription := 'get message (Unicode)'
  Else If UName = 'PEEKMESSAGEA' Then GetImportFuncDescription := 'peek message (ANSI)'
  Else If UName = 'TRANSLATEMESSAGE' Then GetImportFuncDescription := 'translate message'
  Else If UName = 'DISPATCHMESSAGEA' Then GetImportFuncDescription := 'dispatch message (ANSI)'
  Else If UName = 'DISPATCHMESSAGEW' Then GetImportFuncDescription := 'dispatch message (Unicode)'
  Else If UName = 'POSTQUITMESSAGE' Then GetImportFuncDescription := 'post quit message'
  Else If UName = '_POSTQUITMESSAGE@4' Then GetImportFuncDescription := 'post quit message'
  Else If UName = 'SENDMESSAGEA' Then GetImportFuncDescription := 'send message (ANSI)'
  Else If UName = 'POSTMESSAGEA' Then GetImportFuncDescription := 'post message (ANSI)'
  Else If UName = 'DEFWINDOWPROCA' Then GetImportFuncDescription := 'default window procedure (ANSI)'
  Else If UName = 'DEFWINDOWPROCW' Then GetImportFuncDescription := 'default window procedure (Unicode)'
  Else If UName = 'REGISTERCLASSEXA' Then GetImportFuncDescription := 'register window class (ANSI)'
  Else If UName = 'REGISTERCLASSEXW' Then GetImportFuncDescription := 'register window class (Unicode)'
  Else If UName = 'LOADICONA' Then GetImportFuncDescription := 'load icon (ANSI)'
  Else If UName = 'LOADCURSORA' Then GetImportFuncDescription := 'load cursor (ANSI)'
  Else If UName = 'SETWINDOWTEXTA' Then GetImportFuncDescription := 'set window text (ANSI)'
  Else If UName = 'GETWINDOWTEXTA' Then GetImportFuncDescription := 'get window text (ANSI)'
  Else If UName = 'GETDLGITEM' Then GetImportFuncDescription := 'get dialog item handle'
  Else If UName = 'SETDLGITEMTEXTA' Then GetImportFuncDescription := 'set dialog item text (ANSI)'
  Else If UName = 'GETDLGITEMTEXTA' Then GetImportFuncDescription := 'get dialog item text (ANSI)'
  Else If UName = 'ENABLEWINDOW' Then GetImportFuncDescription := 'enable/disable window'
  Else If UName = 'DIALOGBOXPARAMA' Then GetImportFuncDescription := 'create modal dialog (ANSI)'
  Else If UName = 'ENDDIALOG' Then GetImportFuncDescription := 'end dialog'
  Else If UName = 'GETDC' Then GetImportFuncDescription := 'get device context'
  Else If UName = 'RELEASEDC' Then GetImportFuncDescription := 'release device context'
  Else If UName = 'INVALIDATERECT' Then GetImportFuncDescription := 'invalidate rectangle'
  Else If UName = 'BEGINPAINT' Then GetImportFuncDescription := 'begin paint'
  Else If UName = 'ENDPAINT' Then GetImportFuncDescription := 'end paint'
  Else If UName = 'SETFOCUS' Then GetImportFuncDescription := 'set input focus'
  Else If UName = 'GETCLIENTRECT' Then GetImportFuncDescription := 'get client rectangle'
  Else If UName = 'MOVEWINDOW' Then GetImportFuncDescription := 'move/resize window'
  Else If UName = 'SETTIMER' Then GetImportFuncDescription := 'set timer'
  Else If UName = 'KILLTIMER' Then GetImportFuncDescription := 'kill timer'
  Else If UName = 'WSPRINTFA' Then GetImportFuncDescription := 'formatted string output (ANSI)'
  { GDI32 - Graphiques }
  Else If UName = 'TEXTOUTA' Then GetImportFuncDescription := 'text output (ANSI)'
  Else If UName = 'TEXTOUTW' Then GetImportFuncDescription := 'text output (Unicode)'
  Else If UName = 'SELECTOBJECT' Then GetImportFuncDescription := 'select GDI object'
  Else If UName = 'DELETEOBJECT' Then GetImportFuncDescription := 'delete GDI object'
  Else If UName = 'CREATEFONTA' Then GetImportFuncDescription := 'create font (ANSI)'
  Else If UName = 'CREATESOLIDBRUSH' Then GetImportFuncDescription := 'create solid brush'
  Else If UName = 'CREATEPEN' Then GetImportFuncDescription := 'create pen'
  Else If UName = 'RECTANGLE' Then GetImportFuncDescription := 'draw rectangle'
  Else If UName = 'ELLIPSE' Then GetImportFuncDescription := 'draw ellipse'
  Else If UName = 'MOVETOEX' Then GetImportFuncDescription := 'move to position'
  Else If UName = 'LINETO' Then GetImportFuncDescription := 'draw line to'
  Else If UName = 'SETPIXEL' Then GetImportFuncDescription := 'set pixel color'
  Else If UName = 'GETPIXEL' Then GetImportFuncDescription := 'get pixel color'
  Else If UName = 'SETBKMODE' Then GetImportFuncDescription := 'set background mode'
  Else If UName = 'SETTEXTCOLOR' Then GetImportFuncDescription := 'set text color'
  Else If UName = 'SETBKCOLOR' Then GetImportFuncDescription := 'set background color'
  Else If UName = 'BITBLT' Then GetImportFuncDescription := 'bit block transfer'
  Else If UName = 'STRETCHBLT' Then GetImportFuncDescription := 'stretch bit block transfer'
  Else If UName = 'CREATECOMPATIBLEDC' Then GetImportFuncDescription := 'create compatible DC'
  Else If UName = 'CREATECOMPATIBLEBITMAP' Then GetImportFuncDescription := 'create compatible bitmap'
  Else If UName = 'DELETEDC' Then GetImportFuncDescription := 'delete DC'
  { ADVAPI32 - Registre et securite }
  Else If UName = 'REGOPENKEYEXA' Then GetImportFuncDescription := 'open registry key (ANSI)'
  Else If UName = 'REGCLOSEKEY' Then GetImportFuncDescription := 'close registry key'
  Else If UName = 'REGQUERYVALUEEXA' Then GetImportFuncDescription := 'query registry value (ANSI)'
  Else If UName = 'REGSETVALUEEXA' Then GetImportFuncDescription := 'set registry value (ANSI)'
  Else If UName = 'REGCREATEKEYEXA' Then GetImportFuncDescription := 'create registry key (ANSI)'
  Else If UName = 'REGDELETEKEYA' Then GetImportFuncDescription := 'delete registry key (ANSI)'
  Else If UName = 'REGDELETEVALUEA' Then GetImportFuncDescription := 'delete registry value (ANSI)'
  { MSVCRT - Runtime C }
  Else If UName = 'PRINTF' Then GetImportFuncDescription := 'formatted output'
  Else If UName = '_PRINTF' Then GetImportFuncDescription := 'formatted output'
  Else If UName = 'FPRINTF' Then GetImportFuncDescription := 'formatted file output'
  Else If UName = 'SPRINTF' Then GetImportFuncDescription := 'formatted string output'
  Else If UName = 'SCANF' Then GetImportFuncDescription := 'formatted input'
  Else If UName = 'MALLOC' Then GetImportFuncDescription := 'allocate memory'
  Else If UName = '_MALLOC' Then GetImportFuncDescription := 'allocate memory'
  Else If UName = 'FREE' Then GetImportFuncDescription := 'free memory'
  Else If UName = '_FREE' Then GetImportFuncDescription := 'free memory'
  Else If UName = 'REALLOC' Then GetImportFuncDescription := 'reallocate memory'
  Else If UName = 'MEMCPY' Then GetImportFuncDescription := 'copy memory block'
  Else If UName = 'MEMSET' Then GetImportFuncDescription := 'fill memory block'
  Else If UName = 'STRLEN' Then GetImportFuncDescription := 'string length'
  Else If UName = 'STRCPY' Then GetImportFuncDescription := 'string copy'
  Else If UName = 'STRCAT' Then GetImportFuncDescription := 'string concatenate'
  Else If UName = 'STRCMP' Then GetImportFuncDescription := 'string compare'
  Else If UName = 'FOPEN' Then GetImportFuncDescription := 'open file'
  Else If UName = 'FCLOSE' Then GetImportFuncDescription := 'close file'
  Else If UName = 'FREAD' Then GetImportFuncDescription := 'read from file'
  Else If UName = 'FWRITE' Then GetImportFuncDescription := 'write to file'
  Else If UName = 'EXIT' Then GetImportFuncDescription := 'terminate program'
  Else If UName = '_EXIT' Then GetImportFuncDescription := 'terminate program'
  Else If UName = 'ATOI' Then GetImportFuncDescription := 'string to integer'
  Else If UName = 'ATOF' Then GetImportFuncDescription := 'string to float'
  Else
    GetImportFuncDescription := '';
End;

{ GetInstructionAnnotation - Determine le commentaire d'annotation a ajouter
  apres une instruction desassemblee. Analyse le mnemonique et les operandes
  pour generer un commentaire descriptif.
  Parametres :
    Mnem    : mnemonique de l'instruction
    Ops     : operandes de l'instruction
    Addr    : adresse de l'instruction dans l'image
    Mode32  : True si mode 32 bits
  Retourne une chaine de commentaire (vide si aucun commentaire a ajouter). }
Function GetInstructionAnnotation(Mnem, Ops : TString;
                                    Addr : LongInt; Mode32 : Boolean) : TString;
Var
  UMnem   : TString;
  IntNum  : Byte;
  Code    : Integer;
  IntVal  : LongInt;
  I       : LongInt;
  UOps    : TString;
  ULbl    : TString;
  Desc    : TString;
Begin
  GetInstructionAnnotation := '';
  UMnem := UpCaseStr(Mnem);

  { Annotation pour les instructions INT }
  If UMnem = 'INT' Then Begin
    { Extraire le numero d'interruption des operandes (format: XXh) }
    IntVal := 0;
    If Length(Ops) > 0 Then Begin
      Val('$' + Copy(Ops, 1, Length(Ops) - 1), IntVal, Code);
      If Code = 0 Then Begin
        IntNum := Byte(IntVal And $FF);
        Desc := GetINTDescription(IntNum);
        If Desc <> '' Then
          GetInstructionAnnotation := Desc;
      End;
    End;
    Exit;
  End;

  { Annotation pour CALL/JMP vers des fonctions importees }
  If (UMnem = 'CALL') Or (UMnem = 'JMP') Then Begin
    { Verifier si l'operande est un nom de label (pas une adresse numerique) }
    If (Length(Ops) > 0) And (Ops[1] <> '[') And (Ops[1] <> '$') And
       Not ((Ops[1] >= '0') And (Ops[1] <= '9')) Then Begin
      { Recherche inline du label par nom (equivalent a FindLabelByName) }
      UOps := UpCaseStr(Ops);
      For I := 0 To LabelCount - 1 Do Begin
        ULbl := UpCaseStr(Labels[I].Name);
        If ULbl = UOps Then Begin
          If Labels[I].IsImport Then Begin
            Desc := GetImportFuncDescription(Ops);
            If Desc <> '' Then
              GetInstructionAnnotation := Desc;
          End;
          Break;
        End;
      End;
    End;
    Exit;
  End;
End;

{ WriteASMCodeRange - Emet le code desassemble pour une plage d'adresses.
  Parametres :
    F         : fichier de sortie
    StartAddr : adresse de debut dans l'image
    EndAddr   : adresse de fin (exclue) dans l'image
    Mode32    : True si mode 32 bits }
Procedure WriteASMCodeRange(Var F : Text; StartAddr, EndAddr : LongInt;
                             Mode32 : Boolean);
Var
  Addr       : LongInt;
  Mnem       : TString;
  Ops        : TString;
  InstrSize  : Integer;
  LblIdx     : LongInt;
  PrevIsProc : Boolean;
  LineStr    : TString;
  HexStr     : TString;
  BFlag      : Byte;
  Annotation : TString;
  AddrStr    : TString;
Begin
  Addr := StartAddr;
  PrevIsProc := False;

  While Addr < EndAddr Do Begin
    { Verifier si cet octet est du code (ByteFlags) }
    BFlag := BF_UNKNOWN;
    If (ByteFlags <> Nil) And (Addr >= 0) And (Addr < ImageSize) Then
      BFlag := ByteFlags^[Addr];

    { Si c'est de la donnee, du string, du padding ou un jump table, emettre en DB }
    If (BFlag = BF_DATA) Or (BFlag = BF_STRING) Or
       (BFlag = BF_PSTRING) Or
       (BFlag = BF_JUMPTBL) Or (BFlag = BF_PADDING) Then Begin
      { En mode DOS 16 bits, les donnees sont deja emises dans DSEG }
      If Not Mode32 Then Begin
        Inc(Addr);
        Continue;
      End;
      { Emettre un label si necessaire }
      LblIdx := FindLabel(Addr);
      If LblIdx >= 0 Then Begin
        If Labels[LblIdx].IsProc Then Begin
          WriteLn(F);
          WriteLn(F, '; ---------------------------------------------------------------------------');
        End;
        WriteLn(F, Labels[LblIdx].Name, ':');
      End;
      { Emettre un DB pour cet octet }
      LineStr := '        DB      ' + HexH(ReadImageByte(Addr), 2);
      If OptHex Then
        LineStr := LineStr + '                ; ' + HexByte(ReadImageByte(Addr));
      WriteLn(F, LineStr);
      Inc(Addr);
      Continue;
    End;

    { Emettre un label si cette adresse en a un }
    LblIdx := FindLabel(Addr);
    If LblIdx >= 0 Then Begin
      { Inserer un separateur visuel entre sous-programmes  }
      If Labels[LblIdx].IsProc Then Begin
        If PrevIsProc Or (Addr > StartAddr) Then
          WriteLn(F);
        WriteLn(F, '; ===========================================================================');
        If Mode32 Then
          AddrStr := HexDWord(Addr) + 'h'
        Else
          AddrStr := HexWord(Word(Addr)) + 'h';
        WriteLn(F, '; Sous-programme ', Labels[LblIdx].Name, '  (', AddrStr, ')');
        If Labels[LblIdx].IsExport Then
          WriteLn(F, '; Exported entry point');
        WriteLn(F, '; ===========================================================================');
        PrevIsProc := True;
      End Else Begin
        PrevIsProc := False;
      End;
      WriteLn(F, Labels[LblIdx].Name, ':');
    End Else
      PrevIsProc := False;

    { Desassembler l'instruction }
    DisassembleInstruction(Addr, Mode32, Mnem, Ops, InstrSize);

    { Securite : eviter boucle infinie }
    If InstrSize < 1 Then InstrSize := 1;

    { Formater la ligne }
    LineStr := '        ' + Mnem;
    If Ops <> '' Then Begin
      While Length(LineStr) < 16 Do
        LineStr := LineStr + ' ';
      LineStr := LineStr + ' ' + Ops;
    End;

    { Generer les annotations automatiques }
    Annotation := GetInstructionAnnotation(Mnem, Ops, Addr, Mode32);

    { Ajouter les octets hexadecimaux en commentaire si -hex }
    If OptHex Then Begin
      { Completer avec des espaces pour aligner le commentaire }
      While Length(LineStr) < 48 Do
        LineStr := LineStr + ' ';
      HexStr := FormatHexBytes(Addr, InstrSize);
      If Annotation <> '' Then
        LineStr := LineStr + '; ' + HexStr + '  ' + Annotation
      Else
        LineStr := LineStr + '; ' + HexStr;
    End Else If Annotation <> '' Then Begin
      { Ajouter l'annotation meme sans -hex }
      While Length(LineStr) < 48 Do
        LineStr := LineStr + ' ';
      LineStr := LineStr + '; ' + Annotation;
    End;

    WriteLn(F, LineStr);
    Inc(InstrCount);
    Addr := Addr + InstrSize;
  End;
End;

{ WriteASMCodeDOS16 - Emet la section de code pour un EXE DOS 16 bits.
  Le point d'entree est CS:IP, le code va du debut a la fin de l'image. }
Procedure WriteASMCodeDOS16(Var F : Text);
Var
  StartAddr : LongInt;
Begin
  StartAddr := LongInt(EntryCS) * 16 + LongInt(EntryIP);
  WriteLn(F, '; Point d''entree : ', HexWord(EntryCS), ':', HexWord(EntryIP));
  WriteLn(F);
  WriteASMCodeRange(F, 0, ImageSize, False);
End;

{ WriteASMCodePE32 - Emet la section de code pour un PE 32 bits.
  Parcourt les sections CODE/EXECUTE et emet le desassemblage. }
Procedure WriteASMCodePE32(Var F : Text; SectionIndex : Integer);
Var
  SecStart : LongInt;
  SecEnd   : LongInt;
Begin
  SecStart := Sections[SectionIndex].VirtualAddress;
  SecEnd   := SecStart + Sections[SectionIndex].VirtualSize;
  If SecEnd > ImageSize Then SecEnd := ImageSize;
  WriteLn(F, '; Point d''entree RVA : ', HexDWord(PEEntryPointRVA), 'h');
  WriteLn(F, '; ImageBase : ', HexDWord(PEOptHeader.ImageBase), 'h');
  WriteLn(F);
  WriteASMCodeRange(F, SecStart, SecEnd, True);
End;

{ FormatImmediateOperand - Remplace une valeur immediate par le label d'une
  chaine lorsqu'elle pointe exactement sur son premier octet. Pour un PE,
  accepte aussi bien une RVA qu'une adresse virtuelle ImageBase+RVA.
  Les autres constantes restent numeriques afin de ne pas transformer les
  constantes ordinaires en fausses references de donnees. }
Function FormatImmediateOperand(Value : LongWord; Mode32 : Boolean) : TString;
Var
  Addr   : LongInt;
  LblIdx : LongInt;
  Flag   : Byte;
Begin
  Addr := LongInt(Value);
  LblIdx := -1;

  If (Addr >= 0) And (Addr < ImageSize) Then
    LblIdx := FindLabel(Addr)
  Else If Mode32 And IsPEFile And
          (Value >= LongWord(PEOptHeader.ImageBase)) And
          (Value - LongWord(PEOptHeader.ImageBase) < LongWord(ImageSize)) Then Begin
    Addr := LongInt(Value - LongWord(PEOptHeader.ImageBase));
    LblIdx := FindLabel(Addr);
  End;

  If (LblIdx >= 0) And (ByteFlags <> Nil) And
     (Addr >= 0) And (Addr < ImageSize) Then Begin
    Flag := ByteFlags^[Addr];
    If (Flag = BF_STRING) Or (Flag = BF_PSTRING) Then Begin
      FormatImmediateOperand := 'OFFSET ' + Labels[LblIdx].Name;
      Exit;
    End;
  End;

  If Mode32 Then
    FormatImmediateOperand := HexH(LongInt(Value), 8)
  Else
    FormatImmediateOperand := HexH(Word(Value), 4);
End;

{ ============================================================
  GENERATION DU FICHIER .ASM : SECTION DE DONNEES
  ============================================================ }

{ IsASMSafeChar - Teste si un caractere peut apparaitre directement dans
  une chaine entre apostrophes en syntaxe MASM (ASCII imprimable sauf
  l'apostrophe qui doit etre doublee). }
Function IsASMSafeChar(B : Byte) : Boolean;
Begin
  IsASMSafeChar := (B >= 32) And (B <= 126);
End;

{ EmitASMString - Emet une chaine ASCII detectee sous forme DB 'texte',0.
  Gere les apostrophes en les doublant ('') et les caracteres de controle
  courants (TAB=09h, CR=0Dh, LF=0Ah) en les emettant numeriquement.
  Parametres :
    F         : fichier de sortie
    Addr      : adresse de debut de la chaine dans l'image
    Mode32    : True si mode 32 bits (pour le format hex des commentaires)
  Retourne le nombre d'octets consommes (longueur chaine + NUL terminal). }
Function EmitASMString(Var F : Text; Addr : LongInt; Mode32 : Boolean) : LongInt;
Var
  StartAddr : LongInt;
  B         : Byte;
  InStr     : Boolean;  { on est en cours d'emission dans une chaine '' }
  LineStr   : TString;
  StrLen    : LongInt;
  First     : Boolean;  { premier element sur la ligne }
Begin
  StartAddr := Addr;
  LineStr := '        DB      ';
  InStr := False;
  First := True;

  { Parcourir la chaine jusqu'au NUL terminal }
  While Addr < ImageSize Do Begin
    B := ReadImageByte(Addr);
    If B = 0 Then Begin
      { Terminer la chaine en cours si necessaire }
      If InStr Then Begin
        LineStr := LineStr + '''';
        InStr := False;
      End;
      If Not First Then
        LineStr := LineStr + ',';
      LineStr := LineStr + '0';
      Inc(Addr);
      Break;
    End;
    If IsASMSafeChar(B) Then Begin
      If Not InStr Then Begin
        If Not First Then
          LineStr := LineStr + ',';
        LineStr := LineStr + '''';
        InStr := True;
      End;
      If Chr(B) = '''' Then
        LineStr := LineStr + ''''''  { doubler l'apostrophe }
      Else
        LineStr := LineStr + Chr(B);
    End Else Begin
      { Caractere non imprimable : emettre numeriquement }
      If InStr Then Begin
        LineStr := LineStr + '''';
        InStr := False;
      End;
      If Not First Then
        LineStr := LineStr + ',';
      LineStr := LineStr + HexH(B, 2);
    End;
    First := False;
    Inc(Addr);
    { Securite : limiter la longueur de la ligne }
    If Length(LineStr) > 200 Then Begin
      If InStr Then Begin
        LineStr := LineStr + '''';
        InStr := False;
      End;
      WriteLn(F, LineStr);
      LineStr := '        DB      ';
      First := True;
    End;
  End;
  If InStr Then
    LineStr := LineStr + '''';
  WriteLn(F, LineStr);
  StrLen := Addr - StartAddr;
  EmitASMString := StrLen;
End;

{ EmitASMPascalString - Emet une chaine Pascal courte sous la forme
  DB longueur,'texte'. Les caracteres de controle sont conserves sous forme
  numerique et les apostrophes sont doublees pour la syntaxe MASM. }
Function EmitASMPascalString(Var F : Text; Addr : LongInt) : LongInt;
Var
  StartAddr : LongInt;
  EndAddr   : LongInt;
  B         : Byte;
  InStr     : Boolean;
  LineStr   : TString;
  First     : Boolean;
Begin
  StartAddr := Addr;
  EndAddr := Addr + ReadImageByte(Addr) + 1;
  LineStr := '        DB      ' + IntToStr(ReadImageByte(Addr));
  Inc(Addr);
  InStr := False;
  First := False;

  While (Addr < EndAddr) And (Addr < ImageSize) Do Begin
    B := ReadImageByte(Addr);
    If IsASMSafeChar(B) Then Begin
      If Not InStr Then Begin
        If Not First Then LineStr := LineStr + ',';
        LineStr := LineStr + '''';
        InStr := True;
      End;
      If Chr(B) = '''' Then
        LineStr := LineStr + ''''''
      Else
        LineStr := LineStr + Chr(B);
    End Else Begin
      If InStr Then Begin
        LineStr := LineStr + '''';
        InStr := False;
      End;
      If Not First Then LineStr := LineStr + ',';
      LineStr := LineStr + HexH(B, 2);
    End;
    First := False;
    Inc(Addr);

    If Length(LineStr) > 200 Then Begin
      If InStr Then Begin
        LineStr := LineStr + '''';
        InStr := False;
      End;
      WriteLn(F, LineStr);
      LineStr := '        DB      ';
      First := True;
    End;
  End;
  If InStr Then LineStr := LineStr + '''';
  WriteLn(F, LineStr);
  EmitASMPascalString := Addr - StartAddr;
End;

{ WriteASMDataRange - Emet les donnees d'une plage d'adresses avec les
  directives DB, DW, DD. Detecte les chaines ASCII (BF_STRING) et les
  emet avec DB 'texte',0. Regroupe les octets consecutifs non-chaine en
  lignes de DB xx,xx,xx,... (16 octets max par ligne). Emet les entrees
  de table de saut (BF_JUMPTBL) en DD avec le label correspondant.
  Genere des labels pour les variables referencees.
  Parametres :
    F         : fichier de sortie
    StartAddr : adresse de debut dans l'image
    EndAddr   : adresse de fin (exclue) dans l'image
    Mode32    : True si mode 32 bits }
Procedure WriteASMDataRange(Var F : Text; StartAddr, EndAddr : LongInt;
                             Mode32 : Boolean);
Var
  Addr      : LongInt;
  LblIdx    : LongInt;
  BFlag     : Byte;
  B         : Byte;
  LineStr   : TString;
  ByteCount : Integer;
  StrBytes  : LongInt;
  DWordVal  : LongInt;
  TargetLbl : LongInt;
Begin
  Addr := StartAddr;
  If EndAddr > ImageSize Then EndAddr := ImageSize;

  While Addr < EndAddr Do Begin
    { Determiner le flag de cet octet }
    BFlag := BF_UNKNOWN;
    If (ByteFlags <> Nil) And (Addr >= 0) And (Addr < ImageSize) Then
      BFlag := ByteFlags^[Addr];

    { Si c'est du code, sauter jusqu'au prochain non-code }
    If BFlag = BF_CODE Then Begin
      Inc(Addr);
      Continue;
    End;

    { Emettre un label si cette adresse en a un }
    LblIdx := FindLabel(Addr);
    If LblIdx >= 0 Then Begin
      WriteLn(F, Labels[LblIdx].Name, ':');
    End;

    { Chaine ASCII : emettre avec DB 'texte',0 }
    If BFlag = BF_STRING Then Begin
      StrBytes := EmitASMString(F, Addr, Mode32);
      If StrBytes < 1 Then StrBytes := 1;
      Addr := Addr + StrBytes;
      Continue;
    End;

    { Chaine Pascal courte : emettre longueur puis texte }
    If BFlag = BF_PSTRING Then Begin
      StrBytes := EmitASMPascalString(F, Addr);
      If StrBytes < 1 Then StrBytes := 1;
      Addr := Addr + StrBytes;
      Continue;
    End;

    { Table de saut : emettre en DD avec label si possible }
    If (BFlag = BF_JUMPTBL) And (Addr + 3 < EndAddr) Then Begin
      DWordVal := ReadImageDWord(Addr);
      TargetLbl := FindLabel(DWordVal);
      If TargetLbl >= 0 Then
        WriteLn(F, '        DD      OFFSET ', Labels[TargetLbl].Name)
      Else
        WriteLn(F, '        DD      ', HexH(DWordVal, 8));
      Addr := Addr + 4;
      Continue;
    End;

    { Padding : emettre en DB avec commentaire }
    If BFlag = BF_PADDING Then Begin
      B := ReadImageByte(Addr);
      { Compter les octets de padding consecutifs identiques }
      ByteCount := 0;
      While (Addr + ByteCount < EndAddr) And (ByteCount < 256) Do Begin
        If (ByteFlags <> Nil) And (ByteFlags^[Addr + ByteCount] = BF_PADDING) And
           (ReadImageByte(Addr + ByteCount) = B) Then
          Inc(ByteCount)
        Else
          Break;
      End;
      If ByteCount < 1 Then ByteCount := 1;
      If ByteCount > 1 Then
        WriteLn(F, '        DB      ', IntToStr(ByteCount), ' DUP(', HexH(B, 2), ')',
                '  ; padding')
      Else
        WriteLn(F, '        DB      ', HexH(B, 2), '  ; padding');
      Addr := Addr + ByteCount;
      Continue;
    End;

    { Donnees generiques (BF_DATA ou BF_UNKNOWN) : emettre en lignes de DB }
    LineStr := '        DB      ';
    ByteCount := 0;
    While (Addr < EndAddr) And (ByteCount < 16) Do Begin
      { Verifier le flag de l'octet courant }
      BFlag := BF_UNKNOWN;
      If (ByteFlags <> Nil) And (Addr >= 0) And (Addr < ImageSize) Then
        BFlag := ByteFlags^[Addr];
      { Arreter si on tombe sur du code, une chaine, un jump table ou un padding }
      If (BFlag = BF_CODE) Or (BFlag = BF_STRING) Or
         (BFlag = BF_PSTRING) Or
         (BFlag = BF_JUMPTBL) Or (BFlag = BF_PADDING) Then
        Break;
      { Arreter si l'adresse suivante a un label (sauf le premier octet) }
      If (ByteCount > 0) And (FindLabel(Addr) >= 0) Then
        Break;
      B := ReadImageByte(Addr);
      If ByteCount > 0 Then
        LineStr := LineStr + ',';
      LineStr := LineStr + HexH(B, 2);
      Inc(ByteCount);
      Inc(Addr);
    End;
    If ByteCount > 0 Then
      WriteLn(F, LineStr);
    { Securite : si rien n'a ete emis, avancer d'un octet }
    If ByteCount = 0 Then Begin
      B := ReadImageByte(Addr);
      WriteLn(F, '        DB      ', HexH(B, 2));
      Inc(Addr);
    End;
  End;
End;

{ WriteASMDataDOS16 - Emet les donnees du segment de donnees pour un EXE
  DOS 16 bits. Parcourt l'image et emet les octets marques comme donnees
  (BF_DATA, BF_STRING, etc.) dans le segment DSEG. }
Procedure WriteASMDataDOS16(Var F : Text);
Begin
  WriteLn(F, '; Donnees extraites de l''image');
  WriteLn(F);
  WriteASMDataRange(F, 0, ImageSize, False);
End;

{ WriteASMDataPE32 - Emet les donnees pour une section PE 32 bits
  (section DATA ou CONST contenant des donnees initialisees).
  Parametres :
    F            : fichier de sortie
    SectionIndex : index de la section dans le tableau Sections[] }
Procedure WriteASMDataPE32(Var F : Text; SectionIndex : Integer);
Var
  SecStart : LongInt;
  SecEnd   : LongInt;
Begin
  SecStart := Sections[SectionIndex].VirtualAddress;
  SecEnd   := SecStart + Sections[SectionIndex].VirtualSize;
  If SecEnd > ImageSize Then SecEnd := ImageSize;
  WriteLn(F, '; Section a l''adresse RVA ', HexDWord(SecStart), 'h');
  WriteLn(F);
  WriteASMDataRange(F, SecStart, SecEnd, True);
End;

{ WriteASMBSSPE32 - Emet les donnees non-initialisees pour une section
  PE 32 bits (.bss). Genere des directives DB ? ou DUP(?) pour les
  variables, avec des labels aux adresses referencees.
  Parametres :
    F            : fichier de sortie
    SectionIndex : index de la section dans le tableau Sections[] }
Procedure WriteASMBSSPE32(Var F : Text; SectionIndex : Integer);
Var
  SecStart   : LongInt;
  SecEnd     : LongInt;
  Addr       : LongInt;
  LblIdx     : LongInt;
  NextLbl    : LongInt;
  BlockSize  : LongInt;
  I          : LongInt;
Begin
  SecStart := Sections[SectionIndex].VirtualAddress;
  SecEnd   := SecStart + Sections[SectionIndex].VirtualSize;
  If SecEnd > ImageSize Then SecEnd := ImageSize;
  Addr := SecStart;
  WriteLn(F, '; Donnees non-initialisees (BSS) a l''adresse RVA ',
          HexDWord(SecStart), 'h');
  WriteLn(F);

  While Addr < SecEnd Do Begin
    { Emettre un label si cette adresse en a un }
    LblIdx := FindLabel(Addr);
    If LblIdx >= 0 Then Begin
      { Trouver la prochaine adresse avec un label pour dimensionner le bloc }
      NextLbl := SecEnd;
      For I := 0 To LabelCount - 1 Do Begin
        If (Labels[I].Address > Addr) And (Labels[I].Address < NextLbl) Then
          NextLbl := Labels[I].Address;
      End;
      BlockSize := NextLbl - Addr;
      If BlockSize < 1 Then BlockSize := 1;
      WriteLn(F, Labels[LblIdx].Name, ':');
      If BlockSize > 1 Then
        WriteLn(F, '        DB      ', IntToStr(BlockSize), ' DUP(?)')
      Else
        WriteLn(F, '        DB      ?');
      Addr := Addr + BlockSize;
    End Else Begin
      { Pas de label : avancer en bloc jusqu'au prochain label ou fin }
      NextLbl := SecEnd;
      For I := 0 To LabelCount - 1 Do Begin
        If (Labels[I].Address > Addr) And (Labels[I].Address < NextLbl) Then
          NextLbl := Labels[I].Address;
      End;
      BlockSize := NextLbl - Addr;
      If BlockSize < 1 Then BlockSize := 1;
      If BlockSize > 1 Then
        WriteLn(F, '        DB      ', IntToStr(BlockSize), ' DUP(?)')
      Else
        WriteLn(F, '        DB      ?');
      Addr := Addr + BlockSize;
    End;
  End;
End;

{ ============================================================
  ETIQUETTES AUTOMATIQUES ET TABLE DES SYMBOLES
  ============================================================ }

{ FindLabelByName - Recherche un label dans la table par son nom.
  Retourne l'index du label si trouve, -1 sinon.
  La comparaison est insensible a la casse. }
Function FindLabelByName(AName : TString) : LongInt;
Var
  I    : LongInt;
  UName : TString;
  ULbl  : TString;
Begin
  UName := UpCaseStr(AName);
  For I := 0 To LabelCount - 1 Do Begin
    ULbl := UpCaseStr(Labels[I].Name);
    If ULbl = UName Then Begin
      FindLabelByName := I;
      Exit;
    End;
  End;
  FindLabelByName := -1;
End;

{ ResolveSymbolName - Retourne le meilleur nom disponible pour une adresse.
  Priorite : import/export (nom reel) > nom existant non-vide > generation auto.
  Si aucun label n'existe, retourne une chaine vide. }
Function ResolveSymbolName(Addr : LongInt; Mode32 : Boolean) : TString;
Var
  Idx : LongInt;
Begin
  Idx := FindLabel(Addr);
  If Idx >= 0 Then Begin
    { Le label existe, retourner son nom }
    If Labels[Idx].Name <> '' Then Begin
      ResolveSymbolName := Labels[Idx].Name;
      Exit;
    End;
    { Nom vide, generer un nom automatique }
    ResolveSymbolName := GenerateLabelName(Addr, Labels[Idx].IsProc, Mode32);
  End Else
    ResolveSymbolName := '';
End;

{ IsDataLabel - Teste si un label pointe vers une zone de donnees
  (BF_DATA, BF_STRING, BF_JUMPTBL, BF_PADDING ou BF_UNKNOWN).
  Retourne True si le label n'est pas dans du code. }
Function IsDataLabel(Addr : LongInt) : Boolean;
Var
  BF : Byte;
Begin
  IsDataLabel := False;
  If (ByteFlags = Nil) Or (Addr < 0) Or (Addr >= ImageSize) Then Exit;
  BF := ByteFlags^[Addr];
  IsDataLabel := (BF <> BF_CODE);
End;

{ CountConsecutiveDataBytes - Compte le nombre d'octets consecutifs de
  donnees (BF_DATA) a partir d'une adresse donnee, sans depasser un label.
  Utilise pour determiner la taille du bloc de donnees (dword, word, byte). }
Function CountConsecutiveDataBytes(Addr : LongInt) : LongInt;
Var
  Count : LongInt;
  Limit : LongInt;
Begin
  Count := 0;
  Limit := ImageSize;
  If Limit > Addr + 16 Then Limit := Addr + 16;
  While (Addr + Count < Limit) Do Begin
    If ByteFlags = Nil Then Break;
    If ByteFlags^[Addr + Count] <> BF_DATA Then Break;
    { S'arreter si on rencontre un autre label (sauf le premier octet) }
    If (Count > 0) And (FindLabel(Addr + Count) >= 0) Then Break;
    Inc(Count);
  End;
  CountConsecutiveDataBytes := Count;
End;

{ IsRelocatedAddress - Teste si une adresse est une position relogee
  (contient un offset/pointeur). Retourne True si l'adresse fait partie
  d'un relogement MZ ou PE. }
Function IsRelocatedAddress(Addr : LongInt) : Boolean;
Begin
  IsRelocatedAddress := False;
  If (RelocFlags <> Nil) And (Addr >= 0) And (Addr < ImageSize) Then Begin
    If RelocFlags^[Addr] = 1 Then
      IsRelocatedAddress := True;
  End;
End;

{ RefineDataLabels - Parcourt la table des labels et ameliore les noms
  des labels de donnees generiques (loc_XXXX) en noms plus specifiques
  selon le type de donnees :
    - off_XXXX  : offset/pointeur (adresse relogee)
    - dword_XXXX : donnee de 4 octets
    - word_XXXX  : donnee de 2 octets
    - byte_XXXX  : donnee de 1 octet
  Les labels deja nommes (aStr_, jtbl_, imports, exports, sub_) ne sont
  pas modifies. }
Procedure RefineDataLabels(Mode32 : Boolean);
Var
  I         : LongInt;
  Addr      : LongInt;
  OldName   : TString;
  NewName   : TString;
  DataSize  : LongInt;
  AddrStr   : TString;
  Prefix    : TString;
  Refined   : LongInt;
Begin
  Refined := 0;
  For I := 0 To LabelCount - 1 Do Begin
    Addr := Labels[I].Address;
    OldName := Labels[I].Name;
    { Ne pas modifier les imports, exports ou procedures }
    If Labels[I].IsImport Then Continue;
    If Labels[I].IsExport Then Continue;
    If Labels[I].IsProc Then Continue;
    { Ne modifier que les labels loc_XXXX (generes automatiquement pour du code) }
    If Length(OldName) < 4 Then Continue;
    If Copy(OldName, 1, 4) <> 'loc_' Then Continue;
    { Verifier que l'adresse pointe vers des donnees }
    If Not IsDataLabel(Addr) Then Continue;
    { Generer le suffixe d'adresse }
    If Mode32 Then
      AddrStr := HexDWord(Addr)
    Else
      AddrStr := HexWord(Word(Addr));
    { Determiner le type de donnees }
    If IsRelocatedAddress(Addr) Then Begin
      { C'est un pointeur/offset reloge }
      Prefix := 'off_';
    End Else Begin
      { Classifier selon la taille du bloc de donnees }
      DataSize := CountConsecutiveDataBytes(Addr);
      If DataSize >= 4 Then
        Prefix := 'dword_'
      Else If DataSize >= 2 Then
        Prefix := 'word_'
      Else
        Prefix := 'byte_';
    End;
    NewName := Prefix + AddrStr;
    Labels[I].Name := NewName;
    Inc(Refined);
  End;
  If OptVerbose And (Refined > 0) Then
    WriteLn('  Labels de donnees raffines : ', Refined);
End;

{ ParseHexValue - Convertit une chaine hexadecimale en LongInt.
  Accepte les prefixes 0x, $, et les suffixes h.
  Retourne True si la conversion a reussi. }
Function ParseHexValue(S : TString; Var Value : LongInt) : Boolean;
Var
  I      : Integer;
  C      : Char;
  Digit  : Integer;
  Result : LongInt;
Begin
  ParseHexValue := False;
  { Retirer espaces de debut/fin }
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  If Length(S) = 0 Then Exit;
  { Retirer prefixes 0x ou $ }
  If (Length(S) >= 2) And (S[1] = '0') And ((S[2] = 'x') Or (S[2] = 'X')) Then
    Delete(S, 1, 2)
  Else If S[1] = '$' Then
    Delete(S, 1, 1);
  { Retirer suffixe h }
  If (Length(S) > 0) And ((S[Length(S)] = 'h') Or (S[Length(S)] = 'H')) Then
    Delete(S, Length(S), 1);
  If Length(S) = 0 Then Exit;
  Result := 0;
  For I := 1 To Length(S) Do Begin
    C := S[I];
    If (C >= '0') And (C <= '9') Then
      Digit := Ord(C) - Ord('0')
    Else If (C >= 'A') And (C <= 'F') Then
      Digit := Ord(C) - Ord('A') + 10
    Else If (C >= 'a') And (C <= 'f') Then
      Digit := Ord(C) - Ord('a') + 10
    Else
      Exit;  { caractere invalide }
    Result := Result * 16 + Digit;
  End;
  Value := Result;
  ParseHexValue := True;
End;

{ TrimLeft - Retire les espaces en debut de chaine }
Function TrimLeft(S : TString) : TString;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  TrimLeft := S;
End;

{ TrimRight - Retire les espaces en fin de chaine }
Function TrimRight(S : TString) : TString;
Begin
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  TrimRight := S;
End;

{ TrimStr - Retire les espaces en debut et fin de chaine }
Function TrimStr(S : TString) : TString;
Begin
  TrimStr := TrimRight(TrimLeft(S));
End;

{ ParseMapLine - Tente de parser une ligne de fichier .MAP pour en
  extraire un symbole avec son adresse. Supporte les formats courants :
    - Microsoft LINK : "  0001:00000010  _symbol  00401010  module.obj"
    - Borland TLINK  : "  0001:0010  _symbol"
    - Adresse simple  : "00401010 _symbol"
  Retourne True si un symbole a ete extrait avec succes.
  L'adresse retournee est un offset lineaire (pour MZ : segment*16+offset,
  pour PE : le RVA apres le ':' seulement). }
Function ParseMapLine(Line : TString; Mode32 : Boolean;
                      Var Addr : LongInt; Var SymName : TString) : Boolean;
Var
  S       : TString;
  ColPos  : Integer;
  SegStr  : TString;
  OfsStr  : TString;
  SegVal  : LongInt;
  OfsVal  : LongInt;
  I       : Integer;
  NameStart : Integer;
Begin
  ParseMapLine := False;
  S := TrimStr(Line);
  If Length(S) = 0 Then Exit;
  { Ignorer les lignes de commentaire ou d'en-tete }
  If S[1] = ';' Then Exit;
  If S[1] = '-' Then Exit;
  If S[1] = '=' Then Exit;
  { Chercher le format segment:offset }
  ColPos := 0;
  For I := 1 To Length(S) Do Begin
    If S[I] = ':' Then Begin
      ColPos := I;
      Break;
    End;
    If S[I] = ' ' Then Break; { pas de ':' dans le premier mot }
  End;
  If ColPos > 1 Then Begin
    { Format segment:offset nom }
    SegStr := Copy(S, 1, ColPos - 1);
    { Extraire l'offset apres le ':' }
    I := ColPos + 1;
    While (I <= Length(S)) And (S[I] <> ' ') And (S[I] <> #9) Do Inc(I);
    OfsStr := Copy(S, ColPos + 1, I - ColPos - 1);
    { Parser segment et offset }
    If Not ParseHexValue(SegStr, SegVal) Then Exit;
    If Not ParseHexValue(OfsStr, OfsVal) Then Exit;
    { Calculer l'adresse lineaire }
    If Mode32 Then
      Addr := OfsVal  { PE : l'offset est le RVA direct }
    Else
      Addr := SegVal * 16 + OfsVal;  { DOS : segment*16 + offset }
    { Extraire le nom du symbole (premier mot apres les espaces) }
    While (I <= Length(S)) And ((S[I] = ' ') Or (S[I] = #9)) Do Inc(I);
    If I > Length(S) Then Exit;  { pas de nom }
    NameStart := I;
    While (I <= Length(S)) And (S[I] <> ' ') And (S[I] <> #9) Do Inc(I);
    SymName := Copy(S, NameStart, I - NameStart);
    If Length(SymName) = 0 Then Exit;
    ParseMapLine := True;
  End Else Begin
    { Format adresse_hex nom (sans segment) }
    I := 1;
    While (I <= Length(S)) And (S[I] <> ' ') And (S[I] <> #9) Do Inc(I);
    OfsStr := Copy(S, 1, I - 1);
    If Not ParseHexValue(OfsStr, OfsVal) Then Exit;
    Addr := OfsVal;
    { Extraire le nom }
    While (I <= Length(S)) And ((S[I] = ' ') Or (S[I] = #9)) Do Inc(I);
    If I > Length(S) Then Exit;
    NameStart := I;
    While (I <= Length(S)) And (S[I] <> ' ') And (S[I] <> #9) Do Inc(I);
    SymName := Copy(S, NameStart, I - NameStart);
    If Length(SymName) = 0 Then Exit;
    ParseMapLine := True;
  End;
End;

{ LoadMapFile - Charge un fichier .MAP et importe les symboles dans
  la table des labels. Les symboles du fichier MAP ont la priorite
  la plus elevee et remplacent les noms auto-generes.
  Si un label existe deja a l'adresse, son nom est mis a jour.
  Sinon, un nouveau label est ajoute. }
Procedure LoadMapFile(FileName : TString; Mode32 : Boolean);
Var
  MapFile     : Text;
  Line        : TString;
  Addr        : LongInt;
  SymName     : TString;
  LblIdx      : LongInt;
  Loaded      : LongInt;
  Skipped     : LongInt;
Begin
  Loaded := 0;
  Skipped := 0;
  WriteLn('Chargement du fichier MAP : ', FileName);
  Assign(MapFile, FileName);
  Reset(MapFile);
  If IOResult <> 0 Then Begin
    WriteLn('Erreur : impossible d''ouvrir le fichier MAP ', FileName);
    Exit;
  End;
  While Not Eof(MapFile) Do Begin
    ReadLn(MapFile, Line);
    If ParseMapLine(Line, Mode32, Addr, SymName) Then Begin
      { Verifier que l'adresse est dans l'image }
      If (Addr < 0) Or (Addr >= ImageSize) Then Begin
        Inc(Skipped);
        Continue;
      End;
      { Chercher si un label existe deja a cette adresse }
      LblIdx := FindLabel(Addr);
      If LblIdx >= 0 Then Begin
        { Remplacer le nom auto-genere par le nom du MAP }
        Labels[LblIdx].Name := SymName;
      End Else Begin
        { Ajouter un nouveau label }
        AddLabel(Addr, SymName, False, False, False);
      End;
      Inc(Loaded);
    End;
  End;
  Close(MapFile);
  WriteLn('  Symboles charges depuis MAP : ', Loaded);
  If Skipped > 0 Then
    WriteLn('  Symboles ignores (hors image) : ', Skipped);
End;

{ BuildSymbolTable - Orchestre la construction de la table de symboles
  unifiant tous les labels. Les etapes sont :
  1. Si un fichier .MAP est fourni, charger les symboles
  2. Raffiner les labels de donnees (loc_ -> dword_/word_/byte_/off_)
  3. Trier les labels par adresse pour faciliter la recherche }
Procedure BuildSymbolTable(Mode32 : Boolean);
Var
  SymCount : LongInt;
  ProcLabels : LongInt;
  DataLabels : LongInt;
  ImpLabels  : LongInt;
  ExpLabels  : LongInt;
  I          : LongInt;
Begin
  WriteLn('Construction de la table des symboles...');
  { Etape 1 : charger le fichier .MAP si fourni }
  If OptUseMap And (MapFileName <> '') Then
    LoadMapFile(MapFileName, Mode32);
  { Etape 2 : raffiner les labels de donnees }
  RefineDataLabels(Mode32);
  { Etape 3 : trier les labels }
  SortLabels;
  { Statistiques }
  SymCount := LabelCount;
  ProcLabels := 0;
  DataLabels := 0;
  ImpLabels := 0;
  ExpLabels := 0;
  For I := 0 To LabelCount - 1 Do Begin
    If Labels[I].IsProc Then Inc(ProcLabels);
    If Labels[I].IsImport Then Inc(ImpLabels);
    If Labels[I].IsExport Then Inc(ExpLabels);
    If (Not Labels[I].IsProc) And (Not Labels[I].IsImport)
       And (Not Labels[I].IsExport) Then Inc(DataLabels);
  End;
  WriteLn('Table des symboles construite :');
  WriteLn('  Total symboles    : ', SymCount);
  WriteLn('  Sous-programmes   : ', ProcLabels);
  WriteLn('  Labels de donnees : ', DataLabels);
  WriteLn('  Imports           : ', ImpLabels);
  WriteLn('  Exports           : ', ExpLabels);
  If OptVerbose Then Begin
    WriteLn('Detail des symboles :');
    For I := 0 To LabelCount - 1 Do Begin
      Write('  ', Labels[I].Name, ' @ ');
      If Mode32 Then
        Write('$', HexDWord(Labels[I].Address))
      Else
        Write('$', HexWord(Word(Labels[I].Address)));
      If Labels[I].IsProc Then Write(' [PROC]');
      If Labels[I].IsImport Then Write(' [IMPORT]');
      If Labels[I].IsExport Then Write(' [EXPORT]');
      WriteLn;
    End;
  End;
End;

{ Ecrit les directives de modele et segments pour un EXE DOS 16 bits.
  Genere .MODEL SMALL, .STACK, et les directives SEGMENT/ENDS. }
Procedure WriteASMDirectivesDOS16(Var F : Text);
Begin
  WriteLn(F, '.8086');
  WriteLn(F, '.MODEL SMALL');
  WriteLn(F);
  { Pile : SP initial = taille de la pile pour MZ DOS }
  WriteLn(F, '.STACK ', HexH(EntrySP, 4), '  ; SP initial');
  WriteLn(F);
  { Segment de donnees }
  WriteLn(F, 'DSEG SEGMENT PARA PUBLIC ''DATA''');
  WriteLn(F);
  WriteASMDataDOS16(F);
  WriteLn(F);
  WriteLn(F, 'DSEG ENDS');
  WriteLn(F);
  { Segment de code }
  WriteLn(F, 'CSEG SEGMENT PARA PUBLIC ''CODE''');
  WriteLn(F, '  ASSUME CS:CSEG, DS:DSEG, SS:STACK');
  WriteLn(F);
  WriteASMCodeDOS16(F);
  WriteLn(F);
  WriteLn(F, 'CSEG ENDS');
  WriteLn(F);
  WriteLn(F, 'END');
End;

{ Ecrit les directives de modele et segments pour un PE 32 bits.
  Genere .386, .MODEL FLAT, STDCALL, et les sections. }
Procedure WriteASMDirectivesPE32(Var F : Text);
Var
  I       : Integer;
  SecName : TString;
  IsCode  : Boolean;
  IsData  : Boolean;
  IsBSS   : Boolean;
Begin
  WriteLn(F, '.386');
  WriteLn(F, '.MODEL FLAT, STDCALL');
  WriteLn(F, 'OPTION CASEMAP:NONE');
  WriteLn(F);
  { Declarations d'imports }
  WriteASMExterns(F);
  { Declarations d'exports }
  WriteASMPublics(F);
  { Generer les sections PE }
  For I := 0 To SectionCount - 1 Do Begin
    SecName := GetSectionName(Sections[I]);
    IsCode := ((Sections[I].Characteristics And IMAGE_SCN_CNT_CODE) <> 0) Or
              ((Sections[I].Characteristics And IMAGE_SCN_MEM_EXECUTE) <> 0);
    IsData := (Sections[I].Characteristics And IMAGE_SCN_CNT_INITIALIZED_DATA) <> 0;
    IsBSS  := (Sections[I].Characteristics And IMAGE_SCN_CNT_UNINITIALIZED_DATA) <> 0;
    If IsCode Then Begin
      WriteLn(F, '; --- Section ', SecName, ' (CODE) ---');
      WriteLn(F, '.CODE');
      WriteLn(F);
      WriteASMCodePE32(F, I);
      WriteLn(F);
    End Else If IsBSS Then Begin
      WriteLn(F, '; --- Section ', SecName, ' (BSS) ---');
      WriteLn(F, '.DATA?');
      WriteLn(F);
      WriteASMBSSPE32(F, I);
      WriteLn(F);
    End Else If IsData Then Begin
      If (Sections[I].Characteristics And IMAGE_SCN_MEM_WRITE) <> 0 Then Begin
        WriteLn(F, '; --- Section ', SecName, ' (DATA) ---');
        WriteLn(F, '.DATA');
      End Else Begin
        WriteLn(F, '; --- Section ', SecName, ' (CONST) ---');
        WriteLn(F, '.CONST');
      End;
      WriteLn(F);
      WriteASMDataPE32(F, I);
      WriteLn(F);
    End Else Begin
      WriteLn(F, '; --- Section ', SecName, ' (', SectionFlagsStr(Sections[I].Characteristics), ') ---');
      WriteLn(F);
    End;
  End;
  WriteLn(F, 'END');
End;

{ Orchestre la generation de l'en-tete du fichier .ASM.
  Cree le fichier de sortie, ecrit l'en-tete avec commentaires,
  puis les directives adaptees au format (DOS 16 ou PE 32 bits). }
Procedure GenerateASMHeader;
Var
  F    : Text;
  K    : Integer;
  Ok   : Boolean;
  Cand : TString;
Begin
  { Le fichier demande, puis le repertoire courant, puis D:\ et C:\
    (programme lu sur le CD-ROM, en lecture seule) }
  K := 0;
  Repeat
    Cand := OutCandidate(OutputFileName, K);
    Assign(F, Cand);
    Rewrite(F);
    Ok := IOResult = 0;
    Inc(K);
  Until Ok Or (K > OutLast);
  If Not Ok Then Begin
    WriteLn('Erreur : impossible de cr'#130'er le fichier ', OutputFileName);
    Halt(2);
  End;
  OutputFileName := Cand;
  WriteLn('G'#130'n'#130'ration du fichier .ASM : ', OutputFileName);
  { En-tete avec commentaires }
  WriteASMHeader(F);
  { Directives et segments selon le format }
  If IsPEFile Then
    WriteASMDirectivesPE32(F)
  Else
    WriteASMDirectivesDOS16(F);
  Close(F);
  WriteLn('Fichier .ASM genere avec succes.');
End;

{ ============================================================
  VERIFICATION FINALE ET RAPPORT
  ============================================================ }

{ VerifyASMCoherence - Verifie la coherence du desassemblage :
  1. Pas de labels en double (meme adresse et meme nom)
  2. Toutes les references croisees ont un label cible
  3. Les noms de labels sont uniques
  Retourne True si tout est coherent, False sinon. }
Function VerifyASMCoherence : Boolean;
Var
  I, J     : LongInt;
  Errors   : LongInt;
  Found    : Boolean;
Begin
  Errors := 0;
  { Verification 1 : labels uniques par nom }
  For I := 0 To LabelCount - 2 Do Begin
    For J := I + 1 To LabelCount - 1 Do Begin
      If (Labels[I].Name = Labels[J].Name) And
         (Labels[I].Address <> Labels[J].Address) Then Begin
        If OptVerbose Then
          WriteLn('  Avertissement : label duplique "', Labels[I].Name,
                  '" aux adresses $', HexDWord(Labels[I].Address),
                  ' et $', HexDWord(Labels[J].Address));
        Inc(Errors);
      End;
    End;
  End;
  { Verification 2 : chaque cible de reference croisee a un label }
  For I := 0 To XRefCount - 1 Do Begin
    Found := False;
    For J := 0 To LabelCount - 1 Do Begin
      If Labels[J].Address = XRefs[I].ToAddr Then Begin
        Found := True;
        Break;
      End;
    End;
    If Not Found Then Begin
      If OptVerbose Then
        WriteLn('  Avertissement : reference croisee vers $',
                HexDWord(XRefs[I].ToAddr), ' sans label correspondant');
      Inc(Errors);
    End;
  End;
  If Errors = 0 Then
    WriteLn('Verification de coherence : OK (aucune anomalie)')
  Else
    WriteLn('Verification de coherence : ', Errors, ' anomalie(s) detectee(s)');
  VerifyASMCoherence := (Errors = 0);
End;

{ GetFileSize - Retourne la taille d'un fichier en octets, ou -1 si erreur }
Function GetFileSize(Const FileName : TString) : LongInt;
Var
  F    : File Of Byte;
  Size : LongInt;
Begin
  Assign(F, FileName);
  Reset(F);
  If IOResult <> 0 Then Begin
    GetFileSize := -1;
    Exit;
  End;
  Size := System.FileSize(F);
  Close(F);
  GetFileSize := Size;
End;

{ DisplayFinalReport - Affiche le rapport final du desassemblage.
  Toujours affiche le resume principal.
  Si OptVerbose, affiche des statistiques detaillees. }
Procedure DisplayFinalReport;
Var
  ASMSize   : LongInt;
  NbImport  : LongInt;
  NbExport  : LongInt;
  NbProc    : LongInt;
  I         : LongInt;
Begin
  WriteLn;
  WriteLn('============================================================');
  WriteLn('  RAPPORT FINAL');
  WriteLn('============================================================');
  WriteLn;
  { Compter les sous-programmes parmi les labels }
  NbProc := 0;
  NbImport := 0;
  NbExport := 0;
  For I := 0 To LabelCount - 1 Do Begin
    If Labels[I].IsProc Then Inc(NbProc);
    If Labels[I].IsImport Then Inc(NbImport);
    If Labels[I].IsExport Then Inc(NbExport);
  End;
  WriteLn('  Fichier source          : ', InputFileName);
  WriteLn('  Fichier ASM genere      : ', OutputFileName);
  If IsPEFile Then
    WriteLn('  Format                  : PE 32 bits (Windows)')
  Else
    WriteLn('  Format                  : MZ 16 bits (DOS)');
  WriteLn;
  WriteLn('  Instructions analysees  : ', InstrCount);
  WriteLn('  Sous-programmes         : ', NbProc);
  WriteLn('  Labels generes          : ', LabelCount);
  WriteLn('  References croisees     : ', XRefCount);
  WriteLn('  Imports                 : ', ImportCount);
  WriteLn('  Exports                 : ', ExportCount);
  WriteLn('  Octets de donnees       : ', DataBytes);
  WriteLn('  Chaines ASCII           : ', StringCount);
  WriteLn('  References chaines      : ', StringRefCount);
  WriteLn('  Tables de saut          : ', JumpTblCount);
  { Taille du fichier ASM genere }
  ASMSize := GetFileSize(OutputFileName);
  If ASMSize >= 0 Then
    WriteLn('  Taille du fichier .ASM  : ', ASMSize, ' octets')
  Else
    WriteLn('  Taille du fichier .ASM  : (non disponible)');
  WriteLn('  Taille de l''image       : ', ImageSize, ' octets');
  { Statistiques detaillees en mode verbose }
  If OptVerbose Then Begin
    WriteLn;
    WriteLn('  --- Statistiques detaillees ---');
    If IsPEFile Then Begin
      WriteLn('  Point d''entree PE       : $', HexDWord(PEEntryPointRVA));
      WriteLn('  Nombre de sections      : ', SectionCount);
      WriteLn('  Relogements PE          : ', PERelocCount);
      For I := 0 To SectionCount - 1 Do Begin
        WriteLn('    Section ', GetSectionName(Sections[I]),
                ' : VA=$', HexDWord(Sections[I].VirtualAddress),
                ' Taille=$', HexDWord(Sections[I].VirtualSize));
      End;
    End Else Begin
      WriteLn('  Point d''entree DOS      : ',
              HexWord(EntryCS), ':', HexWord(EntryIP));
      WriteLn('  Pile initiale           : ',
              HexWord(EntrySS), ':', HexWord(EntrySP));
      WriteLn('  Segment de base         : ', HexWord(BaseSegment));
      WriteLn('  Relogements MZ          : ', MZRelocCount);
    End;
    WriteLn('  Labels de type PROC     : ', NbProc);
    WriteLn('  Labels de type IMPORT   : ', NbImport);
    WriteLn('  Labels de type EXPORT   : ', NbExport);
  End;
  WriteLn;
  WriteLn('============================================================');
End;

{ ============================================================
  ANALYSE DES OPTIONS DE LIGNE DE COMMANDE
  ============================================================ }

Procedure ShowHelp;Begin
 WriteLn('DISEXE v', DISEXE_VERSION, ' - d'#130'sassembleur de fichiers EXE (MZ DOS 16 bits / PE 32 bits)');
 WriteLn;
 WriteLn('Syntaxe : DISEXE [options] fichier.exe');
 WriteLn;
 WriteLn('Options :');
 WriteLn('  -16 ou /16       Forcer le mode 16 bits (DOS)');
 WriteLn('  -32 ou /32       Forcer le mode 32 bits (PE)');
 WriteLn('  -o fichier       Nom du fichier .ASM de sortie (/O:fichier)');
 WriteLn('  -map fichier     Charger un fichier .MAP pour les symboles (/MAP:fichier)');
 WriteLn('  -v ou /V         Mode d'#130'taill'#130);
 WriteLn('  -hex ou /HEX     Inclure les octets en hexad'#130'cimal en commentaire');
 WriteLn('  -h ou /?         Afficher cette aide');
 WriteLn;
 WriteLn('Sans -o, le fichier .ASM porte le nom du programme ; s''il ne peut pas');
 WriteLn('etre cr'#130#130' (CD-ROM), il est '#130'crit dans le r'#130'pertoire courant, puis en D:\ ou C:\.');
 WriteLn('Exemple : DISEXE /HEX C:\SORT.EXE /O:D:\SORT.ASM');
 Halt(0);
End;

Procedure ParseArgs;
Var
 I : Integer;
 Arg, U : TString;
Begin
 InputFileName := '';
 OutputFileName := '';
 MapFileName := '';
 OptForce16 := False;
 OptForce32 := False;
 OptVerbose := False;
 OptHex := False;
 OptUseMap := False;
 I := 1;
 While I <= ParamCount Do Begin
  Arg := ParamStr(I);
  U := UpCaseStr(Arg);
  { Les options s'ecrivent avec - ou / (forme OS/2), en majuscules ou
    en minuscules ; /O:fichier et /MAP:fichier equivalent a -o et -map }
  If (U <> '') And (U[1] = '/') Then U[1] := '-';
  If (U = '-16') Then
   OptForce16 := True
  Else If (U = '-32') Then
   OptForce32 := True
  Else If (U = '-V') Then
   OptVerbose := True
  Else If (U = '-HEX') Then
   OptHex := True
  Else If (U = '-H') Or (U = '-?') Or (U = '--HELP') Then
   ShowHelp
  Else If (Copy(U, 1, 3) = '-O:') And (Length(U) > 3) Then
   OutputFileName := Copy(Arg, 4, 255)
  Else If (Copy(U, 1, 5) = '-MAP:') And (Length(U) > 5) Then Begin
   MapFileName := Copy(Arg, 6, 255);
   OptUseMap := True;
  End
  Else If (U = '-O') And (I < ParamCount) Then Begin
   Inc(I);
   OutputFileName := ParamStr(I);
  End
  Else If (U = '-MAP') And (I < ParamCount) Then Begin
   Inc(I);
   MapFileName := ParamStr(I);
   OptUseMap := True;
  End
  Else If (Arg <> '') And (Arg[1] <> '-') And (Arg[1] <> '/') And (InputFileName = '') Then
   InputFileName := Arg
  Else Begin
   WriteLn('Option inconnue : ', Arg);
   Halt(1);
  End;
  Inc(I);
 End;
 If InputFileName = '' Then Begin
  WriteLn('Erreur : aucun fichier d''entr'#130'e sp'#130'cifi'#130'.');
  WriteLn('Utilisez DISEXE /? pour l''aide.');
  Halt(1);
 End;
 If OutputFileName = '' Then
  OutputFileName := ChangeFileExt(InputFileName, '.ASM');
End;

{ ============================================================
  LECTURE DE L'ENTETE MZ
  ============================================================ }

Function ReadMZHeader : Boolean;
Var
 BytesRead : Word;
Begin
 ReadMZHeader := False;
 Assign(InFile, InputFileName);
 Reset(InFile, 1);
 If IOResult <> 0 Then Begin
  WriteLn('Erreur : impossible d''ouvrir ', InputFileName);
  Exit;
 End;
 BlockRead(InFile, MZHeader, SizeOf(TMZHeader), BytesRead);
 If (IOResult <> 0) Or (BytesRead < SizeOf(TMZHeader)) Then Begin
  WriteLn('Erreur : fichier trop petit pour un entete MZ.');
  Close(InFile);
  Exit;
 End;
 {$IFDEF OS2PC}
 { Programme compresse par MKZEXE (signature OS2Z en 1Ch) ? }
 FillChar(ZName, SizeOf(ZName), 0);
 For BytesRead := 1 To Length(InputFileName) Do
  If BytesRead < 260 Then ZName[BytesRead - 1] := Ord(InputFileName[BytesRead]);
 FillChar(ZBlk, SizeOf(ZBlk), 0);
 ZComp := KTaskCtl(131, LongInt(@ZName[0]), LongInt(@ZBlk[0]), 0) = 1;
 If ZComp And OptVerbose Then
  WriteLn('Programme compresse (OS2Z) : sections lues dans le programme d''origine.');
 {$ENDIF}
 If (MZHeader.Signature <> MZ_SIGNATURE) And
    (MZHeader.Signature <> ZM_SIGNATURE) Then Begin
  WriteLn('Erreur : signature MZ invalide ($', HexWord(MZHeader.Signature), ').');
  Close(InFile);
  Exit;
 End;
 ReadMZHeader := True;
End;

{ ============================================================
  DETECTION PE
  ============================================================ }

Function DetectPE : Boolean;
Var
 Sig : LongInt;
 BytesRead : Word;
 PEOfs : LongInt;
Begin
 DetectPE := False;
 IsPEFile := False;
 { Lire l'offset PE a la position $3C de l'entete MZ }
 Seek(InFile, $3C);
 If IOResult <> 0 Then Exit;
 BlockRead(InFile, PEOfs, 4, BytesRead);
 If (IOResult <> 0) Or (BytesRead < 4) Then Exit;
 If (PEOfs < $40) Or (PEOfs > FileSize(InFile) - 4) Then Exit;
 PEOffset := PEOfs;
 { Verifier la signature PE }
 Seek(InFile, PEOfs);
 If IOResult <> 0 Then Exit;
 BlockRead(InFile, Sig, 4, BytesRead);
 If (IOResult <> 0) Or (BytesRead < 4) Then Exit;
 If Sig = PE_SIGNATURE Then Begin
  IsPEFile := True;
  DetectPE := True;
 End;
End;

{ ============================================================
  LECTURE DES ENTETES PE
  ============================================================ }

Function ReadPEHeaders : Boolean;
Var
 BytesRead : Word;
 I         : Integer;
 NumDirs   : LongInt;
Begin
 ReadPEHeaders := False;
 { Positionner apres la signature PE (4 octets) }
 Seek(InFile, PEOffset + 4);
 If IOResult <> 0 Then Begin
  WriteLn('Erreur : impossible de positionner a l''entete PE.');
  Exit;
 End;
 { Lire IMAGE_FILE_HEADER (20 octets) }
 BlockRead(InFile, PEFileHeader, SizeOf(TPEFileHeader), BytesRead);
 If (IOResult <> 0) Or (BytesRead < SizeOf(TPEFileHeader)) Then Begin
  WriteLn('Erreur : lecture IMAGE_FILE_HEADER echouee.');
  Exit;
 End;
 { Valider Machine = i386 }
 If PEFileHeader.Machine <> IMAGE_FILE_MACHINE_I386 Then Begin
  WriteLn('Erreur : Machine non supportee ($', HexWord(PEFileHeader.Machine),
          '). Seul i386 ($014C) est supporte.');
  Exit;
 End;
 { Lire IMAGE_OPTIONAL_HEADER32 }
 BlockRead(InFile, PEOptHeader, SizeOf(TPEOptionalHeader), BytesRead);
 If (IOResult <> 0) Or (BytesRead < SizeOf(TPEOptionalHeader)) Then Begin
  WriteLn('Erreur : lecture IMAGE_OPTIONAL_HEADER32 echouee.');
  Exit;
 End;
 { Valider Magic = PE32 }
 If PEOptHeader.Magic <> PE32_MAGIC Then Begin
  WriteLn('Erreur : Magic non supporte ($', HexWord(PEOptHeader.Magic),
          '). Seul PE32 ($010B) est supporte.');
  Exit;
 End;
 { Lire le DataDirectory }
 NumDirs := PEOptHeader.NumberOfRvaAndSizes;
 If NumDirs > MAX_DATA_DIRS Then NumDirs := MAX_DATA_DIRS;
 { Initialiser toutes les entrees a zero }
 For I := 0 To MAX_DATA_DIRS - 1 Do Begin
  DataDirs[I].VirtualAddress := 0;
  DataDirs[I].Size := 0;
 End;
 { Lire les entrees du DataDirectory }
 For I := 0 To NumDirs - 1 Do Begin
  BlockRead(InFile, DataDirs[I], SizeOf(TDataDirectory), BytesRead);
  If (IOResult <> 0) Or (BytesRead < SizeOf(TDataDirectory)) Then Begin
   WriteLn('Erreur : lecture DataDirectory[', I, '] echouee.');
   Exit;
  End;
 End;
 { Nombre de sections }
 SectionCount := PEFileHeader.NumberOfSections;
 If SectionCount > MAX_SECTIONS Then SectionCount := MAX_SECTIONS;
 ReadPEHeaders := True;
End;

{ ============================================================
  LECTURE DES SECTIONS PE
  ============================================================ }

Function ReadPESections : Boolean;
Var
 BytesRead : Word;
 I         : Integer;
 SectOfs   : LongInt;
Begin
 ReadPESections := False;
 { Les section headers se trouvent apres PE sig + FILE_HEADER + OptionalHeader }
 SectOfs := PEOffset + 4 + SizeOf(TPEFileHeader) + PEFileHeader.SizeOfOptionalHeader;
 Seek(InFile, SectOfs);
 If IOResult <> 0 Then Begin
  WriteLn('Erreur : impossible de positionner aux section headers.');
  Exit;
 End;
 { Lire chaque section header (40 octets) }
 For I := 0 To SectionCount - 1 Do Begin
  BlockRead(InFile, Sections[I], SizeOf(TPESectionHeader), BytesRead);
  If (IOResult <> 0) Or (BytesRead < SizeOf(TPESectionHeader)) Then Begin
   WriteLn('Erreur : lecture section header #', I, ' echouee.');
   Exit;
  End;
 End;
 ReadPESections := True;
End;

{ ============================================================
  CHARGEMENT DE L'IMAGE PE 32 BITS
  ============================================================ }

Function LoadPE32Image : Boolean;
Var
 BytesRead  : Word;
 I          : Integer;
 LoadSize   : LongInt;
 Remaining  : LongInt;
 FileOfs    : LongInt;
 BufOfs     : LongInt;
 ChunkSize  : Word;
Begin
 LoadPE32Image := False;
 { Taille de l'image = SizeOfImage de l'optional header }
 ImageSize := PEOptHeader.SizeOfImage;
 If (ImageSize <= 0) Or (ImageSize > MAX_IMAGE_SIZE) Then Begin
  WriteLn('Erreur : taille image PE invalide ($', HexDWord(ImageSize), ').');
  Exit;
 End;
 { Allouer le tampon et initialiser a zero }
 GetMem(ImageBuffer, ImageSize);
 If ImageBuffer = Nil Then Begin
  WriteLn('Erreur : memoire insuffisante pour ', ImageSize, ' octets.');
  Exit;
 End;
 FillChar(ImageBuffer^, ImageSize, 0);
 { Charger les entetes PE (SizeOfHeaders octets) au debut du tampon }
 LoadSize := PEOptHeader.SizeOfHeaders;
 If LoadSize > ImageSize Then LoadSize := ImageSize;
 {$IFDEF OS2PC}
 { Programme compresse (OS2Z) : les en-tetes d'origine (la zone 1Ch-3Bh
   du fichier porte le descripteur OS2Z) }
 If ZComp Then Begin
  ZBlk[0] := 0; ZBlk[1] := LongInt(@ImageBuffer^[0]); ZBlk[2] := LoadSize;
  If KTaskCtl(130, LongInt(@ZName[0]), LongInt(@ZBlk[0]), 0) <> LoadSize Then Begin
   WriteLn('Erreur : lecture des entetes PE echouee (programme compresse).');
   FreeMem(ImageBuffer, ImageSize);
   ImageBuffer := Nil;
   Exit;
  End;
  LoadSize := 0;
 End;
 {$ENDIF}
 Seek(InFile, 0);
 If IOResult <> 0 Then Begin
  FreeMem(ImageBuffer, ImageSize);
  ImageBuffer := Nil;
  Exit;
 End;
 Remaining := LoadSize;
 BufOfs := 0;
 While Remaining > 0 Do Begin
  If Remaining > 32768 Then
   ChunkSize := 32768
  Else
   ChunkSize := Word(Remaining);
  BlockRead(InFile, ImageBuffer^[BufOfs], ChunkSize, BytesRead);
  If (IOResult <> 0) Or (BytesRead = 0) Then Begin
   WriteLn('Erreur : lecture des entetes PE echouee.');
   FreeMem(ImageBuffer, ImageSize);
   ImageBuffer := Nil;
   Exit;
  End;
  Inc(BufOfs, BytesRead);
  Dec(Remaining, BytesRead);
 End;
 { Charger chaque section dans le tampon a son VirtualAddress }
 For I := 0 To SectionCount - 1 Do Begin
  If (Sections[I].SizeOfRawData > 0) And (Sections[I].PointerToRawData > 0) Then Begin
   { Verifier que la section tient dans le tampon }
   LoadSize := Sections[I].SizeOfRawData;
   If Sections[I].VirtualAddress + LoadSize > ImageSize Then
    LoadSize := ImageSize - Sections[I].VirtualAddress;
   If LoadSize <= 0 Then Continue;
   { Positionner dans le fichier }
   FileOfs := Sections[I].PointerToRawData;
   {$IFDEF OS2PC}
   { Programme compresse (OS2Z) : seuls les en-tetes sont en clair, la
     section est lue dans le programme d'origine par le noyau }
   If ZComp Then Begin
    ZBlk[0] := FileOfs; ZBlk[1] := LongInt(@ImageBuffer^[Sections[I].VirtualAddress]); ZBlk[2] := LoadSize;
    If KTaskCtl(130, LongInt(@ZName[0]), LongInt(@ZBlk[0]), 0) <> LoadSize Then Begin
     WriteLn('Erreur : lecture section ', GetSectionName(Sections[I]), ' incomplete (programme compresse).');
     FreeMem(ImageBuffer, ImageSize);
     ImageBuffer := Nil;
     Exit;
    End;
    Continue;
   End;
   {$ENDIF}
   Seek(InFile, FileOfs);
   If IOResult <> 0 Then Begin
    WriteLn('Erreur : positionnement section ', GetSectionName(Sections[I]), ' echoue.');
    FreeMem(ImageBuffer, ImageSize);
    ImageBuffer := Nil;
    Exit;
   End;
   { Lire les donnees de la section }
   BufOfs := Sections[I].VirtualAddress;
   Remaining := LoadSize;
   While Remaining > 0 Do Begin
    If Remaining > 32768 Then
     ChunkSize := 32768
    Else
     ChunkSize := Word(Remaining);
    BlockRead(InFile, ImageBuffer^[BufOfs], ChunkSize, BytesRead);
    If (IOResult <> 0) Or (BytesRead = 0) Then Begin
     WriteLn('Erreur : lecture section ', GetSectionName(Sections[I]), ' incomplete.');
     FreeMem(ImageBuffer, ImageSize);
     ImageBuffer := Nil;
     Exit;
    End;
    Inc(BufOfs, BytesRead);
    Dec(Remaining, BytesRead);
   End;
  End;
 End;
 { Stocker le point d'entree PE }
 PEEntryPointRVA := PEOptHeader.AddressOfEntryPoint;
 LoadPE32Image := True;
End;

{ ============================================================
  LECTURE DE LA TABLE D'IMPORTATION PE
  ============================================================ }

Function ReadPEImports : Boolean;
Var
 ImportDirRVA : LongInt;
 ImportDirSize: LongInt;
 DescOfs      : LongInt;
 OrigThunk    : LongInt;
 FirstThunk   : LongInt;
 NameRVA      : LongInt;
 ThunkRVA     : LongInt;
 ThunkData    : LongInt;
 HintRVA      : LongInt;
 DLLName      : TString;
 ThunkIdx     : LongInt;
Begin
 ReadPEImports := False;
 ImportCount := 0;
 { Verifier que DataDirectory[1] (Import) est present }
 ImportDirRVA := DataDirs[1].VirtualAddress;
 ImportDirSize := DataDirs[1].Size;
 If (ImportDirRVA = 0) Or (ImportDirSize = 0) Then Begin
  { Pas de table d'importation - c'est valide }
  ReadPEImports := True;
  Exit;
 End;
 { Parcourir les IMAGE_IMPORT_DESCRIPTORs (20 octets chacun) }
 DescOfs := ImportDirRVA;
 While True Do Begin
  { Verifier les limites }
  If DescOfs + 19 >= ImageSize Then Break;
  { Lire les champs du descripteur }
  OrigThunk  := ReadImageDWord(DescOfs);       { OriginalFirstThunk }
  { DescOfs+4 = TimeDateStamp, DescOfs+8 = ForwarderChain }
  NameRVA    := ReadImageDWord(DescOfs + 12);   { Name (RVA) }
  FirstThunk := ReadImageDWord(DescOfs + 16);   { FirstThunk (IAT) }
  { Fin de la liste : tous les champs a zero }
  If (OrigThunk = 0) And (NameRVA = 0) And (FirstThunk = 0) Then Break;
  { Lire le nom de la DLL }
  If (NameRVA > 0) And (NameRVA < ImageSize) Then
   DLLName := ReadImageString(NameRVA)
  Else
   DLLName := '???';
  { Utiliser OriginalFirstThunk si disponible, sinon FirstThunk }
  If OrigThunk <> 0 Then
   ThunkRVA := OrigThunk
  Else
   ThunkRVA := FirstThunk;
  { Parcourir les IMAGE_THUNK_DATA (4 octets chacun) }
  ThunkIdx := 0;
  While (ThunkRVA + ThunkIdx * 4 + 3 < ImageSize) Do Begin
   ThunkData := ReadImageDWord(ThunkRVA + ThunkIdx * 4);
   If ThunkData = 0 Then Break;  { Fin de la liste }
   If ImportCount >= MAX_IMPORTS Then Break;
   Imports[ImportCount].DLLName := DLLName;
   Imports[ImportCount].IATAddr := FirstThunk + ThunkIdx * 4;
   { Tester si importation par ordinal (bit 31 a 1) }
   If (ThunkData And LongInt($80000000)) <> 0 Then Begin
    Imports[ImportCount].ByOrdinal := True;
    Imports[ImportCount].Ordinal := Word(ThunkData And $FFFF);
    Imports[ImportCount].FuncName := '';
    Imports[ImportCount].Hint := 0;
   End Else Begin
    Imports[ImportCount].ByOrdinal := False;
    HintRVA := ThunkData;
    If (HintRVA >= 0) And (HintRVA + 2 < ImageSize) Then Begin
     Imports[ImportCount].Hint := ReadImageWord(HintRVA);
     Imports[ImportCount].FuncName := ReadImageString(HintRVA + 2);
    End Else Begin
     Imports[ImportCount].Hint := 0;
     Imports[ImportCount].FuncName := '???';
    End;
    Imports[ImportCount].Ordinal := 0;
   End;
   Inc(ImportCount);
   Inc(ThunkIdx);
  End;
  { Descripteur suivant (20 octets) }
  Inc(DescOfs, 20);
 End;
 ReadPEImports := True;
End;

{ ============================================================
  LECTURE DE LA TABLE D'EXPORTATION PE
  ============================================================ }

Function ReadPEExports : Boolean;
Var
 ExportDirRVA  : LongInt;
 ExportDirSize : LongInt;
 ExportNameRVA : LongInt;
 NumFunctions  : LongInt;
 NumNames      : LongInt;
 AddrFuncsRVA  : LongInt;
 AddrNamesRVA  : LongInt;
 AddrOrdsRVA   : LongInt;
 OrdinalBase   : LongInt;
 FuncRVA       : LongInt;
 NameRVA       : LongInt;
 NameOrd       : Word;
 I, J          : LongInt;
Begin
 ReadPEExports := False;
 ExportCount := 0;
 ExportDLLName := '';
 { Verifier que DataDirectory[0] (Export) est present }
 ExportDirRVA := DataDirs[0].VirtualAddress;
 ExportDirSize := DataDirs[0].Size;
 If (ExportDirRVA = 0) Or (ExportDirSize = 0) Then Begin
  { Pas de table d'exportation - c'est valide }
  ReadPEExports := True;
  Exit;
 End;
 { Verifier les limites }
 If ExportDirRVA + 39 >= ImageSize Then Begin
  WriteLn('Erreur : Export Directory hors limites.');
  Exit;
 End;
 { Lire les champs de IMAGE_EXPORT_DIRECTORY (40 octets) }
 { Offset 0 : Characteristics (4) }
 { Offset 4 : TimeDateStamp (4) }
 { Offset 8 : MajorVersion (2), MinorVersion (2) }
 ExportNameRVA := ReadImageDWord(ExportDirRVA + 12);  { Name (RVA) }
 OrdinalBase   := ReadImageDWord(ExportDirRVA + 16);  { Base }
 NumFunctions  := ReadImageDWord(ExportDirRVA + 20);  { NumberOfFunctions }
 NumNames      := ReadImageDWord(ExportDirRVA + 24);  { NumberOfNames }
 AddrFuncsRVA  := ReadImageDWord(ExportDirRVA + 28);  { AddressOfFunctions }
 AddrNamesRVA  := ReadImageDWord(ExportDirRVA + 32);  { AddressOfNames }
 AddrOrdsRVA   := ReadImageDWord(ExportDirRVA + 36);  { AddressOfNameOrdinals }
 { Lire le nom de la DLL }
 If (ExportNameRVA > 0) And (ExportNameRVA < ImageSize) Then
  ExportDLLName := ReadImageString(ExportNameRVA)
 Else
  ExportDLLName := '';
 { Limiter le nombre de fonctions }
 If NumFunctions > MAX_EXPORTS Then NumFunctions := MAX_EXPORTS;
 { D'abord, enregistrer toutes les fonctions par ordinal }
 For I := 0 To NumFunctions - 1 Do Begin
  If ExportCount >= MAX_EXPORTS Then Break;
  FuncRVA := ReadImageDWord(AddrFuncsRVA + I * 4);
  If FuncRVA = 0 Then Continue;  { Entree vide }
  ExportList[ExportCount].FuncRVA := FuncRVA;
  ExportList[ExportCount].Ordinal := Word(OrdinalBase + I);
  ExportList[ExportCount].FuncName := '';
  ExportList[ExportCount].HasName := False;
  Inc(ExportCount);
 End;
 { Ensuite, associer les noms aux fonctions via la table des ordinals }
 If (NumNames > 0) And (AddrNamesRVA > 0) And (AddrOrdsRVA > 0) Then Begin
  For I := 0 To NumNames - 1 Do Begin
   NameRVA := ReadImageDWord(AddrNamesRVA + I * 4);
   NameOrd := ReadImageWord(AddrOrdsRVA + I * 2);
   { Chercher l'entree correspondante par ordinal }
   For J := 0 To ExportCount - 1 Do Begin
    If ExportList[J].Ordinal = Word(OrdinalBase + LongInt(NameOrd)) Then Begin
     If (NameRVA > 0) And (NameRVA < ImageSize) Then
      ExportList[J].FuncName := ReadImageString(NameRVA)
     Else
      ExportList[J].FuncName := '???';
     ExportList[J].HasName := True;
     Break;
    End;
   End;
  End;
 End;
 ReadPEExports := True;
End;

{ ============================================================
  LECTURE DE LA TABLE DE RELOGEMENT PE (BASE RELOCATION)
  ============================================================ }

Function ReadPERelocs : Boolean;
Var
 RelocRVA    : LongInt;
 RelocSize   : LongInt;
 BlockPos    : LongInt;
 BlockVA     : LongInt;
 BlockSize   : LongInt;
 EntryCount  : LongInt;
 I           : LongInt;
 Entry       : Word;
 RelocType   : Byte;
 RelocOffset : Word;
 TargetRVA   : LongInt;
 FlagSize    : LongInt;
Begin
 ReadPERelocs := False;
 PERelocCount := 0;
 { Verifier la presence de la Base Relocation Table (DataDirectory[5]) }
 RelocRVA := DataDirs[5].VirtualAddress;
 RelocSize := DataDirs[5].Size;
 If (RelocRVA = 0) Or (RelocSize = 0) Then Begin
  ReadPERelocs := True;  { pas de relogements, ce n'est pas une erreur }
  Exit;
 End;
 { Allouer le tableau de flags (meme taille que l'image, 1 = position relogee) }
 FlagSize := ImageSize;
 If FlagSize > 0 Then Begin
  GetMem(RelocFlags, FlagSize);
  If RelocFlags = Nil Then Begin
   WriteLn('Erreur : memoire insuffisante pour les flags de relogement PE.');
   Exit;
  End;
  FillChar(RelocFlags^, FlagSize, 0);
 End;
 { Parcourir les blocs de relogement }
 BlockPos := RelocRVA;
 While BlockPos < RelocRVA + RelocSize Do Begin
  { Lire l'entete du bloc : VirtualAddress (4) + SizeOfBlock (4) }
  BlockVA := ReadImageDWord(BlockPos);
  BlockSize := ReadImageDWord(BlockPos + 4);
  { Verifier la validite du bloc }
  If (BlockSize < 8) Or (BlockSize > RelocSize) Then Break;
  { Nombre d'entrees de 16 bits dans ce bloc }
  EntryCount := (BlockSize - 8) Div 2;
  { Traiter chaque entree }
  For I := 0 To EntryCount - 1 Do Begin
   Entry := ReadImageWord(BlockPos + 8 + I * 2);
   RelocType := Byte(Entry Shr 12);
   RelocOffset := Entry And $0FFF;
   Case RelocType Of
    IMAGE_REL_BASED_ABSOLUTE: ; { padding, ignorer }
    IMAGE_REL_BASED_HIGHLOW: Begin
     { Calculer la RVA cible }
     TargetRVA := BlockVA + LongInt(RelocOffset);
     { Enregistrer dans la liste }
     If PERelocCount < MAX_RELOCS Then Begin
      PERelocs[PERelocCount].Address := TargetRVA;
      PERelocs[PERelocCount].RelocType := RelocType;
      Inc(PERelocCount);
     End;
     { Marquer les 4 octets comme reloges }
     If (TargetRVA >= 0) And (TargetRVA + 3 < ImageSize) And
        (RelocFlags <> Nil) Then Begin
      RelocFlags^[TargetRVA] := 1;
      RelocFlags^[TargetRVA + 1] := 1;
      RelocFlags^[TargetRVA + 2] := 1;
      RelocFlags^[TargetRVA + 3] := 1;
     End;
    End;
   End; { case }
  End;
  { Passer au bloc suivant }
  Inc(BlockPos, BlockSize);
 End;
 ReadPERelocs := True;
End;

{ ============================================================
  LECTURE DE LA TABLE DE RELOGEMENT MZ (DOS)
  ============================================================ }

Function ReadMZRelocs : Boolean;
Var
 I         : LongInt;
 BytesRead : Word;
Begin
 ReadMZRelocs := False;
 MZRelocCount := 0;
 { Verifier qu'il y a des relogements }
 If MZHeader.RelocCount = 0 Then Begin
  ReadMZRelocs := True;
  Exit;
 End;
 { Limiter au maximum }
 If LongInt(MZHeader.RelocCount) > MAX_RELOCS Then Begin
  WriteLn('Erreur : trop de relogements MZ (', MZHeader.RelocCount, ', max=', MAX_RELOCS, ').');
  Exit;
 End;
 { Positionner a l'offset de la table de relogement }
 Seek(InFile, MZHeader.RelocOfs);
 If IOResult <> 0 Then Begin
  WriteLn('Erreur : impossible de positionner a la table de relogement ($', HexWord(MZHeader.RelocOfs), ').');
  Exit;
 End;
 { Lire les entrees de relogement (4 octets chacune : offset + segment) }
 For I := 0 To MZHeader.RelocCount - 1 Do Begin
  BlockRead(InFile, MZRelocs[I], SizeOf(TMZReloc), BytesRead);
  If (IOResult <> 0) Or (BytesRead <> SizeOf(TMZReloc)) Then Begin
   WriteLn('Erreur : lecture relogement MZ #', I, ' echouee.');
   Exit;
  End;
 End;
 MZRelocCount := MZHeader.RelocCount;
 ReadMZRelocs := True;
End;

{ ============================================================
  APPLICATION DES RELOGEMENTS MZ (DOS)
  ============================================================ }

Function ApplyMZRelocs : Boolean;
Var
 I        : LongInt;
 Addr     : LongInt;
 OldWord  : Word;
 NewWord  : Word;
 FlagSize : LongInt;
Begin
 ApplyMZRelocs := False;
 { Calculer la taille du tableau de flags (1 octet par position de mot possible) }
 FlagSize := ImageSize;
 GetMem(RelocFlags, FlagSize);
 If RelocFlags = Nil Then Begin
  WriteLn('Erreur : memoire insuffisante pour les flags de relogement.');
  Exit;
 End;
 FillChar(RelocFlags^, FlagSize, 0);
 { Appliquer chaque relogement }
 For I := 0 To MZRelocCount - 1 Do Begin
  { Calculer l'adresse lineaire dans l'image }
  Addr := LongInt(MZRelocs[I].Segment) * 16 + LongInt(MZRelocs[I].Offset);
  { Verifier les limites (il faut 2 octets pour un mot) }
  If (Addr < 0) Or (Addr + 1 >= ImageSize) Then Begin
   If OptVerbose Then
    WriteLn('  Avertissement : relogement #', I, ' hors limites ($', HexDWord(Addr), ').');
   Continue;
  End;
  { Lire le mot a l'adresse indiquee }
  OldWord := ImageBuffer^[Addr] Or (Word(ImageBuffer^[Addr + 1]) Shl 8);
  { Ajouter le segment de base }
  NewWord := OldWord + BaseSegment;
  { Ecrire le mot modifie }
  ImageBuffer^[Addr] := Byte(NewWord And $FF);
  ImageBuffer^[Addr + 1] := Byte((NewWord Shr 8) And $FF);
  { Marquer l'adresse comme relogee }
  RelocFlags^[Addr] := 1;
 End;
 ApplyMZRelocs := True;
End;

{ ============================================================
  CHARGEMENT DU PROGRAMME DOS 16 BITS
  ============================================================ }

Function LoadDOS16Image : Boolean;
Var
 HeaderBytes : LongInt;
 FileBytes   : LongInt;
 BytesRead   : Word;
 Remaining   : LongInt;
 Offset      : LongInt;
 ChunkSize   : Word;
Begin
 LoadDOS16Image := False;
 { Calculer la taille de l'entete en octets }
 HeaderBytes := LongInt(MZHeader.HeaderSize) * 16;
 { Calculer la taille totale du fichier a partir des champs MZ }
 If MZHeader.LastPageSize = 0 Then
  FileBytes := LongInt(MZHeader.PageCount) * 512
 Else
  FileBytes := (LongInt(MZHeader.PageCount) - 1) * 512 + MZHeader.LastPageSize;
 { Calculer la taille de l'image executable }
 ImageSize := FileBytes - HeaderBytes;
 If (ImageSize <= 0) Or (ImageSize > MAX_IMAGE_SIZE) Then Begin
  WriteLn('Erreur : taille image invalide (', ImageSize, ' octets).');
  Exit;
 End;
 { Allouer le tampon dynamique pour l'image }
 GetMem(ImageBuffer, ImageSize);
 If ImageBuffer = Nil Then Begin
  WriteLn('Erreur : memoire insuffisante pour ', ImageSize, ' octets.');
  Exit;
 End;
 { Positionner a la fin de l'entete MZ }
 Seek(InFile, HeaderBytes);
 If IOResult <> 0 Then Begin
  WriteLn('Erreur : impossible de positionner dans le fichier.');
  FreeMem(ImageBuffer, ImageSize);
  ImageBuffer := Nil;
  Exit;
 End;
 { Lire l'image en blocs de BUFFER_SIZE }
 Offset := 0;
 Remaining := ImageSize;
 While Remaining > 0 Do Begin
  If Remaining > 32768 Then
   ChunkSize := 32768
  Else
   ChunkSize := Word(Remaining);
  BlockRead(InFile, ImageBuffer^[Offset], ChunkSize, BytesRead);
  If (IOResult <> 0) Or (BytesRead = 0) Then Begin
   WriteLn('Erreur : lecture incomplete de l''image.');
   FreeMem(ImageBuffer, ImageSize);
   ImageBuffer := Nil;
   Exit;
  End;
  Inc(Offset, BytesRead);
  Dec(Remaining, BytesRead);
 End;
 { Initialiser le point d'entree CS:IP }
 EntryCS := MZHeader.InitCS;
 EntryIP := MZHeader.InitIP;
 { Initialiser la pile SS:SP }
 EntrySS := MZHeader.InitSS;
 EntrySP := MZHeader.InitSP;
 { Segment de base pour le relogement (0 par defaut, sera ajuste au relogement) }
 BaseSegment := 0;
 LoadDOS16Image := True;
End;

{ ============================================================
  PROGRAMME PRINCIPAL
  ============================================================ }

{ CodeRangePE - Bornes de la section de code qui contient le point
  d'entree (a defaut, la premiere section executable). }
Procedure CodeRangePE(Var S, E : LongInt);
Var
  I     : Integer;
  Found : Boolean;
Begin
  S := PEEntryPointRVA;
  E := ImageSize;
  Found := False;
  For I := 0 To SectionCount - 1 Do
    If Not Found And (PEEntryPointRVA >= Sections[I].VirtualAddress) And
       (PEEntryPointRVA < Sections[I].VirtualAddress + Sections[I].VirtualSize) Then Begin
      S := Sections[I].VirtualAddress;
      E := S + Sections[I].VirtualSize;
      Found := True;
    End;
  For I := 0 To SectionCount - 1 Do
    If Not Found And ((Sections[I].Characteristics And
       (IMAGE_SCN_MEM_EXECUTE Or IMAGE_SCN_CNT_CODE)) <> 0) Then Begin
      S := Sections[I].VirtualAddress;
      E := S + Sections[I].VirtualSize;
      Found := True;
    End;
  If E > ImageSize Then E := ImageSize;
End;

BEGIN
 { BOGUE REEL (2026-08-18) : FileMode par defaut demande un acces en
   ECRITURE meme pour Reset() en lecture seule - echoue silencieusement
   ("impossible d'ouvrir") sur tout fichier .EXE en lecture seule (cas
   tres courant pour un vieux binaire DOS historique recupere d'un CD-
   ROM/d'une archive, ex. C:\SYMANTEC\NC3\NC.EXE). DISEXE ne fait jamais
   qu ANALYSER le fichier source (jamais y ecrire), donc forcer l acces
   en lecture seule ici est strictement correct et leve la limitation. }
 FileMode := 0;
 {$IFNDEF OS2PC}{$IFDEF FPC}
 DefaultTextLineBreakStyle := tlbsCRLF; { fichiers texte en CR LF, comme sous OS/2 }
 {$ENDIF}{$ENDIF}
 If(ParamCount=0)or(ParamStr(1)='/?')or(ParamStr(1)='--help')or(ParamStr(1)='-h')or
   (ParamStr(1)='/h')or(ParamStr(1)='/H')Then Begin
  ShowHelp;
  Halt;
 End;
 WriteLn('DISEXE v', DISEXE_VERSION, ' (', DISEXE_DATE, ')');
 WriteLn('Desassembleur de fichiers EXE (MZ DOS 16 bits / PE Windows 32 bits)');
 WriteLn;
 ParseArgs;
 ImageBuffer := Nil;
 RelocFlags := Nil;
 MZRelocCount := 0;
 PERelocCount := 0;
 If OptVerbose Then Begin
  WriteLn('Fichier d''entree  : ', InputFileName);
  WriteLn('Fichier de sortie : ', OutputFileName);
  If OptUseMap Then
   WriteLn('Fichier MAP       : ', MapFileName);
 End;
 { Lecture de l'entete MZ }
 If Not ReadMZHeader Then Halt(1);
 If OptVerbose Then Begin
  WriteLn('Entete MZ valide.');
  WriteLn('  Signature     : $', HexWord(MZHeader.Signature));
  WriteLn('  Derniere page : ', MZHeader.LastPageSize, ' octets');
  WriteLn('  Pages         : ', MZHeader.PageCount);
  WriteLn('  Relogements   : ', MZHeader.RelocCount);
  WriteLn('  Taille entete : ', MZHeader.HeaderSize, ' paragraphes (', MZHeader.HeaderSize * 16, ' octets)');
  WriteLn('  MINALLOC      : ', MZHeader.MinAlloc, ' paragraphes');
  WriteLn('  MAXALLOC      : ', MZHeader.MaxAlloc, ' paragraphes');
  WriteLn('  SS:SP initial : ', HexWord(MZHeader.InitSS), ':', HexWord(MZHeader.InitSP));
  WriteLn('  Checksum      : $', HexWord(MZHeader.Checksum));
  WriteLn('  CS:IP initial : ', HexWord(MZHeader.InitCS), ':', HexWord(MZHeader.InitIP));
  WriteLn('  Offset reloc  : $', HexWord(MZHeader.RelocOfs));
  WriteLn('  Overlay       : ', MZHeader.OverlayNum);
  If MZHeader.PageCount > 0 Then Begin
   If MZHeader.LastPageSize = 0 Then
    WriteLn('  Taille image  : ', LongInt(MZHeader.PageCount) * 512 - LongInt(MZHeader.HeaderSize) * 16, ' octets')
   Else
    WriteLn('  Taille image  : ', (LongInt(MZHeader.PageCount) - 1) * 512 + MZHeader.LastPageSize - LongInt(MZHeader.HeaderSize) * 16, ' octets');
  End;
 End;
 { Detection PE }
 If DetectPE Then Begin
  WriteLn('Format PE (Windows 32 bits) detecte a l''offset $', HexDWord(PEOffset), '.');
  { Lecture des entetes PE }
  If Not ReadPEHeaders Then Begin
   Close(InFile);
   Halt(1);
  End;
  If OptVerbose Then Begin
   WriteLn('IMAGE_FILE_HEADER :');
   WriteLn('  Machine            : $', HexWord(PEFileHeader.Machine));
   WriteLn('  NumberOfSections   : ', PEFileHeader.NumberOfSections);
   WriteLn('  TimeDateStamp      : $', HexDWord(PEFileHeader.TimeDateStamp));
   WriteLn('  SizeOfOptionalHeader : ', PEFileHeader.SizeOfOptionalHeader);
   WriteLn('  Characteristics    : $', HexWord(PEFileHeader.Characteristics));
   WriteLn('IMAGE_OPTIONAL_HEADER32 :');
   WriteLn('  Magic              : $', HexWord(PEOptHeader.Magic));
   WriteLn('  LinkerVersion      : ', PEOptHeader.MajorLinkerVersion, '.', PEOptHeader.MinorLinkerVersion);
   WriteLn('  SizeOfCode         : $', HexDWord(PEOptHeader.SizeOfCode));
   WriteLn('  AddressOfEntryPoint: $', HexDWord(PEOptHeader.AddressOfEntryPoint));
   WriteLn('  BaseOfCode         : $', HexDWord(PEOptHeader.BaseOfCode));
   WriteLn('  BaseOfData         : $', HexDWord(PEOptHeader.BaseOfData));
   WriteLn('  ImageBase          : $', HexDWord(PEOptHeader.ImageBase));
   WriteLn('  SectionAlignment   : $', HexDWord(PEOptHeader.SectionAlignment));
   WriteLn('  FileAlignment      : $', HexDWord(PEOptHeader.FileAlignment));
   WriteLn('  SizeOfImage        : $', HexDWord(PEOptHeader.SizeOfImage));
   WriteLn('  SizeOfHeaders      : $', HexDWord(PEOptHeader.SizeOfHeaders));
   WriteLn('  CheckSum           : $', HexDWord(PEOptHeader.CheckSum));
   WriteLn('  Subsystem          : ', PEOptHeader.Subsystem);
   WriteLn('  NumberOfRvaAndSizes: ', PEOptHeader.NumberOfRvaAndSizes);
   WriteLn('  Sections           : ', SectionCount);
  End;
  { Lecture des sections PE }
  If Not ReadPESections Then Begin
   Close(InFile);
   Halt(1);
  End;
  If OptVerbose Then Begin
   WriteLn('Sections PE :');
   For IterI := 0 To SectionCount - 1 Do Begin
    WriteLn('  [', IterI, '] ', GetSectionName(Sections[IterI]),
            '  VA=$', HexDWord(Sections[IterI].VirtualAddress),
            '  VSize=$', HexDWord(Sections[IterI].VirtualSize),
            '  RawSize=$', HexDWord(Sections[IterI].SizeOfRawData),
            '  RawPtr=$', HexDWord(Sections[IterI].PointerToRawData));
    WriteLn('         Flags=$', HexDWord(Sections[IterI].Characteristics),
            ' [', SectionFlagsStr(Sections[IterI].Characteristics), ']');
   End;
  End;
  { Chargement de l'image PE en memoire }
  If Not LoadPE32Image Then Begin
   Close(InFile);
   Halt(1);
  End;
  If OptVerbose Then Begin
   WriteLn('Image PE chargee : ', ImageSize, ' octets.');
   WriteLn('  ImageBase        : $', HexDWord(PEOptHeader.ImageBase));
   WriteLn('  Point d''entree   : RVA $', HexDWord(PEEntryPointRVA));
  End;
  { Lecture de la table d'importation PE }
  If Not ReadPEImports Then Begin
   Close(InFile);
   Halt(1);
  End;
  If OptVerbose Then Begin
   WriteLn('Imports PE : ', ImportCount, ' fonctions importees.');
   For IterI := 0 To ImportCount - 1 Do Begin
    If Imports[IterI].ByOrdinal Then
     WriteLn('  ', Imports[IterI].DLLName, ' ! ordinal #', Imports[IterI].Ordinal,
             '  IAT=$', HexDWord(Imports[IterI].IATAddr))
    Else
     WriteLn('  ', Imports[IterI].DLLName, ' ! ', Imports[IterI].FuncName,
             '  (hint=', Imports[IterI].Hint, ')',
             '  IAT=$', HexDWord(Imports[IterI].IATAddr));
   End;
  End;
  { Lecture de la table d'exportation PE }
  If Not ReadPEExports Then Begin
   Close(InFile);
   Halt(1);
  End;
  If OptVerbose Then Begin
   If ExportCount > 0 Then Begin
    WriteLn('Exports PE : ', ExportCount, ' fonctions exportees.');
    If ExportDLLName <> '' Then
     WriteLn('  DLL : ', ExportDLLName);
    For IterI := 0 To ExportCount - 1 Do Begin
     If ExportList[IterI].HasName Then
      WriteLn('  [', ExportList[IterI].Ordinal, '] ', ExportList[IterI].FuncName,
              '  RVA=$', HexDWord(ExportList[IterI].FuncRVA))
     Else
      WriteLn('  [', ExportList[IterI].Ordinal, '] (ordinal seul)',
              '  RVA=$', HexDWord(ExportList[IterI].FuncRVA));
    End;
   End Else
    WriteLn('Exports PE : aucune exportation.');
  End;
   { Lecture de la table de relogement PE (Base Relocation) }
   If Not ReadPERelocs Then Begin
    Close(InFile);
    Halt(1);
   End;
   If OptVerbose Then Begin
    WriteLn('Relogements PE : ', PERelocCount, ' entrees HIGHLOW.');
    If PERelocCount > 0 Then Begin
     For IterI := 0 To PERelocCount - 1 Do Begin
      WriteLn('  [', IterI, '] RVA=$', HexDWord(PERelocs[IterI].Address),
              '  type=', PERelocs[IterI].RelocType);
     End;
    End;
   End;
 End Else Begin
  WriteLn('Format DOS MZ (16 bits) detecte.');
  { Lecture de la table de relogement MZ }
  If Not ReadMZRelocs Then Begin
   Close(InFile);
   Halt(1);
  End;
  { Chargement de l'image DOS en memoire }
  If Not LoadDOS16Image Then Begin
   Close(InFile);
   Halt(1);
  End;
  If OptVerbose Then Begin
   WriteLn('Image DOS chargee : ', ImageSize, ' octets.');
   WriteLn('  Point d''entree  : ', HexWord(EntryCS), ':', HexWord(EntryIP));
   WriteLn('  Pile initiale   : ', HexWord(EntrySS), ':', HexWord(EntrySP));
   WriteLn('  Segment de base : ', HexWord(BaseSegment));
  End;
  { Application des relogements MZ }
  If MZRelocCount > 0 Then Begin
   If Not ApplyMZRelocs Then Begin
    WriteLn('Erreur : application des relogements MZ echouee.');
    Close(InFile);
    Halt(1);
   End;
  End;
  If OptVerbose Then Begin
   WriteLn('Relogements MZ : ', MZRelocCount, ' entrees.');
   If MZRelocCount > 0 Then Begin
    For IterI := 0 To MZRelocCount - 1 Do Begin
     WriteLn('  [', IterI, '] ', HexWord(MZRelocs[IterI].Segment), ':',
             HexWord(MZRelocs[IterI].Offset),
             '  -> offset $', HexDWord(LongInt(MZRelocs[IterI].Segment) * 16 +
                                       LongInt(MZRelocs[IterI].Offset)));
    End;
   End;
  End;
 End;
 Close(InFile);
 { Initialiser les compteurs }
 LabelCount := 0;
 XRefCount := 0;
 InstrCount := 0;
 ProcCount := 0;
 DataBytes := 0;
 ByteFlags := Nil;
 WriteLn;
 WriteLn('Analyse du flux de controle...');
 { Determiner le mode 32 bits et la zone de code }
 If IsPEFile Then Begin
  { PE 32 bits : toute la section de code du point d'entree (les
    procedures qui le precedent ont aussi leurs etiquettes de saut) }
  CodeRangePE(CodeStart, CodeEnd);
  AddLabel(PEEntryPointRVA, GenerateLabelName(PEEntryPointRVA, True, True),
           True, False, False);
  AnalyzeControlFlow(CodeStart, CodeEnd, True);
 End Else Begin
  { DOS 16 bits : tout le module charge, point d'entree CS:IP compris }
  CodeStart := LongInt(EntryCS) * 16 + LongInt(EntryIP);
  AddLabel(CodeStart, GenerateLabelName(CodeStart, True, False),
           True, False, False);
  AnalyzeControlFlow(0, ImageSize, False);
 End;
 If OptVerbose Then Begin
  WriteLn('Analyse du flux de controle terminee :');
  WriteLn('  Instructions analysees  : ', InstrCount);
  WriteLn('  Sous-programmes trouves : ', ProcCount);
  WriteLn('  Labels generes          : ', LabelCount);
  WriteLn('  References croisees     : ', XRefCount);
 End;
 { Detection des procedures, fonctions et points d'entree }
 WriteLn('Detection des procedures...');
 If IsPEFile Then Begin
  DetectProcedures(PEEntryPointRVA, ImageSize, True);
 End Else Begin
  DetectProcedures(LongInt(EntryCS) * 16 + LongInt(EntryIP), ImageSize, False);
 End;
 If OptVerbose Then Begin
  If LabelCount > 0 Then Begin
   WriteLn('Labels (apres detection des procedures) :');
   For IterI := 0 To LabelCount - 1 Do Begin
    Write('  ', Labels[IterI].Name, ' @ $');
    If IsPEFile Then
     Write(HexDWord(Labels[IterI].Address))
    Else
     Write(HexWord(Word(Labels[IterI].Address)));
    If Labels[IterI].IsProc Then Write(' [PROC]');
    If Labels[IterI].IsImport Then Write(' [IMPORT]');
    If Labels[IterI].IsExport Then Write(' [EXPORT]');
    WriteLn;
   End;
  End;
  If XRefCount > 0 Then Begin
   WriteLn('References croisees (', XRefCount, ') :');
   For IterI := 0 To XRefCount - 1 Do Begin
    Write('  $');
    If IsPEFile Then
     Write(HexDWord(XRefs[IterI].FromAddr), ' -> $', HexDWord(XRefs[IterI].ToAddr))
    Else
     Write(HexWord(Word(XRefs[IterI].FromAddr)), ' -> $', HexWord(Word(XRefs[IterI].ToAddr)));
    If XRefs[IterI].IsCall Then Write(' [CALL]') Else Write(' [JMP]');
    WriteLn;
   End;
  End;
 End;
 { Discrimination code/donnees }
 If IsPEFile Then Begin
  DiscriminateCodeData(PEEntryPointRVA, ImageSize, True);
 End Else Begin
  DiscriminateCodeData(LongInt(EntryCS) * 16 + LongInt(EntryIP), ImageSize, False);
 End;
 If OptVerbose And IsPEFile Then Begin
  WriteLn('Repartition par section :');
  For IterI := 0 To SectionCount - 1 Do Begin
   WriteLn('  ', GetSectionName(Sections[IterI]), ' : ',
           SectionFlagsStr(Sections[IterI].Characteristics));
  End;
 End;
 { Etiquettes automatiques et table des symboles }
 If IsPEFile Then
  BuildSymbolTable(True)
 Else
  BuildSymbolTable(False);
 { Generation du fichier .ASM : en-tete, directives et segments }
 GenerateASMHeader;
 { Verification finale et rapport }
 VerifyASMCoherence;
 DisplayFinalReport;
 WriteLn('Termine.');
 { Liberation de la memoire }
 If (ByteFlags <> Nil) And (ImageSize > 0) Then
  FreeMem(ByteFlags, ImageSize);
 If (RelocFlags <> Nil) And (ImageSize > 0) Then
  FreeMem(RelocFlags, ImageSize);
 If (ImageBuffer <> Nil) And (ImageSize > 0) Then
  FreeMem(ImageBuffer, ImageSize);
END.

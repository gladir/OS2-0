{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/dev-cools)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2 (-Mtp))
  @description: DISNT - analyseur et desassembleur d'images PE/COFF de
                Windows NT (programmes, DLL, pilotes .SYS, noyau), porte
                de DISNT.PAS du depot DEV-COOLS pour OS2-Zero.
}

{ ================================================================
  DISNT.PAS - Analyseur et desassembleur Windows NT PE/COFF
  ================================================================

  Commande en mode texte (Fenetre OS/2, plein ecran OS/2 ou CMD.EXE),
  venue du depot DEV-COOLS (DISNT.PAS) et portee pour OS2-Zero. Elle
  lit une image PE32 ou PE32+ (programme, DLL, pilote .SYS, noyau
  NTOSKRNL.EXE ; les .EXE et .DLL d'OS2-Zero produits par OS2PC sont
  aussi des PE32) et ecrit un rapport-listing .ASM :

    - en-tetes (machine, ImageBase, point d'entree, sous-systeme) et
      table des sections ;
    - importations (DLL!fonction ou ordinal), exportations, blocs de
      relogement, repertoires des ressources et des exceptions ;
    - chaines ASCII (et UTF-16LE avec /UNICODE) ;
    - desassemblage Intel 32 bits des sections executables : adresse
      virtuelle, octets, instruction ; chaque cible de CALL devient
      sub_xxxxxxxx, chaque cible de saut loc_xxxxxxxx, les fonctions
      exportees et le point d'entree gardent leur nom, et les appels a
      travers l'IAT montrent la fonction importee
      (CALL DWORD PTR [KERNEL32.DLL!ExitProcess]).

  Syntaxe : DISNT [options] fichier.exe|fichier.dll|pilote.sys

  Principales options (liste complete : DISNT /?) :
    /O:fichier      sortie (defaut : nom de l'entree, extension .ASM)
    /LIST:fichier   copie du rapport ; /MAP:fichier carte des symboles
    /IMPORTS /EXPORTS /RELOC /RESOURCES /EXCEPT /STRINGS /UNICODE
    /ENTRY          4096 octets depuis le point d'entree seulement
    /RVA:adr /VA:adr  4096 octets depuis cette adresse ; /BASE:adr
    /XREF           nombre de references devant chaque etiquette
    /DEMANGLE       noms C++ decores (?Nom@Classe@@...) simplifies
    /KERNEL /DRIVER profils ; /SYSCALL /DISPATCH /UNLOAD /IRP annotent
                    les appels systeme et l'objet pilote ; /IO /MM /OB
                    /PS /CM /SE /KE /EX /KD /HAL /WDF filtrent les
                    importations par composant du noyau NT
    /ASM:NASM       tailles a la NASM (dword [x]) au lieu de DWORD PTR
    /Q /V /?        silencieux, detaille, aide

  Adaptations du portage (OS2-Zero) :
    - OS2PC (-COS2) et Free Pascal (-Mtp, essais sous Linux) : la meme
      source ; sous OS2PC aussi les fichiers jusqu'a 64 Mo sont acceptes
      (l'original se limitait a 64 Ko hors Free Pascal) ; sous Free
      Pascal les fichiers texte sont ecrits avec CR LF comme sous OS/2 ;
    - le desassembleur d'origine ne connaissait qu'une vingtaine
      d'opcodes (le reste en DB, operandes memoire en [mem], cibles
      d'appel fausses) : il est remplace par un decodeur complet 80386
      a P6 et x87, verifie instruction par instruction contre objdump,
      avec etiquettes et noms des importations ;
    - le point d'entree est nomme a sa vraie adresse (l'original
      ecrivait EntryPoint au debut de la section) ;
    - les options /XREF, /DEMANGLE, /UNICODE, /SYSCALL, /DISPATCH,
      /UNLOAD, /IRP, /ASM:NASM et les filtres d'importations, annonces
      par l'aide d'origine sans effet, sont realises ;
    - si la sortie ne peut pas etre creee a cote du fichier (CD-ROM),
      elle est ecrite dans le repertoire courant, puis en D:\ ou C:\ ;
    - sans argument, la commande affiche l'aide.

  Code de retour : 0 succes, 1 ligne de commande, 2 fichier illisible
  ou trop grand, 3 pas une image PE, 4 sortie impossible a creer.

  Limites : le code x64 (PE32+), ARM et ARM64 est analyse (en-tetes,
  sections, importations, exportations) mais pas desassemble ; le
  format PDB n'est pas lu ; /DATA, /STRUCT, /WDM et /NATIVE ne font
  que signaler l'option dans le rapport.
  ================================================================ }

Program DISNT;

{$IFDEF FPC}
 {$MODE TP}
 {$H-}
{$ENDIF}
{$A-}{$R-,S-,I-}

{ Grandes images sous Free Pascal et sous OS2PC (OS2-Zero) }
{$IFDEF FPC}{$DEFINE GRAND}{$ENDIF}
{$IFDEF OS2PC}{$DEFINE GRAND}{$ENDIF}

Uses DOS;

{$IFDEF OS2PC}
{ Programmes compresses d'OS2-Zero (format OS2Z de MKZEXE) : le noyau lit
  le programme d'origine (KrnTaskCtl 131 : compresse ? taille d'origine ;
  130 : lire a une position donnee) }
Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
{$ENDIF}

Const
 VERSION='1.0';
 MAX_SECTIONS=96;
 {$IFDEF GRAND}
  MAX_FILE_SIZE=67108864;
 {$ELSE}
  MAX_FILE_SIZE=65520;
 {$ENDIF}
 IMAGE_SCN_MEM_EXECUTE=$20000000;
 IMAGE_SCN_CNT_CODE=$00000020;
 MAX_IMP=4096;      { importations retenues }
 MAX_LBL=16384;     { etiquettes du desassemblage }
 WINDOW_SIZE=4096;  { fenetre de /ENTRY, /RVA et /VA }

Type
 TString=String;
 {$IFDEF GRAND}
  TBytes=Array[0..MAX_FILE_SIZE-1] Of Byte;
 {$ELSE}
  TBytes=Array[0..65519] Of Byte;
 {$ENDIF}
 PBytes=^TBytes;
 TSection=Record
  Name:String[8];
  VSize,RVA,RawSize,RawPtr,Characteristics:LongInt;
 End;

Var
 Data:PBytes;
 DataSize:LongInt;
 InName,OutName,ListName,MapName,PDBName,CPUForce,AsmStyle,NTVersion:TString;
 OutF,ListF,MapF:Text;
 UseList,UseMap:Boolean;
 PEOfs,OptOfs,EntryRVA,ImageBaseLo,ImageBaseHi,SizeOfImage:LongInt;
 Machine,SectionCount,OptSize,OptMagic,Subsystem:Word;
 DirRVA,DirSize:Array[0..15] Of LongInt;
 Sections:Array[0..MAX_SECTIONS-1] Of TSection;
 IsPE64:Boolean;
 OptHdr,OptSections,OptImports,OptExports,OptReloc,OptResources,
 OptExcept,OptStrings,OptData,OptBytes,OptAddr,OptComments,OptXRef,
 OptSymbols,OptDemangle,OptEntry,OptVerbose,OptQuiet:Boolean;
 OptKernel,OptDriver,OptHAL,OptNative,OptSyscall,OptNTAPI,OptStruct,
 OptDriverEntry,OptDispatch,OptUnload,OptIRP,OptIO,OptMM,OptOB,OptPS,
 OptCM,OptSE,OptKE,OptEX,OptKD,OptWDM,OptWDF,OptUnicode:Boolean;
 StartRVA,StartVA,ForcedBaseLo:LongInt;
 HasStartRVA,HasStartVA,HasForcedBase:Boolean;
 { Importations : adresse (RVA) de l'entree de l'IAT et nom DLL!fonction }
 ImpCount:Integer;
 ImpRVA:Array[0..MAX_IMP-1] Of LongInt;
 ImpName:Array[0..MAX_IMP-1] Of String[79];
 { Exportations }
 ExpCount:Integer;
 ExpRVA:Array[0..MAX_IMP-1] Of LongInt;
 ExpName:Array[0..MAX_IMP-1] Of String[79];
 { Etiquettes du desassemblage (triees par RVA apres la premiere passe) }
 LblCount:LongInt;
 LblRVA:Array[0..MAX_LBL-1] Of LongInt;
 LblKind:Array[0..MAX_LBL-1] Of Byte;  { 1 = saut (loc_), 2 = appel (sub_) }
 LblRefs:Array[0..MAX_LBL-1] Of Word;
 CacheSec:Integer;  { section de la derniere lecture (XRead) }

Function UpStr(S:TString):TString;
Var
 I:Integer;
Begin
 For I:=1 To Length(S) Do If (S[I]>='a') And (S[I]<='z') Then S[I]:=Chr(Ord(S[I])-32);
 UpStr:=S;
End;

Function HexN(V:LongInt; N:Byte):TString;
Const
 D:String[16]='0123456789ABCDEF';
Var
 S:TString;
 I:Byte;
Begin
 S:='';
 For I:=1 To N Do Begin
  S:=D[(V And 15)+1]+S; V:=(V Shr 4) And $0FFFFFFF;
 End; HexN:=S;
End;
Function Hex8(V:LongInt):TString;Begin
 Hex8:=HexN(V,8);
End;

Function Hex4(V:Word):TString;Begin
 Hex4:=HexN(V,4);
End;

Function Hex2(V:Byte):TString;Begin
 Hex2:=HexN(V,2);
End;

Function U16(O:LongInt):Word;Begin
 If (O<0) Or (O+1>=DataSize) Then U16:=0 Else U16:=Word(Data^[O])+(Word(Data^[O+1]) Shl 8)
 ;
End;

Function U32(O:LongInt):LongInt;Begin
 If (O<0) Or (O+3>=DataSize) Then U32:=0 Else U32:=LongInt(Data^[O])+(LongInt(Data^[O+1])
 Shl 8)+(LongInt(Data^[O+2]) Shl 16)+(LongInt(Data^[O+3]) Shl 24);
End;

Function CStr(O:LongInt):TString;
Var
 S:TString;
Begin
 S:='';
 While (O>=0) And (O<DataSize) And (Data^[O]<>0) And (Length(S)<255) Do Begin
  S:=S+Chr(Data^[O]); Inc(O);
 End; CStr:=S;
End;

Procedure Put(S:TString);Begin
 WriteLn(OutF,S); If UseList Then WriteLn(ListF,S);
End;

Procedure PutMap(S:TString);Begin
 If UseMap Then WriteLn(MapF,S);
End;

Function ParseHex(S:TString; Var V:LongInt):Boolean;
Var
 I,D:Integer;
 C:Char;
Begin
 V:=0; ParseHex:=False; If S='' Then Exit;
 If S[1]='$' Then Delete(S,1,1);
 If (Length(S)>1) And (S[1]='0') And ((S[2]='x') Or (S[2]='X')) Then Delete(S,1,2);
 If (S<>'') And ((S[Length(S)]='h') Or (S[Length(S)]='H')) Then Delete(S,Length(S),1);
 If S='' Then Exit;
 For I:=1 To Length(S) Do Begin
  C:=S[I];
  If (C>='0') And (C<='9') Then D:=Ord(C)-48 Else If (UpCase(C)>='A') And (UpCase(C)<='F')
  Then D:=Ord(UpCase(C))-55 Else Exit;
  V:=V*16+D;
 End; ParseHex:=True;
End;


Function IntToStrX(N:LongInt):TString;
Var
 S:TString;
Begin
 Str(N,S);
 IntToStrX:=S;
End;

Function NameOnly(Const S:TString):TString;
Var
 I:Integer;
Begin
 I:=Length(S);
 While (I>0) And Not (S[I] In ['\','/',':']) Do Dec(I);
 NameOnly:=Copy(S,I+1,255);
End;

Function NoExt(Const S:TString):TString;
Var
 I:Integer;
Begin
 I:=Length(S);
 While (I>0) And Not (S[I] In ['.','\','/',':']) Do Dec(I);
 If (I>0) And (S[I]='.') Then NoExt:=Copy(S,1,I-1) Else NoExt:=S;
End;

{ Emplacements essayes pour la sortie : le nom demande, le repertoire
  courant, puis D:\ et C:\ (fichier lu sur le CD-ROM) }
Function OutCandidate(Const S:TString;K:Integer):TString;Begin
 Case K Of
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

Procedure Help;Begin
 WriteLn('DISNT ',VERSION,' - Cette commande permet de lancer le d'+#130,
         'sassembleur et analyseur Windows NT PE/COFF.');
 WriteLn;
 WriteLn('Syntaxe');
 WriteLn('  DISNT [options] fichier.exe');
 WriteLn('  DISNT [options] pilote.sys');
 WriteLn;
 WriteLn('Sans /O, le r'#130'sultat est plac'#130' dans un fichier portant le m'#136'me nom');
 WriteLn('que l''entr'#130'e, avec l''extension .ASM (sur un CD-ROM : r'#130'pertoire courant,');
 WriteLn('puis D:\ ou C:\). Les adresses sont hexad'#130'cimales');
 WriteLn('(exemples accept'#130's : 140001000, 0x1000, $1000 ou 1000h).');
 WriteLn;
 WriteLn('Fichiers de sortie');
 WriteLn('  /O:fichier       Choisit le fichier principal de desassemblage.');
 WriteLn('  /LIST:fichier    Duplique le rapport detaille dans ce fichier.');
 WriteLn('                   Sans nom, DISNT emploie <sortie>.LST.');
 WriteLn('  /MAP:fichier     Produit une carte des sections, imports, exports et');
 WriteLn('                   relocations. Sans nom: <sortie>.MAP.');
 WriteLn;
 WriteLn('Architecture et syntaxe');
 WriteLn('  /CPU:AUTO        Utilise le champ Machine du fichier PE (defaut).');
 WriteLn('  /CPU:X86         Demande une interpretation Intel 32 bits.');
 WriteLn('  /CPU:X64         Demande une interpretation AMD64/x86-64.');
 WriteLn('  /CPU:ARM         Selectionne le profil ARM 32 bits.');
 WriteLn('  /CPU:ARM64       Selectionne le profil ARM 64 bits.');
 WriteLn('                   x64, ARM et ARM64 : analyse PE seulement, sans');
 WriteLn('                   d'#130'sassemblage.');
 WriteLn('  /ASM:MASM        Syntaxe assembleur Microsoft (defaut).');
 WriteLn('  /ASM:NASM        Demande une presentation de type NASM.');
 WriteLn;
 WriteLn('Analyse du format PE/COFF');
 WriteLn('  /PE              Active l''analyse generale de l''image PE/COFF.');
 WriteLn('  /HDR             Affiche les en-tetes DOS, PE, COFF et optionnel.');
 WriteLn('  /SECTIONS        Enumere chaque section avec RVA, tailles virtuelle et');
 WriteLn('                   brute, position dans le fichier et attributs.');
 WriteLn('  /IMPORTS         Affiche chaque DLL et fonction ou ordinal importe.');
 WriteLn('  /EXPORTS         Affiche les fonctions exportees, leur nom et leur RVA.');
 WriteLn('  /RELOC           Analyse les blocs de relocations de base (.reloc).');
 WriteLn('  /RESOURCES       Affiche RVA et taille du repertoire de ressources.');
 WriteLn('  /EXCEPT          Affiche RVA et taille des donnees d''exception .pdata.');
 WriteLn;
 WriteLn('Point de depart et adressage');
 WriteLn('  /ENTRY           Desassemble au plus 4096 octets depuis le point');
 WriteLn('                   d''entree, au lieu de toutes les sections code.');
 WriteLn('  /RVA:adresse     Commence a cette adresse relative a l''image et limite');
 WriteLn('                   la passe de desassemblage a 4096 octets.');
 WriteLn('  /VA:adresse      Comme /RVA, mais avec une adresse virtuelle absolue;');
 WriteLn('                   l''ImageBase est automatiquement soustraite.');
 WriteLn('  /BASE:adresse    Remplace l''ImageBase du PE dans les adresses affichees.');
 WriteLn;
 WriteLn('Symboles, donnees et presentation');
 WriteLn('  /PDB:fichier     Inscrit le PDB associe dans le rapport. Cette version');
 WriteLn('                   ne decode pas encore le format PDB.');
 WriteLn('  /SYMBOLS         Noms symboliques (sub_, loc_, exportations ; toujours actifs).');
 WriteLn('  /DEMANGLE        Demande la simplification des noms C/C++ decores.');
 WriteLn('  /XREF            Nombre de r'#130'f'#130'rences devant chaque '#130'tiquette.');
 WriteLn('  /STRINGS         Recherche les chaines ASCII de 5 caracteres et plus.');
 WriteLn('  /UNICODE         Ajoute la recherche des chaines UTF-16LE.');
 WriteLn('  /DATA            Accept'#130'e, sans effet dans cette version.');
 WriteLn('  /COMMENTS        Commentaires automatiques (appels syst'#138'me, MajorFunction).');
 WriteLn('  /BYTES           Affiche les octets machine (active par defaut).');
 WriteLn('  /ADDR            Affiche les adresses virtuelles (active par defaut).');
 WriteLn;
 WriteLn('Profils Windows NT');
 WriteLn('  /KERNEL          Profil noyau: imports, exports, NTAPI et SYSCALL.');
 WriteLn('  /DRIVER          Profil pilote: imports, NTAPI et DriverEntry.');
 WriteLn('  /NATIVE          Signale une application du sous-syst'#138'me Native NT.');
 WriteLn('  /HAL             Recherche les references aux services de la HAL.');
 WriteLn('  /NTAPI           Identifie les fonctions de l''API Native NT.');
 WriteLn('  /SYSCALL         Recherche les sequences d''appel systeme NT.');
 WriteLn('  /DRIVERENTRY     Nomme le point d''entree PE DriverEntry.');
 WriteLn('  /DISPATCH        Recherche les initialisations de MajorFunction[].');
 WriteLn('  /UNLOAD          Recherche l''affectation de DriverUnload.');
 WriteLn('  /IRP             Annote les IRP_MJ_* (comme /DISPATCH) et les importations Io*.');
 WriteLn('  /IO              Filtre les API du gestionnaire d''entrees/sorties.');
 WriteLn('  /MM              Filtre les API du gestionnaire de memoire.');
 WriteLn('  /OB              Filtre les API de l''Object Manager.');
 WriteLn('  /PS              Filtre les API de gestion des processus et threads.');
 WriteLn('  /CM              Filtre les API du Configuration Manager.');
 WriteLn('  /SE              Filtre les API du Security Reference Monitor.');
 WriteLn('  /KE              Filtre les API du Kernel Executive.');
 WriteLn('  /EX              Filtre les API de l''Executive.');
 WriteLn('  /KD              Recherche les references au debogueur noyau.');
 WriteLn('  /WDM             Accept'#130'e, signal'#130'e dans le rapport.');
 WriteLn('  /WDF             Recherche les imports et constructions KMDF/UMDF.');
 WriteLn('  /STRUCT          Accept'#130'e, signal'#130'e dans le rapport.');
 WriteLn('  /NTVER:version   Definitions NT: AUTO, 3.51, 4.0, 2000, XP, 2003,');
 WriteLn('                   VISTA, 7, 8, 8.1, 10 ou 11 (defaut: AUTO).');
 WriteLn;
 WriteLn('Controle de la commande');
 WriteLn('  /V               Affiche le chargement et la progression.');
 WriteLn('  /Q               Supprime les messages de progression.');
 WriteLn('  /?               Affiche cette aide et retourne le code 0.');
 WriteLn;
 WriteLn('Exemples');
 WriteLn('  DISNT NTOSKRNL.EXE /KERNEL /EXPORTS /SYSCALL /O:NTOSKRNL.ASM');
 WriteLn('  DISNT DISK.SYS /DRIVER /DRIVERENTRY /IRP /XREF');
 WriteLn('  DISNT NTDLL.DLL /ENTRY /BYTES /ADDR /LIST:NTDLL.LST');
 WriteLn('  DISNT APP.EXE /RVA:1000 /STRINGS /MAP:APP.MAP /ASM:NASM');
 WriteLn('  DISNT C:\SORT.EXE /IMPORTS /XREF /O:D:\SORT.ASM');
 Halt(0);
End;

Procedure SetProfile(N:TString);Begin
 If N='KERNEL' Then Begin
  OptKernel:=True; OptExports:=True; OptImports:=True; OptNTAPI:=True; OptSyscall:=True;
 End;
 If N='DRIVER' Then Begin
  OptDriver:=True; OptImports:=True; OptDriverEntry:=True; OptNTAPI:=True;
 End;
End;


Procedure ParseArgs;
Var
 I,P:Integer;
 A,N,V:TString;
 X:LongInt;
 Got:Boolean;
Begin
 InName:=''; OutName:=''; ListName:=''; MapName:=''; PDBName:=''; CPUForce:='AUTO';
 AsmStyle:='MASM'; NTVersion:='AUTO'; Got:=False;
 OptAddr:=True; OptBytes:=True; OptHdr:=True; OptSections:=True;
 I:=1;
 While I<=ParamCount Do Begin
  A:=ParamStr(I); N:=UpStr(A);
  If (N='/?') Or (N='-?') Or (N='--HELP') Or (N='/H') Or (N='-H') Then Help;
  If (A<>'') And ((A[1]='/') Or (A[1]='-')) Then Begin
   Delete(N,1,1); P:=Pos(':',N); If P=0 Then Begin
    V:='';
   End Else
   Begin
    V:=Copy(A,P+2,255); Delete(N,P,255);
   End;
   If (N='O') Then OutName:=V Else If N='LIST' Then Begin
    ListName:=V; UseList:=True;
   End Else
   If N='MAP' Then Begin
    MapName:=V; UseMap:=True;
   End Else If N='CPU' Then CPUForce:=UpStr(V) Else
   If N='ASM' Then AsmStyle:=UpStr(V) Else If N='PDB' Then PDBName:=V Else If N=
   'NTVER' Then NTVersion:=UpStr(V) Else
   If N='BASE' Then Begin
    If Not ParseHex(V,X) Then Begin
     WriteLn('Adresse /BASE incorrecte.'); Halt(1);
    End; ForcedBaseLo:=X; HasForcedBase:=True;
   End Else
   If N='RVA' Then Begin
    If Not ParseHex(V,X) Then Begin
     WriteLn('Adresse /RVA incorrecte.'); Halt(1);
    End; StartRVA:=X; HasStartRVA:=True;
   End Else
   If N='VA' Then Begin
    If Not ParseHex(V,X) Then Begin
     WriteLn('Adresse /VA incorrecte.'); Halt(1);
    End; StartVA:=X; HasStartVA:=True;
   End Else
   If (N='PE') Or (N='HDR') Then OptHdr:=True Else If N='SECTIONS' Then OptSections:=
   True Else
   If N='IMPORTS' Then OptImports:=True Else If N='EXPORTS' Then OptExports:=
   True Else If N='RELOC' Then OptReloc:=True Else
   If N='RESOURCES' Then OptResources:=True Else If N='EXCEPT' Then OptExcept:=
   True Else If N='ENTRY' Then OptEntry:=True Else
   If N='KERNEL' Then SetProfile(N) Else If N='DRIVER' Then SetProfile(N) Else If N=
   'HAL' Then OptHAL:=True Else
   If N='NATIVE' Then OptNative:=True Else If N='SYSCALL' Then OptSyscall:=True Else If N=
   'NTAPI' Then OptNTAPI:=True Else
   If N='DRIVERENTRY' Then OptDriverEntry:=True Else If N='DISPATCH' Then OptDispatch:=
   True Else If N='UNLOAD' Then OptUnload:=True Else
   If N='IRP' Then OptIRP:=True Else If N='IO' Then OptIO:=True Else If N=
   'MM' Then OptMM:=True Else If N='OB' Then OptOB:=True Else
   If N='PS' Then OptPS:=True Else If N='CM' Then OptCM:=True Else If N='SE' Then OptSE:=
   True Else If N='KE' Then OptKE:=True Else
   If N='EX' Then OptEX:=True Else If N='KD' Then OptKD:=True Else If N=
   'WDM' Then OptWDM:=True Else If N='WDF' Then OptWDF:=True Else
   If N='STRUCT' Then OptStruct:=True Else If N='SYMBOLS' Then OptSymbols:=True Else If N=
   'DEMANGLE' Then OptDemangle:=True Else
   If N='XREF' Then OptXRef:=True Else If N='STRINGS' Then OptStrings:=True Else If N=
   'UNICODE' Then Begin
    OptUnicode:=True; OptStrings:=True;
   End Else
   If N='DATA' Then OptData:=True Else If N='COMMENTS' Then OptComments:=True Else If N=
   'BYTES' Then OptBytes:=True Else
   If N='ADDR' Then OptAddr:=True Else If N='V' Then OptVerbose:=True Else If N=
   'Q' Then OptQuiet:=True Else
   Begin
    WriteLn('Option inconnue : ',A); Halt(1);
   End;
  End Else If Not Got Then Begin
   InName:=A; Got:=True;
  End Else
  Begin
   WriteLn('Fichier surnum'#130'raire : ',A); Halt(1);
  End;
  Inc(I);
 End;
 If InName='' Then Begin
  WriteLn('Erreur : aucun fichier. Utilisez DISNT /?'); Halt(1);
 End;
 If OutName='' Then Begin
  OutName:=FExpand(InName); P:=Length(OutName);
  While (P>0) And (OutName[P]<>'.') And (OutName[P]<>'\') Do Dec(P);
  If (P>0) And (OutName[P]='.') Then Delete(OutName,P,255); OutName:=OutName+'.ASM';
 End;
End;

Function LoadFile:Boolean;
Var
 F:File;
 R:Word;
 Posn,Want:LongInt;
 E:Integer;
 {$IFDEF OS2PC}
 ZName:Array[0..259] Of Byte;
 ZBlk:Array[0..3] Of LongInt;
 {$ENDIF}
Begin
 LoadFile:=False; Assign(F,InName); Reset(F,1); E:=IOResult; If E<>0 Then Begin
  If OptVerbose Then WriteLn('Erreur ouverture: ',E); Exit;
 End; DataSize:=FileSize(F);
 If OptVerbose Then WriteLn('[V] Taille du fichier: ',DataSize,' octets; limite: ',
 MAX_FILE_SIZE,'.');
 If (DataSize<64) Or (DataSize>MAX_FILE_SIZE) Then Begin
  Close(F); Exit;
 End; GetMem(Data,DataSize); Posn:=0;
 While Posn<DataSize Do Begin
  Want:=DataSize-Posn; If Want>32767 Then Want:=32767;
  BlockRead(F,Data^[Posn],Word(Want),R); E:=IOResult; If (E<>0) Or (R=0) Then Break;
  Inc(Posn,R);
 End;
 Close(F); If Posn<>DataSize Then Begin
  FreeMem(Data,DataSize); Exit;
 End;
 {$IFDEF OS2PC}
 { Programme compresse (OS2Z) : seuls les 4096 premiers octets sont en
   clair ; on desassemble le programme d'origine, lu par le noyau }
 If (DataSize>32) And (Data^[28]=Ord('O')) And (Data^[29]=Ord('S')) And
    (Data^[30]=Ord('2')) And (Data^[31]=Ord('Z')) Then Begin
  FillChar(ZName,SizeOf(ZName),0);
  For Posn:=1 To Length(InName) Do If Posn<260 Then ZName[Posn-1]:=Ord(InName[Posn]);
  FillChar(ZBlk,SizeOf(ZBlk),0);
  If KTaskCtl(131,LongInt(@ZName[0]),LongInt(@ZBlk[0]),0)=1 Then Begin
   Want:=ZBlk[1];
   If (Want<64) Or (Want>MAX_FILE_SIZE) Then Begin
    FreeMem(Data,DataSize); Exit;
   End;
   FreeMem(Data,DataSize); DataSize:=Want; GetMem(Data,DataSize);
   ZBlk[0]:=0; ZBlk[1]:=LongInt(Data); ZBlk[2]:=DataSize;
   If KTaskCtl(130,LongInt(@ZName[0]),LongInt(@ZBlk[0]),0)<>DataSize Then Begin
    FreeMem(Data,DataSize); Exit;
   End;
   KTaskCtl(132,0,0,0);
   If OptVerbose Then WriteLn('[V] Programme compresse (OS2Z) : ',DataSize,' octets a l''origine.');
  End;
 End;
 {$ENDIF}
 LoadFile:=True;
End;

Function MachineName:TString;Begin
 Case Machine Of $14C:MachineName:='Intel 80386'; $8664:MachineName:='AMD64';
 $1C0,$1C4:MachineName:='ARM'; $AA64:MachineName:='ARM64';
 Else MachineName:='Inconnue ($'+Hex4(Machine)+')';
End;
End;

Function RVAOfs(R:LongInt):LongInt;
Var
 I:Integer;
 Z:LongInt;
Begin
 If (R>=0) And (R<U32(OptOfs+60)) Then Begin
  RVAOfs:=R; Exit;
 End;
 For I:=0 To SectionCount-1 Do Begin
  Z:=Sections[I].VSize; If Sections[I].RawSize>Z Then Z:=Sections[I].RawSize;
  If (R>=Sections[I].RVA) And (R<Sections[I].RVA+Z) Then Begin
   RVAOfs:=Sections[I].RawPtr+(R-Sections[I].RVA); Exit;
  End;
 End; RVAOfs:=-1;
End;

Function ReadPE:Boolean;
Var
 I,J,DBase:Integer;
 O:LongInt;
 S:TString;
Begin
 ReadPE:=False; If (U16(0)<>$5A4D) Then Exit; PEOfs:=U32($3C);
 If (PEOfs<0) Or (PEOfs+24>=DataSize) Or (U32(PEOfs)<>$00004550) Then Exit;
 Machine:=U16(PEOfs+4); SectionCount:=U16(PEOfs+6); OptSize:=U16(PEOfs+20);
 If SectionCount>MAX_SECTIONS Then Exit;
 OptOfs:=PEOfs+24; OptMagic:=U16(OptOfs); IsPE64:=OptMagic=$20B;
 If (OptMagic<>$10B) And Not IsPE64 Then Exit;
 EntryRVA:=U32(OptOfs+16); If IsPE64 Then Begin
  ImageBaseLo:=U32(OptOfs+24); ImageBaseHi:=U32(OptOfs+28); Subsystem:=U16(OptOfs+68);
  DBase:=112;
 End
  Else
 Begin
  ImageBaseLo:=U32(OptOfs+28); ImageBaseHi:=0; Subsystem:=U16(OptOfs+68); DBase:=96;
 End;
 SizeOfImage:=U32(OptOfs+56);
 For I:=0 To 15 Do Begin
  DirRVA[I]:=U32(OptOfs+DBase+I*8); DirSize[I]:=U32(OptOfs+DBase+I*8+4);
 End;
 O:=OptOfs+OptSize;
 For I:=0 To SectionCount-1 Do Begin
  S:='';
  For J:=0 To 7 Do If Data^[O+J]<>0 Then S:=S+Chr(Data^[O+J]); Sections[I].Name:=S;
  Sections[I].VSize:=U32(O+8); Sections[I].RVA:=U32(O+12); Sections[I].RawSize:=U32(O+16);
  Sections[I].RawPtr:=U32(O+20); Sections[I].Characteristics:=U32(O+36); Inc(O,40);
 End; ReadPE:=True;
End;

Procedure ReportHeaders;
Var
 I:Integer;
 Base:TString;
Begin
 If IsPE64 Then Base:=Hex8(ImageBaseHi)+Hex8(ImageBaseLo) Else Base:=Hex8(ImageBaseLo);
 Put('; DISNT '+VERSION+' - Windows NT PE/COFF'); Put('; Fichier          : '+InName);
 If IsPE64 Then Put('; Format           : PE32+') Else Put('; Format           : PE32');
 Put('; Machine          : '+MachineName); Put('; Image Base       : '+Base);
 Put('; Taille image     : '+Hex8(SizeOfImage));
 Put('; Point d''entree   : RVA '+Hex8(EntryRVA));
 Put('; Sous-systeme    : '+Hex4(Subsystem));
 Put('; Sections         : '+Hex4(SectionCount)); Put('; Version NT       : '+NTVersion);
 Put('; Profil           : '+CPUForce+' / '+AsmStyle);
 If OptKernel Then Put('; Analyse noyau NT activee.') Else If OptDriver Then Put(
 '; Analyse pilote NT activee.');
 If OptNative Or (Subsystem=1) Then Put('; Sous-systeme Native NT detecte.');
 If PDBName<>'' Then Put('; PDB demande      : '+PDBName+
 ' (lecture de types PDB non disponible)');
 If OptSections Then Begin
  Put(''); Put('; Sections:');
  For I:=0 To SectionCount-1 Do Begin
   Put(';   '+Sections[I].Name+' RVA='+Hex8(Sections[I].RVA)+' VSIZE='+Hex8(
   Sections[I].VSize)+' RAW='+Hex8(Sections[I].RawPtr)+'/'+Hex8(Sections[I].RawSize));
   PutMap(Sections[I].Name+' RVA '+Hex8(Sections[I].RVA)+' SIZE '+Hex8(Sections[I].VSize))
   ;
  End;
 End;
End;


{ Nom C++ decore (Microsoft) simplifie : ?Nom@Classe@Espace@@... devient
  Espace::Classe::Nom ; les autres noms sont rendus tels quels }
Function Demangle(S:TString):TString;
Var
 R,Part:TString;
 P:Integer;
Begin
 Demangle:=S;
 If Not OptDemangle Then Exit;
 If (Length(S)<2) Or (S[1]<>'?') Then Begin
  { _Nom@8 (stdcall) devient Nom }
  If (Length(S)>1) And (S[1]='_') Then Begin
   P:=Pos('@',S);
   If P>2 Then Demangle:=Copy(S,2,P-2);
  End;
  Exit;
 End;
 Delete(S,1,1);
 If S[1]='?' Then Exit; { operateurs ??0, ??1... : laisses tels quels }
 P:=Pos('@@',S);
 If P=0 Then Exit;
 S:=Copy(S,1,P-1);
 R:='';
 While S<>'' Do Begin
  P:=Pos('@',S);
  If P=0 Then Begin
   Part:=S;
   S:='';
  End
   Else
  Begin
   Part:=Copy(S,1,P-1);
   Delete(S,1,P);
  End;
  If R='' Then R:=Part Else R:=Part+'::'+R;
 End;
 Demangle:=R;
End;

{ Filtre des importations par composant du noyau NT (/IO, /MM...) }
Function ImportWanted(Const DLL,Fn:TString):Boolean;
Var
 Any:Boolean;
 U,P2:TString;
Begin
 Any:=OptIO Or OptMM Or OptOB Or OptPS Or OptCM Or OptSE Or OptKE Or
      OptEX Or OptKD Or OptHAL Or OptWDF;
 If Not Any Then Begin
  ImportWanted:=True;
  Exit;
 End;
 U:=UpStr(DLL);
 P2:=Copy(Fn,1,2);
 ImportWanted:=(OptIO And ((P2='Io') Or (Copy(Fn,1,3)='Iof'))) Or
               (OptMM And (P2='Mm')) Or (OptOB And (P2='Ob')) Or
               (OptPS And (P2='Ps')) Or (OptCM And (P2='Cm')) Or
               (OptSE And (P2='Se')) Or (OptKE And (P2='Ke')) Or
               (OptEX And (P2='Ex')) Or (OptKD And (P2='Kd')) Or
               (OptHAL And ((U='HAL.DLL') Or (Copy(Fn,1,3)='Hal'))) Or
               (OptWDF And ((U='WDFLDR.SYS') Or (Copy(Fn,1,3)='Wdf')));
End;

{ Importations : lues une fois (le desassemblage nomme les appels a
  travers l'IAT), affichees avec /IMPORTS }
Procedure CollectImports;
Var
 O,N,T,IAT,NameO,Val,Step:LongInt;
 DLL,Fn:TString;
 Ordinal:Boolean;
Begin
 ImpCount:=0;
 If DirRVA[1]=0 Then Exit;
 O:=RVAOfs(DirRVA[1]); If O<0 Then Exit;
 If IsPE64 Then Step:=8 Else Step:=4;
 While (O+19<DataSize) And (U32(O+12)<>0) Do Begin
  DLL:=CStr(RVAOfs(U32(O+12)));
  T:=U32(O); IAT:=U32(O+16);
  If T=0 Then T:=IAT;
  T:=RVAOfs(T);
  N:=0;
  While (T>=0) And (T+Step<=DataSize) And (N<4096) Do Begin
   Val:=U32(T); If Val=0 Then Break; Ordinal:=False;
   If IsPE64 Then Ordinal:=(U32(T+4) And LongInt($80000000))<>0 Else Ordinal:=(
   Val And LongInt($80000000))<>0;
   If Ordinal Then Fn:='#'+Hex4(Word(Val And $FFFF)) Else
   Begin
    NameO:=RVAOfs(Val); If NameO>=0 Then Fn:=Demangle(CStr(NameO+2)) Else Fn:='?';
   End;
   If ImpCount<MAX_IMP Then Begin
    ImpRVA[ImpCount]:=IAT+N*Step;
    ImpName[ImpCount]:=DLL+'!'+Fn;
    Inc(ImpCount);
   End;
   Inc(T,Step); Inc(N);
  End; Inc(O,20);
 End;
End;

Procedure ReportImports;
Var
 I,P:Integer;
 DLL,Fn,Note:TString;
Begin
 If ImpCount=0 Then Begin
  Put('; Aucune importation.'); Exit;
 End;
 Put(''); Put('; Importations:');
 DLL:='';
 For I:=0 To ImpCount-1 Do Begin
  P:=Pos('!',ImpName[I]);
  Fn:=Copy(ImpName[I],P+1,255);
  If Copy(ImpName[I],1,P-1)<>DLL Then Begin
   DLL:=Copy(ImpName[I],1,P-1);
   Put('; ['+DLL+']');
  End;
  If ImportWanted(DLL,Fn) Then Begin
   Note:='';
   If OptNTAPI And ((Copy(Fn,1,2)='Nt') Or (Copy(Fn,1,2)='Zw')) Then
    Note:='  (API native NT)';
   Put(';   '+ImpName[I]+'  IAT '+Hex8(ImageBaseLo+ImpRVA[I])+Note);
  End;
  PutMap('IMPORT '+Hex8(ImageBaseLo+ImpRVA[I])+' '+ImpName[I]);
 End;
End;

Procedure CollectExports;
Var
 O,Names,Ords,Funcs,NO,FO:LongInt;
 I,C:LongInt;
 Ord:Word;
Begin
 ExpCount:=0;
 If DirRVA[0]=0 Then Exit;
 O:=RVAOfs(DirRVA[0]); If O<0 Then Exit; C:=U32(O+24); Names:=RVAOfs(U32(O+32));
 Ords:=RVAOfs(U32(O+36)); Funcs:=RVAOfs(U32(O+28));
 For I:=0 To C-1 Do If ExpCount<MAX_IMP Then Begin
  NO:=RVAOfs(U32(Names+I*4)); Ord:=U16(Ords+I*2);
  FO:=U32(Funcs+LongInt(Ord)*4);
  ExpRVA[ExpCount]:=FO;
  ExpName[ExpCount]:=Demangle(CStr(NO));
  Inc(ExpCount);
 End;
End;

Procedure ReportExports;
Var
 I:Integer;
Begin
 If ExpCount=0 Then Begin
  Put('; Aucune exportation.'); Exit;
 End;
 Put(''); Put('; Exportations:');
 For I:=0 To ExpCount-1 Do Begin
  Put(';   '+ExpName[I]+' RVA '+Hex8(ExpRVA[I]));
  PutMap('EXPORT '+Hex8(ExpRVA[I])+' '+ExpName[I]);
 End;
End;

Procedure ReportRelocs;
Var
 O,E,BSize,Page,C,I:LongInt;
 W:Word;
Begin
 O:=RVAOfs(DirRVA[5]); E:=O+DirSize[5]; If (O<0) Or (DirRVA[5]=0) Then Begin
  Put('; Aucune relocalisation.'); Exit;
 End; Put(''); Put('; Relocalisations:');
 While (O+8<=E) And (O+8<=DataSize) Do Begin
  Page:=U32(O); BSize:=U32(O+4); If BSize<8 Then Break; C:=(BSize-8) Div 2;
  Put(';   Page RVA '+Hex8(Page)+' : '+Hex8(C)+' entree(s)');
  For I:=0 To C-1 Do Begin
   W:=U16(O+8+I*2);
   If (W Shr 12)<>0 Then PutMap('RELOC '+Hex8(Page+(W And $FFF))+' TYPE '+Hex2(W Shr 12));
  End; Inc(O,BSize);
 End;
End;

Procedure ReportStrings;
Var
 I,J:LongInt;
 S:TString;
Begin
 Put(''); Put('; Chaines:'); I:=0;
 While I<DataSize Do Begin
  If (Data^[I]>=32) And (Data^[I]<127) Then Begin
   J:=I; S:='';
   While (J<DataSize) And (Data^[J]>=32) And (Data^[J]<127) And (Length(S)<200) Do Begin
    S:=S+Chr(Data^[J]); Inc(J);
   End;
   If Length(S)>=5 Then Put('; '+Hex8(I)+'  "'+S+'"'); If J>I Then I:=J Else Inc(I);
  End Else Inc(I);
 End;
End;


{ Chaines UTF-16LE (caractere ASCII imprimable suivi d'un octet nul) }
Procedure ReportUStrings;
Var
 I,J:LongInt;
 S:TString;
Begin
 Put(''); Put('; Chaines UTF-16LE:'); I:=0;
 While I+1<DataSize Do Begin
  If (Data^[I]>=32) And (Data^[I]<127) And (Data^[I+1]=0) Then Begin
   J:=I; S:='';
   While (J+1<DataSize) And (Data^[J]>=32) And (Data^[J]<127) And (Data^[J+1]=0) And
         (Length(S)<200) Do Begin
    S:=S+Chr(Data^[J]); Inc(J,2);
   End;
   If Length(S)>=5 Then Put('; '+Hex8(I)+'  L"'+S+'"'); If J>I Then I:=J Else Inc(I);
  End Else Inc(I);
 End;
End;

{ ============================================================
  ACCES AU CODE PAR RVA (pour le decodeur)
  ============================================================ }

Function XRead(A:LongInt):Byte;
Var
 I:Integer;
 O:LongInt;
Begin
 If (CacheSec<0) Or (A<Sections[CacheSec].RVA) Or
    (A>=Sections[CacheSec].RVA+Sections[CacheSec].RawSize) Then Begin
  CacheSec:=-1;
  For I:=0 To SectionCount-1 Do
   If (CacheSec<0) And (A>=Sections[I].RVA) And
      (A<Sections[I].RVA+Sections[I].RawSize) Then CacheSec:=I;
 End;
 If CacheSec>=0 Then O:=Sections[CacheSec].RawPtr+(A-Sections[CacheSec].RVA)
                Else O:=RVAOfs(A);
 If (O>=0) And (O<DataSize) Then XRead:=Data^[O] Else XRead:=0;
End;

{ Etiquettes : ajoutees en vrac a la premiere passe, puis triees et
  fusionnees (recherche dichotomique a la seconde passe) }
Procedure AddLbl(R:LongInt;K:Byte);Begin
 If LblCount<MAX_LBL Then Begin
  LblRVA[LblCount]:=R;
  LblKind[LblCount]:=K;
  LblRefs[LblCount]:=1;
  Inc(LblCount);
 End;
End;

Procedure SortLbl;
Var
 Gap,I,J,N:LongInt;
 TR:LongInt;
 TK:Byte;
 TC:Word;
Begin
 Gap:=LblCount Div 2;
 While Gap>0 Do Begin
  For I:=Gap To LblCount-1 Do Begin
   J:=I;
   While (J>=Gap) And (LblRVA[J-Gap]>LblRVA[J]) Do Begin
    TR:=LblRVA[J]; LblRVA[J]:=LblRVA[J-Gap]; LblRVA[J-Gap]:=TR;
    TK:=LblKind[J]; LblKind[J]:=LblKind[J-Gap]; LblKind[J-Gap]:=TK;
    TC:=LblRefs[J]; LblRefs[J]:=LblRefs[J-Gap]; LblRefs[J-Gap]:=TC;
    Dec(J,Gap);
   End;
  End;
  Gap:=Gap Div 2;
 End;
 { Fusion des doublons : nature la plus forte, references additionnees }
 N:=0;
 For I:=0 To LblCount-1 Do Begin
  If (N>0) And (LblRVA[N-1]=LblRVA[I]) Then Begin
   If LblKind[I]>LblKind[N-1] Then LblKind[N-1]:=LblKind[I];
   If LongInt(LblRefs[N-1])+LblRefs[I]<65535 Then Inc(LblRefs[N-1],LblRefs[I]);
  End
   Else
  Begin
   LblRVA[N]:=LblRVA[I]; LblKind[N]:=LblKind[I]; LblRefs[N]:=LblRefs[I];
   Inc(N);
  End;
 End;
 LblCount:=N;
End;

Function FindLbl(R:LongInt):LongInt;
Var
 L,H,M:LongInt;
Begin
 FindLbl:=-1;
 L:=0; H:=LblCount-1;
 While L<=H Do Begin
  M:=(L+H) Div 2;
  If LblRVA[M]=R Then Begin
   FindLbl:=M; Exit;
  End;
  If LblRVA[M]<R Then L:=M+1 Else H:=M-1;
 End;
End;

Function ExpIndex(R:LongInt):Integer;
Var
 I:Integer;
Begin
 ExpIndex:=-1;
 For I:=0 To ExpCount-1 Do If ExpRVA[I]=R Then Begin
  ExpIndex:=I; Exit;
 End;
End;

Function LblName(I:LongInt):TString;
Var
 E:Integer;
Begin
 E:=ExpIndex(LblRVA[I]);
 If E>=0 Then LblName:=ExpName[E] Else
 If LblRVA[I]=EntryRVA Then Begin
  If OptDriverEntry Then LblName:='DriverEntry' Else LblName:='EntryPoint';
 End
  Else
 If LblKind[I]=2 Then LblName:='sub_'+Hex8(ImageBaseLo+LblRVA[I])
                 Else LblName:='loc_'+Hex8(ImageBaseLo+LblRVA[I]);
End;

{ Crochets du decodeur : cible d'un saut, immediat, adresse absolue }
Function XTgtStr(T:LongInt):TString;
Var
 I:LongInt;
Begin
 I:=FindLbl(T);
 If I>=0 Then XTgtStr:=LblName(I)
         Else XTgtStr:=Hex8(ImageBaseLo+T)+'h';
End;

Function XImmStr(V:LongInt):TString;
Var
 S:TString;
Begin
 S:=Hex8(V);
 If S[1]>'9' Then S:='0'+S;
 XImmStr:=S+'h';
End;

Function XAbsStr(V:LongInt):TString;
Var
 I:Integer;
 R:LongInt;
Begin
 XAbsStr:='';
 R:=V-ImageBaseLo;
 For I:=0 To ImpCount-1 Do If ImpRVA[I]=R Then Begin
  XAbsStr:='['+ImpName[I]+']'; Exit;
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

{ ============================================================
  DESASSEMBLAGE
  ============================================================ }

Const
 IrpMj:Array[0..27] Of String[24]=(
  'CREATE','CREATE_NAMED_PIPE','CLOSE','READ','WRITE','QUERY_INFORMATION',
  'SET_INFORMATION','QUERY_EA','SET_EA','FLUSH_BUFFERS',
  'QUERY_VOLUME_INFORMATION','SET_VOLUME_INFORMATION','DIRECTORY_CONTROL',
  'FILE_SYSTEM_CONTROL','DEVICE_CONTROL','INTERNAL_DEVICE_CONTROL',
  'SHUTDOWN','LOCK_CONTROL','CLEANUP','CREATE_MAILSLOT','QUERY_SECURITY',
  'SET_SECURITY','POWER','SYSTEM_CONTROL','DEVICE_CHANGE','QUERY_QUOTA',
  'SET_QUOTA','PNP');

Var
 LastEAX:LongInt;
 HasEAX:Boolean;

{ Presentation NASM : dword [x] au lieu de DWORD PTR [x], [ds:x] }
Function ToNasm(S:TString):TString;
Const
 Sz:Array[1..6] Of String[6]=('TBYTE','QWORD','FWORD','DWORD','WORD','BYTE');
 Nz:Array[1..6] Of String[5]=('tword','qword','far','dword','word','byte');
 Sg:Array[1..6] Of String[2]=('ES','CS','SS','DS','FS','GS');
Var
 I,P:Integer;
Begin
 For I:=1 To 6 Do Begin
  P:=Pos(Sz[I]+' PTR ',S);
  If P>0 Then S:=Copy(S,1,P-1)+Nz[I]+' '+Copy(S,P+Length(Sz[I])+5,255);
 End;
 For I:=1 To 6 Do Begin
  P:=Pos(Sg[I]+':[',S);
  If P>0 Then S:=Copy(S,1,P-1)+'['+Sg[I]+':'+Copy(S,P+4,255);
 End;
 ToNasm:=S;
End;

{ Commentaire automatique d'une instruction deja decodee }
Function AutoComment(Const Mn,Ops:TString):TString;
Var
 C:TString;
 K:LongInt;
Begin
 C:='';
 If OptSyscall Or OptComments Then Begin
  If ((Mn='INT') And (Ops='2Eh')) Or (Mn='SYSENTER') Then Begin
   C:='appel syst'#138'me NT';
   If HasEAX Then C:=C+', service '+Hex4(Word(LastEAX))+'h';
  End;
 End;
 If (OptDispatch Or OptIRP Or OptUnload Or OptComments) And (Mn='MOV') And
    XHasMRM And ((XMod=1) Or (XMod=2)) And ((XOpc=$C7) Or (XOpc=$89)) Then Begin
  K:=XDispV;
  If (OptDispatch Or OptIRP Or OptComments) And (K>=$38) And (K<=$A4) And
     ((K-$38) Mod 4=0) Then
   C:='DRIVER_OBJECT.MajorFunction[IRP_MJ_'+IrpMj[(K-$38) Div 4]+']'
  Else If (OptUnload Or OptComments) And (K=$34) Then
   C:='DRIVER_OBJECT.DriverUnload';
 End;
 { Valeur de EAX pour le numero de service d'un appel systeme }
 If (Mn='MOV') And (XOpc=$B8) And (Copy(Ops,1,5)='EAX, ') Then Begin
  HasEAX:=ParseHex(Copy(Ops,6,255),LastEAX);
 End
  Else
 If (Copy(Ops,1,3)='EAX') Or (Mn='CALL') Then HasEAX:=False;
 AutoComment:=C;
End;

{ Bornes du code a desassembler dans la section I (RVA) }
Procedure CodeRange(I:Integer;Var S,E:LongInt);Begin
 S:=Sections[I].RVA;
 If (Sections[I].VSize>0) And (Sections[I].VSize<Sections[I].RawSize) Then
  E:=S+Sections[I].VSize
 Else
  E:=S+Sections[I].RawSize;
 If HasStartRVA Then Begin
  S:=StartRVA; E:=S+WINDOW_SIZE;
 End
  Else
 If OptEntry Then Begin
  S:=EntryRVA; E:=S+WINDOW_SIZE;
 End;
End;

Function IsCodeSection(I:Integer):Boolean;Begin
 IsCodeSection:=(Sections[I].Characteristics And
                 (IMAGE_SCN_MEM_EXECUTE Or IMAGE_SCN_CNT_CODE))<>0;
End;

Procedure Disassemble;
Var
 I,Pass:Integer;
 A,S,E,LI:LongInt;
 L,J:Integer;
 Mn,Ops,Raw,Addr,Line,Cm:TString;
 IsX86:Boolean;
Begin
 IsX86:=((Machine=$14C) And Not IsPE64 And (CPUForce<>'X64') And
         (CPUForce<>'ARM') And (CPUForce<>'ARM64')) Or (CPUForce='X86');
 If Not IsX86 Then Begin
  Put('');
  Put('; D'#130'sassemblage non disponible pour '+MachineName+
      ' ; analyse PE seulement.'); Exit;
 End;
 { Premiere passe : cibles des sauts et des appels }
 LblCount:=0;
 CacheSec:=-1;
 If EntryRVA<>0 Then AddLbl(EntryRVA,2);
 For I:=0 To ExpCount-1 Do AddLbl(ExpRVA[I],2);
 For Pass:=1 To 2 Do Begin
  If Pass=2 Then Begin
   SortLbl;
   Put(''); Put('.code');
  End;
  For I:=0 To SectionCount-1 Do If IsCodeSection(I) Or HasStartRVA Then Begin
   CodeRange(I,S,E);
   If HasStartRVA Or OptEntry Then Begin
    If (S<Sections[I].RVA) Or (S>=Sections[I].RVA+Sections[I].RawSize) Then Continue;
   End;
   XEnd:=E;
   If Pass=2 Then Begin
    Put(''); Put('; section '+Sections[I].Name);
   End;
   HasEAX:=False;
   A:=S;
   While A<E Do Begin
    X86Decode(A,True,Mn,Ops,L);
    If L<1 Then L:=1;
    If Pass=1 Then Begin
     If XHasTgt And (XTarget>=0) And (XTarget<SizeOfImage) Then Begin
      If XKind=XK_CALL Then AddLbl(XTarget,2) Else AddLbl(XTarget,1);
     End;
    End
     Else
    Begin
     LI:=FindLbl(A);
     If LI>=0 Then Begin
      If LblKind[LI]=2 Then Put('');
      Line:=LblName(LI)+':';
      If OptXRef And (LblRVA[LI]<>EntryRVA) And (ExpIndex(LblRVA[LI])<0) Then
       Line:=Line+'  ; '+IntToStrX(LblRefs[LI])+' r'#130'f'#130'rence(s)';
      Put(Line);
      PutMap('LABEL '+Hex8(ImageBaseLo+A)+' '+LblName(LI));
     End;
     Raw:='';
     If OptBytes Then Begin
      For J:=0 To L-1 Do If J<8 Then Raw:=Raw+Hex2(XRead(A+J))+' ';
      If L>8 Then Raw:=Raw+'+';
      While Length(Raw)<26 Do Raw:=Raw+' ';
     End;
     Addr:='';
     If OptAddr Then Begin
      If IsPE64 Then Addr:=Hex8(ImageBaseHi)+Hex8(ImageBaseLo+A)
                Else Addr:=Hex8(ImageBaseLo+A);
      Addr:=Addr+'  ';
     End;
     Cm:=AutoComment(Mn,Ops);
     Line:=Mn;
     If Ops<>'' Then Begin
      While Length(Line)<8 Do Line:=Line+' ';
      Line:=Line+' '+Ops;
     End;
     If AsmStyle='NASM' Then Line:=ToNasm(Line);
     If Cm<>'' Then Begin
      While Length(Line)<40 Do Line:=Line+' ';
      Line:=Line+' ; '+Cm;
     End;
     Put(Addr+Raw+Line);
    End;
    Inc(A,L);
   End;
   If HasStartRVA Or OptEntry Then Break;
  End;
 End;
End;

Var
 RC,K:Integer;
 Cand:TString;

BEGIN
 {$IFNDEF OS2PC}{$IFDEF FPC}
 DefaultTextLineBreakStyle:=tlbsCRLF; { fichiers texte en CR LF, comme sous OS/2 }
 {$ENDIF}{$ENDIF}
 FileMode:=0; { le fichier analyse n'est que lu (CD-ROM) }
 If ParamCount=0 Then Help;
 ParseArgs; If Not OptQuiet Then WriteLn('DISNT ',VERSION,' - analyse de ',InName);
 If Not LoadFile Then Begin
  WriteLn('Erreur : chargement impossible ou fichier trop grand.'); Halt(2);
 End;
 If Not ReadPE Then Begin
  WriteLn('Erreur : ce fichier n''est pas une image PE32/PE32+ valide.');
  FreeMem(Data,DataSize); Halt(3);
 End;
 If HasForcedBase Then Begin
  ImageBaseLo:=ForcedBaseLo; ImageBaseHi:=0;
 End;
 If HasStartVA Then Begin
  StartRVA:=StartVA-ImageBaseLo; HasStartRVA:=True;
 End;
 FileMode:=2;
 { Le fichier demande, puis le repertoire courant, puis D:\ et C:\ }
 K:=0;
 Repeat
  Cand:=OutCandidate(OutName,K);
  Assign(OutF,Cand); Rewrite(OutF); RC:=IOResult;
  Inc(K);
 Until (RC=0) Or (K>OutLast);
 If RC<>0 Then Begin
  WriteLn('Erreur : impossible de cr'#130'er ',OutName); FreeMem(Data,DataSize); Halt(4);
 End;
 OutName:=Cand;
 If UseList Then Begin
  If ListName='' Then ListName:=NoExt(OutName)+'.LST'; Assign(ListF,ListName); Rewrite(ListF);
  If IOResult<>0 Then UseList:=False;
 End;
 If UseMap Then Begin
  If MapName='' Then MapName:=NoExt(OutName)+'.MAP'; Assign(MapF,MapName); Rewrite(MapF);
  If IOResult<>0 Then UseMap:=False;
 End;
 CollectImports; CollectExports;
 ReportHeaders; If OptImports Then ReportImports; If OptExports Then ReportExports;
 If OptReloc Then ReportRelocs;
 If OptResources Then Put('; Ressources: RVA '+Hex8(DirRVA[2])+' taille '+Hex8(DirSize[2])
 );
 If OptExcept Then Put('; Exceptions: RVA '+Hex8(DirRVA[3])+' taille '+Hex8(DirSize[3]));
 If OptDriverEntry Then Put('; DriverEntry suppose: RVA '+Hex8(EntryRVA));
 If OptData Or OptStruct Or OptWDM Then
  Put('; Options /DATA, /STRUCT, /WDM : sans effet dans cette version.');
 If OptStrings Then ReportStrings;
 If OptUnicode Then ReportUStrings;
 Disassemble;
 Close(OutF); If UseList Then Close(ListF); If UseMap Then Close(MapF);
 FreeMem(Data,DataSize);
 If Not OptQuiet Then WriteLn('Sortie '#130'crite dans ',OutName);
END.

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: EMULPC - Emulateur PC, gestionnaire de machines a la
                facon de VirtualBox, identique a Virtualisation, mais
                dont le processeur de l'invite (Intel 8086 ou 80386) est
                emule en Pascal (dossier Systeme OS2-Zero). L'emulateur
                du processeur vient de la Virtualisation de Pasdows95
                (TOOLS/X86 du depot gladir/Pasdows95).
}

Program EMULPC;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\EMULPC.PAS EMULPC.EXE

  Emulateur PC est l'application Virtualisation (APPS/VIRTUAL.PAS)
  avec un seul changement : l'invite n'est pas executee directement sur
  le processeur par le noyau (KrnVirt : AMD-V, VT-x ou mode V86), mais
  par un emulateur du processeur ecrit en Pascal, instruction par
  instruction. Il ne demande donc ni AMD-V, ni VT-x, ni privilege : il
  tourne sur tout processeur qui fait tourner OS2-Zero. Il est plus lent
  que la virtualisation (chaque instruction de l'invite coute quelques
  centaines d'instructions de l'hote).

  Les menus OS/2, le gestionnaire de machines, la fenetre de la machine,
  les fichiers .vbox de VirtualBox, les disques (VHD fixes ou dynamiques,
  VDI, images brutes .IMG et VMDK plates, disquettes), le CD-ROM ISO
  9660 (El Torito), le BIOS et les peripheriques sont ceux de
  Virtualisation, repris tels quels :
  - BIOS : talons des vecteurs (OUT 0EEh puis RETF 2) servis par
    l'application : INT 10h, 11h, 12h, 13h (CHS, extensions LBA, CD-ROM
    E0h et 4Bh), 14h, 15h, 16h, 17h, 18h, 19h, 1Ah ; gestionnaires
    INT 08h et 09h de l'invite (code 16 bits) ; APM 1.2 (5307h : la
    machine s'eteint) ;
  - 8259A (maitre et esclave), 8254 (canaux 0 et 2, port 61h), 8042
    (clavier, A20), horloge CMOS, VGA (CRTC, sequenceur, controleur
    graphique, attributs, DAC ; texte, modes 04h a 06h, 13h et modes
    planaires 0Dh, 0Eh, 10h, 12h), port 92h, port E9h (journal) ;
  - IDE en PIO : disques ATA (1F0h), CD-ROM ATAPI (170h).
  Nouvelle machine : MSDOS-0, UNIX-0, OS2-Zero et Pasdows95 sont
  telecharges de GitHub (image ISO d'installation, https par TLS32.DLL,
  proxy HTTP_PROXY) comme dans Virtualisation.

  Le processeur emule se choisit pour chaque machine (Nouvelle machine
  et Configuration, groupe Systeme, liste Processeur ; attribut
  emulateur="8086", "80386" ou "PentiumPro" de l'element Description du
  .vbox, que Virtualisation et VirtualBox ignorent ; sans attribut :
  80386, ou Pentium Pro pour une machine de Virtualisation qui installe
  OS2-Zero ou Pasdows95) :

  - Intel 8086 (avec le coprocesseur 8087) : jeu d'instructions du
    8086/8088 seulement, memoire de 1 Mo (640 Ko de memoire
    conventionnelle), adresses repliees a 1 Mo (ligne A20 toujours
    fermee), pas de mode protege. Le 8086 n'a pas l'interruption 6
    (code invalide) : les codes ajoutes par le 80186 et les suivants
    se comportent comme sur un vrai 8086 :
      60h-6Fh -> sauts conditionnels 70h-7Fh (PUSHA, POPA, BOUND,
                 PUSH imm, IMUL imm, INS, OUTS et les prefixes 64h a
                 67h n'existent pas) ;
      0Fh     -> POP CS (aucune instruction de deux octets : ni
                 LGDT, ni MOV CR0, ni MOVZX...) ;
      C0h C1h -> RET imm16 et RET ; C8h C9h -> RETF imm16 et RETF ;
      F1h     -> prefixe LOCK ; D6h -> SALC ;
      8Ch/8Eh -> registre de segment sur deux bits (MOV CS permis) ;
    les autres codes non definis sont ignores (sans INT 6). PUSH SP
    empile la valeur deja decrementee, PUSHF rend les bits 12 a 15 a 1
    (c'est ainsi que les programmes reconnaissent un 8086), le nombre
    des decalages n'est pas reduit modulo 32, et la division par zero
    (INT 0) revient apres l'instruction. INT 15h AH=88h, E801h et E820h
    repondent qu'il n'y a pas de memoire etendue.

  - Intel 80386 (avec le coprocesseur 80387) : mode reel, mode protege
    16 et 32 bits (segments, LDT, portes d'appel, d'interruption et de
    tache, TSS, niveaux de privilege 0 a 3, controle des ports par
    IOPL et la carte d'E/S du TSS), mode virtuel 8086, pagination (pages
    de 4 Ko ; TLB), exceptions (#DE a #PF, faute double, triple faute
    -> remise a zero), ligne A20, x87. Les instructions venues avec le
    80486 et les suivants donnent l'interruption 6 comme sur un 80386 :
    CPUID, BSWAP, XADD, CMPXCHG, CMPXCHG8B, INVD, WBINVD, INVLPG,
    RDTSC, RDMSR, WRMSR, SYSENTER, SYSEXIT, CMOVcc, les indications
    0F 0D/18h-1Fh et MOV vers ou depuis CR4 ; les drapeaux AC et ID ne
    peuvent pas etre mis a 1 (un programme y reconnait un 80386). Le
    coprocesseur est emule avec les Double de l'hote (53 bits de
    mantisse au lieu de 64) ; le mot de controle x87 de l'hote est mis
    a 027Fh (exceptions masquees) dans la tache de l'emulateur, pour
    qu'un calcul de l'invite qui deborde donne l'infini ou NaN au lieu
    d'une exception de l'hote (le runtime d'OS2PC charge 1332h).

  - Intel Pentium Pro : le moteur complet de Pasdows95 (80486 et
    Pentium Pro : CPUID, CMOV, RDTSC, MSR, CR4 et les pages de 4 Mo).
    Il est propose pour OS2-Zero, Pasdows95 et Linux : le noyau
    d'OS2-Zero met CR4.PSE (pages de 4 Mo, partie 8 d'OS2KRNL) et ne
    demarre donc pas sur un vrai 80386 (TRAP 0006, comme le montre la
    machine 80386 de l'Emulateur PC).

  Nouvelle machine propose le 8086 pour MSDOS-0, UNIX-0 (noyau de 16
  bits du PC 8086) et DOS, le Pentium Pro pour OS2-Zero, Pasdows95 et
  Linux, le 80386 pour Windows et Autre.

  L'emulateur (partie Emulateur x86 ci-dessous, prefixe X) est celui
  de la Virtualisation de Pasdows95 (depot gladir/Pasdows95, fichiers
  TOOLS/X86/x0_state.pas, x1_alu.pas, x3_prot.pas, x2_exec.pas,
  x4_fpu.pas et x5_run.pas, inseres dans APPS/VIRTUAL.PAS par
  TOOLS/X86/SPLICE.py), un 80486/Pentium Pro emule ; il est repris ici
  dans ce seul fichier, avec la variable XCpu qui le restreint au 8086
  ou au 80386 (voir XCpu86 et XCpu386 dans XStep, XOp0F, XPopf, XIret
  et XRun). Il suit le contrat de KrnVirt(2, cadre) du noyau d'OS2-Zero
  (XRun) : la fonction KrnVirt de ce programme est un aiguillage local
  vers l'emulateur (0 information, 1 creer la machine : DosAllocMem de
  la memoire de l'invite, 2 executer une tranche de XSlice
  instructions, 3 detruire, 5 compteurs, 6 A20, 7 fenetre VGA
  A0000h-AFFFFh des modes planaires) ; seule la police 8 x 16 (4) est
  demandee au vrai KrnVirt du noyau (KrnVirtK). Les ports du BIOS (EDh
  POST, EEh services, EFh clavier) sortent vers VmStep (IoExit) comme
  sous Virtualisation ; les autres sont servis directement par IoIn et
  IoOut (crochets XHostIn, XHostOut), sans quitter l'emulateur ; les
  acces a la fenetre A0000h des modes planaires passent par PlRead et
  PlWrite (XHostVgaRd, XHostVgaWr).

  L'emulation tourne dans une tache separee (DosCreateThread, VmThread)
  : le Presentation Manager n'est pas preempte, la fenetre de la machine
  ne fait que recopier l'ecran de l'invite a la minuterie.

  Les machines de l'Emulateur PC sont dans leur propre dossier, C:\EMULPC
  (ou D:\EMULPC si C: est en lecture seule, comme sur le CD-ROM), et leur
  liste dans OS2.INI sous PM_EmulateurPC : elles ne se melangent pas avec
  celles de Virtualisation (C:\VMS). Un .vbox de Virtualisation ou de
  VirtualBox peut y etre copie : il demarre avec un 80386.

  Machine, Information de la machine : processeur emule, moteur,
  instructions executees et vitesse (millions d'instructions par
  seconde), exceptions, interruptions, defauts du TLB, sorties vers les
  services du BIOS, registres de controle.

  Parametres : /TEST (essais sans fenetre, resultat sur le port serie
  COM1) ; /START:nom (demarre la machine nommee) ; /BOOTTEST:disque ou
  image.ISO /HD:disque /HDMB:n /MEM:n /WAIT:n /RUN:n /KEYS:texte (| ou
  ^ : Entree, # : F5) /CPU:8086, /CPU:80386 ou /CPU:686 (Pentium Pro ;
  une image de disquette amorce par A:) ; /ADD:fichier (.vbox,
  disque ou image ISO) ; /NEW (Nouvelle machine) ; /VMS:dossier ;
  /TRACE ; /SHOT:COM ou /SHOT:fichier.BMP (image de l'invite a la fin
  de /BOOTTEST). }

{ >>> Emulateur x86 (venu de Pasdows95 : TOOLS/X86 de gladir/Pasdows95) }
{ ---- TOOLS/X86/x0_state.pas ---- }
{ ==================================================================== }
{ Emulateur x86 (TOOLS/X86) - x0 : etat du processeur, memoire         }
{ ==================================================================== }
{ Processeur 80486/Pentium emule en Pascal pour Virtualisation (moteur
  logiciel de VIRTUAL.EXE : Windows 95 a 11, Pasdows). L'hote fournit la memoire physique de l'invite (un
  bloc contigu XMem de XMemSize octets) et les crochets XHost* (ports
  d'E/S, fenetre VGA A0000h-AFFFFh des modes planaires). Les sorties vers
  l'hote ont les codes de KrnVirt (VXE_*) et le cadre des registres de
  VIRTUAL.EXE (voir x5_run.pas).

  Registres generaux dans l'ordre du codage x86 : 0 EAX, 1 ECX, 2 EDX,
  3 EBX, 4 ESP, 5 EBP, 6 ESI, 7 EDI. Segments : 0 ES, 1 CS, 2 SS, 3 DS,
  4 FS, 5 GS. Cache de segment : base, limite, attributs (octet d'acces
  du descripteur, plus le quartet G/D/L/AVL en bits 8 a 11 : D = 400h,
  G = 800h). }

Const
  XES = 0; XCS = 1; XSS = 2; XDS = 3; XFS = 4; XGS = 5;
  XAX = 0; XCX = 1; XDX = 2; XBX = 3; XSP = 4; XBP = 5; XSI = 6; XDI = 7;
  FL_CF = $1; FL_PF = $4; FL_AF = $10; FL_ZF = $40; FL_SF = $80; FL_TF = $100;
  FL_IF = $200; FL_DF = $400; FL_OF = $800; FL_IOPL = $3000; FL_NT = $4000;
  FL_RF = $10000; FL_VM = $20000; FL_AC = $40000; FL_ID = $200000;
  FL_ARITH = $8D5;
  XA_D = $400;                      { segment de 32 bits (D/B) }
  XA_G = $800;
  { codes de sortie (KrnVirt) }
  XE_IO = 1; XE_HLT = 2; XE_INTR = 3; XE_SHUT = 4; XE_NPF = 5; XE_FAIL = 6;
  XE_EXC = 7; XE_OTHER = 8;
  XTLBN = 1024;                     { entrees du TLB (direct) }

Type
  PXB = ^Byte;
  PXW = ^Word;
  PXL = ^LongInt;
  PXD = ^Double;

Var
  XR : Array[0..7] Of LongInt;      { registres generaux }
  XIp, XFl, XCpl : LongInt;
  XSel, XBase, XLim, XAtt : Array[0..5] Of LongInt;
  XLdtSel, XLdtBase, XLdtLim : LongInt;
  XTrSel, XTrBase, XTrLim, XTrAtt : LongInt;
  XGdtBase, XGdtLim, XIdtBase, XIdtLim : LongInt;
  XCr0, XCr2, XCr3, XCr4 : LongInt;
  XDr : Array[0..7] Of LongInt;
  XTscLo, XTscHi : LongInt;         { compteur de temps (instructions) }
  XMsrSysCs, XMsrSysEsp, XMsrSysEip : LongInt;
  { memoire de l'invite }
  XMem, XMemSize : LongInt;
  XA20 : LongInt;                   { masque de l'adresse physique (A20) }
  XVgaTrap : Boolean;               { A0000h-AFFFFh servi par l'hote }
  { modes derives (mis a jour par XModes) }
  XPM, XV86, XPG, XCs32, XSs32 : Boolean;
  { exceptions de l'instruction en cours }
  XExc, XErr : LongInt;             { vecteur (-1 : aucune), code d'erreur }
  XErrOn : Boolean;
  XSysAcc : Boolean;                { acces du systeme (tables) : superviseur }
  { TLB : page lineaire -> page physique ; adresse dans l'hote si la page
    est de la memoire ordinaire (sinon 0) }
  XTlbTag, XTlbPh, XTlbHost, XTlbFl : Array[0..XTLBN - 1] Of LongInt;
  { sortie vers l'hote }
  XExit, XInfo1, XInfo2, XNext : LongInt;
  XParity : Array[0..255] Of Byte;
  XPages : LongInt;                 { compteurs }
  XInsCnt, XTlbMiss : LongInt;
  { processeur emule (Emulateur PC d'OS2-Zero) : 86 = Intel 8086 (avec
    le 8087), 386 = Intel 80386 (avec le 80387), 486 = le moteur complet
    de Pasdows95 (80486/Pentium Pro) }
  XCpu : LongInt;
  XCpu86, XCpu386 : Boolean;

{ crochets de l'hote }
Function XHostIn(Port, Sz : LongInt) : LongInt; Forward;
Procedure XHostOut(Port, Sz, V : LongInt); Forward;
Function XHostIoExit(Port : LongInt) : Boolean; Forward;
Function XHostVgaRd(A : LongInt) : LongInt; Forward;
Procedure XHostVgaWr(A, V : LongInt); Forward;

Procedure XFault(V, E : LongInt);
Begin
  If XExc >= 0 Then Exit;
  XExc := V; XErr := E; XErrOn := True;
End;

Procedure XFaultN(V : LongInt);
Begin
  If XExc >= 0 Then Exit;
  XExc := V; XErr := 0; XErrOn := False;
End;

Procedure XModes;
Begin
  XPM := (XCr0 And 1) <> 0;
  XV86 := XPM And ((XFl And FL_VM) <> 0);
  XPG := XPM And (XCr0 < 0);
  XCs32 := XPM And Not XV86 And ((XAtt[XCS] And XA_D) <> 0);
  XSs32 := XPM And Not XV86 And ((XAtt[XSS] And XA_D) <> 0);
End;

Procedure XTlbFlush;
Var K : LongInt;
Begin
  For K := 0 To XTLBN - 1 Do XTlbTag[K] := -1;
End;

{ --- memoire physique --- }
Function XPhRdB(A : LongInt) : LongInt;
Begin
  A := A And XA20;
  If (A >= 0) And (A < XMemSize) Then
  Begin
    If XVgaTrap And (A >= $A0000) And (A < $B0000) Then XPhRdB := XHostVgaRd(A)
    Else XPhRdB := PXB(XMem + A)^;
  End
  Else XPhRdB := $FF;
End;

Procedure XPhWrB(A, V : LongInt);
Begin
  A := A And XA20;
  If (A >= 0) And (A < XMemSize) Then
  Begin
    If XVgaTrap And (A >= $A0000) And (A < $B0000) Then XHostVgaWr(A, V And $FF)
    Else PXB(XMem + A)^ := V;
  End;
End;

Function XPhRdL(A : LongInt) : LongInt;
Begin
  A := A And XA20;
  If (A >= 0) And (A <= XMemSize - 4) And Not (XVgaTrap And (A >= $9FFFD) And (A < $B0000)) Then
    XPhRdL := PXL(XMem + A)^
  Else
    XPhRdL := XPhRdB(A) Or (XPhRdB(A + 1) Shl 8) Or (XPhRdB(A + 2) Shl 16) Or (XPhRdB(A + 3) Shl 24);
End;

Procedure XPhWrL(A, V : LongInt);
Begin
  A := A And XA20;
  If (A >= 0) And (A <= XMemSize - 4) And Not (XVgaTrap And (A >= $9FFFD) And (A < $B0000)) Then
    PXL(XMem + A)^ := V
  Else
  Begin
    XPhWrB(A, V); XPhWrB(A + 1, V Shr 8); XPhWrB(A + 2, V Shr 16); XPhWrB(A + 3, V Shr 24);
  End;
End;

{ adresse dans l'hote d'une page physique de memoire ordinaire, sinon 0 }
Function XHostPage(P : LongInt) : LongInt;
Begin
  XHostPage := 0;
  If (P < 0) Or (P > XMemSize - 4096) Then Exit;
  If XVgaTrap And (P >= $A0000) And (P < $B0000) Then Exit;
  XHostPage := XMem + P;
End;

{ --- pagination : parcours des tables (CR3), bits A et D, droits ;
  rend l'adresse physique de la page, ou -1 (faute #PF posee) --- }
Function XWalk(Lin : LongInt; Wr : Boolean) : LongInt;
Var Pa, Pde, Pta, Pte, Ph, Fl, Ec, I : LongInt; User, Big : Boolean;
Begin
  XWalk := -1;
  Inc(XTlbMiss);
  User := (XCpl = 3) And Not XSysAcc;
  Pa := (XCr3 And LongInt($FFFFF000)) + ((Lin Shr 22) And $3FF) * 4;
  Pde := XPhRdL(Pa);
  Ec := 0;
  If Wr Then Ec := Ec Or 2;
  If User Then Ec := Ec Or 4;
  If (Pde And 1) = 0 Then
  Begin
    XCr2 := Lin;
    XFault(14, Ec);
    Exit;
  End;
  Big := ((Pde And $80) <> 0) And ((XCr4 And $10) <> 0);
  If Big Then
  Begin
    Pte := Pde;
    Pta := -1;
    Ph := (Pde And LongInt($FFC00000)) + (Lin And $3FF000);
    Fl := Pde;
  End
  Else
  Begin
    Pta := (Pde And LongInt($FFFFF000)) + ((Lin Shr 12) And $3FF) * 4;
    Pte := XPhRdL(Pta);
    If (Pte And 1) = 0 Then
    Begin
      XCr2 := Lin;
      XFault(14, Ec);
      Exit;
    End;
    Ph := Pte And LongInt($FFFFF000);
    Fl := Pde And Pte;             { U/S et R/W : les deux niveaux }
  End;
  { droits }
  If User And ((Fl And 4) = 0) Then
  Begin
    XCr2 := Lin;
    XFault(14, Ec Or 1);
    Exit;
  End;
  If Wr And ((Fl And 2) = 0) And (User Or ((XCr0 And $10000) <> 0)) Then
  Begin
    XCr2 := Lin;
    XFault(14, Ec Or 1);
    Exit;
  End;
  { bits A (accede) et D (modifie) }
  If (Pde And $20) = 0 Then XPhWrL(Pa, Pde Or $20);
  If Big Then
  Begin
    If Wr And ((Pde And $40) = 0) Then XPhWrL(Pa, Pde Or $60);
    Pte := XPhRdL(Pa);
  End
  Else
  Begin
    I := $20;
    If Wr Then I := $60;
    If (Pte And I) <> I Then
    Begin
      Pte := Pte Or I;
      XPhWrL(Pta, Pte);
    End;
  End;
  { TLB : droits combines des deux niveaux ; ecriture permise par le TLB
    seulement si la page est deja marquee modifiee (bit D) }
  If Big Then
  Begin
    Pte := XPhRdL(Pa);
    Fl := Pte;
  End
  Else Fl := Pde And Pte;
  I := 0;
  If (Fl And 4) <> 0 Then I := I Or 1;                       { utilisateur : lecture }
  If (Pte And $40) <> 0 Then
  Begin
    If ((Fl And 4) <> 0) And ((Fl And 2) <> 0) Then I := I Or 2;     { utilisateur : ecriture }
    If ((Fl And 2) <> 0) Or ((XCr0 And $10000) = 0) Then I := I Or 4; { superviseur : ecriture }
  End;
  Fl := I;
  I := (Lin Shr 12) And (XTLBN - 1);
  XTlbTag[I] := (Lin Shr 12) And $FFFFF;
  XTlbPh[I] := Ph;
  XTlbHost[I] := XHostPage(Ph And XA20);
  XTlbFl[I] := Fl;
  XWalk := Ph;
End;

{ adresse lineaire -> physique (-1 : faute) }
Function XTrans(Lin : LongInt; Wr : Boolean) : LongInt;
Var I, F : LongInt; User : Boolean;
Begin
  If Not XPG Then
  Begin
    XTrans := Lin;
    Exit;
  End;
  I := (Lin Shr 12) And (XTLBN - 1);
  If XTlbTag[I] = ((Lin Shr 12) And $FFFFF) Then
  Begin
    F := XTlbFl[I];
    User := (XCpl = 3) And Not XSysAcc;
    If Wr Then
    Begin
      If User Then
      Begin
        If (F And 2) <> 0 Then
        Begin
          XTrans := XTlbPh[I] + (Lin And $FFF);
          Exit;
        End;
      End
      Else If (F And 4) <> 0 Then
      Begin
        XTrans := XTlbPh[I] + (Lin And $FFF);
        Exit;
      End;
    End
    Else If Not User Or ((F And 1) <> 0) Then
    Begin
      XTrans := XTlbPh[I] + (Lin And $FFF);
      Exit;
    End;
  End;
  I := XWalk(Lin, Wr);
  If I = -1 Then XTrans := -1 Else XTrans := I + (Lin And $FFF);
End;

{ --- acces lineaires --- }
Function XLRdB(Lin : LongInt) : LongInt;
Var I, H : LongInt;
Begin
  If XPG Then
  Begin
    I := (Lin Shr 12) And (XTLBN - 1);
    If (XTlbTag[I] = ((Lin Shr 12) And $FFFFF)) And ((XCpl <> 3) Or XSysAcc Or ((XTlbFl[I] And 1) <> 0)) Then
    Begin
      H := XTlbHost[I];
      If H <> 0 Then XLRdB := PXB(H + (Lin And $FFF))^
      Else XLRdB := XPhRdB(XTlbPh[I] + (Lin And $FFF));
      Exit;
    End;
    I := XTrans(Lin, False);
    If I = -1 Then XLRdB := 0 Else XLRdB := XPhRdB(I);
    Exit;
  End;
  Lin := Lin And XA20;
  If (Lin >= 0) And (Lin < XMemSize) And (Not XVgaTrap Or (Lin < $A0000) Or (Lin >= $B0000)) Then XLRdB := PXB(XMem + Lin)^
  Else XLRdB := XPhRdB(Lin);
End;

Procedure XLWrB(Lin, V : LongInt);
Var I, H : LongInt;
Begin
  If XPG Then
  Begin
    I := (Lin Shr 12) And (XTLBN - 1);
    If XTlbTag[I] = ((Lin Shr 12) And $FFFFF) Then
    Begin
      H := XTlbFl[I];
      If ((XCpl = 3) And Not XSysAcc And ((H And 2) <> 0)) Or (((XCpl <> 3) Or XSysAcc) And ((H And 4) <> 0)) Then
      Begin
        H := XTlbHost[I];
        If H <> 0 Then PXB(H + (Lin And $FFF))^ := V
        Else XPhWrB(XTlbPh[I] + (Lin And $FFF), V);
        Exit;
      End;
    End;
    I := XTrans(Lin, True);
    If I <> -1 Then XPhWrB(I, V);
    Exit;
  End;
  Lin := Lin And XA20;
  If (Lin >= 0) And (Lin < XMemSize) And (Not XVgaTrap Or (Lin < $A0000) Or (Lin >= $B0000)) Then PXB(XMem + Lin)^ := V
  Else XPhWrB(Lin, V);
End;

Function XLRdW(Lin : LongInt) : LongInt;
Var I, H : LongInt;
Begin
  If (Lin And $FFF) = $FFF Then
  Begin
    I := XLRdB(Lin);
    If XExc >= 0 Then Begin XLRdW := 0; Exit; End;
    XLRdW := I Or (XLRdB(Lin + 1) Shl 8);
    Exit;
  End;
  If XPG Then
  Begin
    I := (Lin Shr 12) And (XTLBN - 1);
    If (XTlbTag[I] = ((Lin Shr 12) And $FFFFF)) And ((XCpl <> 3) Or XSysAcc Or ((XTlbFl[I] And 1) <> 0)) Then
    Begin
      H := XTlbHost[I];
      If H <> 0 Then
      Begin
        XLRdW := PXW(H + (Lin And $FFF))^;
        Exit;
      End;
    End;
    I := XTrans(Lin, False);
    If I = -1 Then Begin XLRdW := 0; Exit; End;
    XLRdW := XPhRdB(I) Or (XPhRdB(I + 1) Shl 8);
    Exit;
  End;
  Lin := Lin And XA20;
  If (Lin >= 0) And (Lin < XMemSize - 1) And (Not XVgaTrap Or (Lin < $9FFFF) Or (Lin >= $B0000)) Then XLRdW := PXW(XMem + Lin)^
  Else XLRdW := XPhRdB(Lin) Or (XPhRdB(Lin + 1) Shl 8);
End;

Procedure XLWrW(Lin, V : LongInt);
Var I, H, P2 : LongInt;
Begin
  If (Lin And $FFF) = $FFF Then
  Begin
    { a cheval sur deux pages : les deux traduites avant d'ecrire }
    If XPG Then
    Begin
      I := XTrans(Lin, True);
      If I = -1 Then Exit;
      P2 := XTrans(Lin + 1, True);
      If P2 = -1 Then Exit;
      XPhWrB(I, V); XPhWrB(P2, V Shr 8);
      Exit;
    End;
    XLWrB(Lin, V); XLWrB(Lin + 1, V Shr 8);
    Exit;
  End;
  If XPG Then
  Begin
    I := (Lin Shr 12) And (XTLBN - 1);
    If XTlbTag[I] = ((Lin Shr 12) And $FFFFF) Then
    Begin
      H := XTlbFl[I];
      If ((XCpl = 3) And Not XSysAcc And ((H And 2) <> 0)) Or (((XCpl <> 3) Or XSysAcc) And ((H And 4) <> 0)) Then
      Begin
        H := XTlbHost[I];
        If H <> 0 Then
        Begin
          PXW(H + (Lin And $FFF))^ := V;
          Exit;
        End;
      End;
    End;
    I := XTrans(Lin, True);
    If I = -1 Then Exit;
    XPhWrB(I, V); XPhWrB(I + 1, V Shr 8);
    Exit;
  End;
  Lin := Lin And XA20;
  If (Lin >= 0) And (Lin < XMemSize - 1) And (Not XVgaTrap Or (Lin < $9FFFF) Or (Lin >= $B0000)) Then PXW(XMem + Lin)^ := V
  Else Begin XPhWrB(Lin, V); XPhWrB(Lin + 1, V Shr 8); End;
End;

Function XLRdL(Lin : LongInt) : LongInt;
Var I, H : LongInt;
Begin
  If (Lin And $FFF) > $FFC Then
  Begin
    I := XLRdW(Lin);
    If XExc >= 0 Then Begin XLRdL := 0; Exit; End;
    XLRdL := I Or (XLRdW(Lin + 2) Shl 16);
    Exit;
  End;
  If XPG Then
  Begin
    I := (Lin Shr 12) And (XTLBN - 1);
    If (XTlbTag[I] = ((Lin Shr 12) And $FFFFF)) And ((XCpl <> 3) Or XSysAcc Or ((XTlbFl[I] And 1) <> 0)) Then
    Begin
      H := XTlbHost[I];
      If H <> 0 Then
      Begin
        XLRdL := PXL(H + (Lin And $FFF))^;
        Exit;
      End;
    End;
    I := XTrans(Lin, False);
    If I = -1 Then Begin XLRdL := 0; Exit; End;
    XLRdL := XPhRdL(I);
    Exit;
  End;
  Lin := Lin And XA20;
  If (Lin >= 0) And (Lin < XMemSize - 3) And (Not XVgaTrap Or (Lin < $9FFFD) Or (Lin >= $B0000)) Then XLRdL := PXL(XMem + Lin)^
  Else XLRdL := XPhRdL(Lin);
End;

Procedure XLWrL(Lin, V : LongInt);
Var I, H, P2 : LongInt;
Begin
  If (Lin And $FFF) > $FFC Then
  Begin
    If XPG Then
    Begin
      I := XTrans(Lin, True);
      If I = -1 Then Exit;
      P2 := XTrans(Lin + 3, True);
      If P2 = -1 Then Exit;
      { octets de la premiere page, puis de la seconde }
      H := 0;
      While H < 4 Do
      Begin
        If ((Lin + H) And $FFF) >= (Lin And $FFF) Then XPhWrB(I + H, V Shr (H * 8))
        Else XPhWrB((P2 And LongInt($FFFFF000)) + ((Lin + H) And $FFF), V Shr (H * 8));
        Inc(H);
      End;
      Exit;
    End;
    XLWrW(Lin, V); XLWrW(Lin + 2, V Shr 16);
    Exit;
  End;
  If XPG Then
  Begin
    I := (Lin Shr 12) And (XTLBN - 1);
    If XTlbTag[I] = ((Lin Shr 12) And $FFFFF) Then
    Begin
      H := XTlbFl[I];
      If ((XCpl = 3) And Not XSysAcc And ((H And 2) <> 0)) Or (((XCpl <> 3) Or XSysAcc) And ((H And 4) <> 0)) Then
      Begin
        H := XTlbHost[I];
        If H <> 0 Then
        Begin
          PXL(H + (Lin And $FFF))^ := V;
          Exit;
        End;
      End;
    End;
    I := XTrans(Lin, True);
    If I = -1 Then Exit;
    XPhWrL(I, V);
    Exit;
  End;
  Lin := Lin And XA20;
  If (Lin >= 0) And (Lin < XMemSize - 3) And (Not XVgaTrap Or (Lin < $9FFFD) Or (Lin >= $B0000)) Then PXL(XMem + Lin)^ := V
  Else XPhWrL(Lin, V);
End;

{ verification d'ecriture (instructions a plusieurs ecritures) }
Function XLWrOk(Lin, N : LongInt) : Boolean;
Begin
  XLWrOk := True;
  If Not XPG Then Exit;
  If XTrans(Lin, True) = -1 Then Begin XLWrOk := False; Exit; End;
  If ((Lin + N - 1) Xor Lin) And LongInt($FFFFF000) <> 0 Then
    If XTrans(Lin + N - 1, True) = -1 Then XLWrOk := False;
End;

{ --- acces par segment (sans controle des limites) --- }
Function XRdB(S, O : LongInt) : LongInt;
Begin
  XRdB := XLRdB(XBase[S] + O);
End;

Function XRdW(S, O : LongInt) : LongInt;
Begin
  XRdW := XLRdW(XBase[S] + O);
End;

Function XRdL(S, O : LongInt) : LongInt;
Begin
  XRdL := XLRdL(XBase[S] + O);
End;

Procedure XWrB(S, O, V : LongInt);
Begin
  XLWrB(XBase[S] + O, V);
End;

Procedure XWrW(S, O, V : LongInt);
Begin
  XLWrW(XBase[S] + O, V);
End;

Procedure XWrL(S, O, V : LongInt);
Begin
  XLWrL(XBase[S] + O, V);
End;

{ lecture de taille Sz (1, 2, 4) }
Function XRdSz(S, O, Sz : LongInt) : LongInt;
Begin
  If Sz = 4 Then XRdSz := XLRdL(XBase[S] + O)
  Else If Sz = 2 Then XRdSz := XLRdW(XBase[S] + O)
  Else XRdSz := XLRdB(XBase[S] + O);
End;

Procedure XWrSz(S, O, Sz, V : LongInt);
Begin
  If Sz = 4 Then XLWrL(XBase[S] + O, V)
  Else If Sz = 2 Then XLWrW(XBase[S] + O, V)
  Else XLWrB(XBase[S] + O, V);
End;

{ --- registres de 8 et 16 bits --- }
Function XGetR8(N : LongInt) : LongInt;
Begin
  If N < 4 Then XGetR8 := XR[N] And $FF Else XGetR8 := (XR[N - 4] Shr 8) And $FF;
End;

Procedure XSetR8(N, V : LongInt);
Begin
  If N < 4 Then XR[N] := (XR[N] And LongInt($FFFFFF00)) Or (V And $FF)
  Else XR[N - 4] := (XR[N - 4] And LongInt($FFFF00FF)) Or ((V And $FF) Shl 8);
End;

Function XGetReg(N, Sz : LongInt) : LongInt;
Begin
  If Sz = 4 Then XGetReg := XR[N]
  Else If Sz = 2 Then XGetReg := XR[N] And $FFFF
  Else If N < 4 Then XGetReg := XR[N] And $FF
  Else XGetReg := (XR[N - 4] Shr 8) And $FF;
End;

Procedure XSetReg(N, Sz, V : LongInt);
Begin
  If Sz = 4 Then XR[N] := V
  Else If Sz = 2 Then XR[N] := (XR[N] And LongInt($FFFF0000)) Or (V And $FFFF)
  Else XSetR8(N, V);
End;

Function XMask(Sz : LongInt) : LongInt;
Begin
  If Sz = 4 Then XMask := -1 Else If Sz = 2 Then XMask := $FFFF Else XMask := $FF;
End;

Function XSign(Sz : LongInt) : LongInt;
Begin
  If Sz = 4 Then XSign := LongInt($80000000) Else If Sz = 2 Then XSign := $8000 Else XSign := $80;
End;

{ extension de signe d'une valeur de Sz octets }
Function XSx(V, Sz : LongInt) : LongInt;
Begin
  If Sz = 1 Then
  Begin
    V := V And $FF;
    If V >= $80 Then V := V - $100;
  End
  Else If Sz = 2 Then
  Begin
    V := V And $FFFF;
    If V >= $8000 Then V := V - $10000;
  End;
  XSx := V;
End;

{ comparaison non signee de 32 bits : A < B }
Function XULt(A, B : LongInt) : Boolean;
Begin
  XULt := (A Xor LongInt($80000000)) < (B Xor LongInt($80000000));
End;
{ ---- TOOLS/X86/x1_alu.pas ---- }
{ ==================================================================== }
{ Emulateur x86 - x1 : drapeaux (calcul differe) et operations          }
{ ==================================================================== }
{ Les drapeaux arithmetiques (CF PF AF ZF SF OF) ne sont calcules qu'a
  la demande : la derniere operation garde son genre (XLOp), ses
  operandes, son resultat et sa taille. XFlags rend EFLAGS complet. }

Const
  LZ_NONE = 0; LZ_ADD = 1; LZ_ADC = 2; LZ_SUB = 3; LZ_SBB = 4; LZ_LOG = 5;
  LZ_INC = 6; LZ_DEC = 7; LZ_SHL = 8; LZ_SHR = 9; LZ_SAR = 10;

Var
  XLOp, XLRes, XLDst, XLSrc, XLSz, XLCin : LongInt;

Procedure XParityInit;
Var K, B, N : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    N := 0;
    For B := 0 To 7 Do If (K Shr B) And 1 <> 0 Then Inc(N);
    If (N And 1) = 0 Then XParity[K] := FL_PF Else XParity[K] := 0;
  End;
End;

{ drapeaux arithmetiques de la derniere operation -> XFl }
Procedure XFlagsSync;
Var F, M, S, R, D, Sr : LongInt;
Begin
  If XLOp = LZ_NONE Then Exit;
  M := XMask(XLSz); S := XSign(XLSz);
  R := XLRes And M; D := XLDst And M; Sr := XLSrc And M;
  F := XParity[R And $FF];
  If R = 0 Then F := F Or FL_ZF;
  If (R And S) <> 0 Then F := F Or FL_SF;
  Case XLOp Of
    LZ_ADD, LZ_ADC :
      Begin
        If XULt(R, D) Or ((XLOp = LZ_ADC) And (XLCin <> 0) And (R = D)) Then F := F Or FL_CF;
        If ((D Xor R) And (Sr Xor R) And S) <> 0 Then F := F Or FL_OF;
        F := F Or ((D Xor Sr Xor R) And FL_AF);
      End;
    LZ_SUB, LZ_SBB :
      Begin
        If XULt(D, Sr) Or ((XLOp = LZ_SBB) And (XLCin <> 0) And (D = Sr)) Then F := F Or FL_CF;
        If ((D Xor Sr) And (D Xor R) And S) <> 0 Then F := F Or FL_OF;
        F := F Or ((D Xor Sr Xor R) And FL_AF);
      End;
    LZ_LOG : ;
    LZ_INC :
      Begin
        F := F Or XLCin;
        If R = S Then F := F Or FL_OF;
        F := F Or ((D Xor 1 Xor R) And FL_AF);
      End;
    LZ_DEC :
      Begin
        F := F Or XLCin;
        If R = S - 1 Then F := F Or FL_OF;
        F := F Or ((D Xor 1 Xor R) And FL_AF);
      End;
    LZ_SHL :
      Begin
        F := F Or XLCin;
        If (((R And S) <> 0) Xor (XLCin <> 0)) Then F := F Or FL_OF;
      End;
    LZ_SHR :
      Begin
        F := F Or XLCin;
        If (D And S) <> 0 Then F := F Or FL_OF;
      End;
    LZ_SAR : F := F Or XLCin;
  End;
  XFl := (XFl And Not FL_ARITH) Or F;
  XLOp := LZ_NONE;
End;

Function XFlags : LongInt;
Begin
  XFlagsSync;
  XFlags := XFl;
End;

Function XCF : LongInt;
Begin
  If XLOp <> LZ_NONE Then XFlagsSync;
  XCF := XFl And 1;
End;

{ condition cc (0 O, 1 NO, 2 B, 3 AE, 4 E, 5 NE, 6 BE, 7 A, 8 S, 9 NS,
  A P, B NP, C L, D GE, E LE, F G) }
Function XCond(C : LongInt) : Boolean;
Var F, M, R : LongInt; B : Boolean;
Begin
  { E / NE apres une operation : sans tout recalculer }
  If (XLOp <> LZ_NONE) And ((C = 4) Or (C = 5)) Then
  Begin
    M := XMask(XLSz);
    R := XLRes And M;
    If C = 4 Then XCond := R = 0 Else XCond := R <> 0;
    Exit;
  End;
  If (XLOp = LZ_SUB) And ((C = 2) Or (C = 3)) Then
  Begin
    M := XMask(XLSz);
    B := XULt(XLDst And M, XLSrc And M);
    If C = 2 Then XCond := B Else XCond := Not B;
    Exit;
  End;
  XFlagsSync;
  F := XFl;
  Case C Shr 1 Of
    0 : B := (F And FL_OF) <> 0;
    1 : B := (F And FL_CF) <> 0;
    2 : B := (F And FL_ZF) <> 0;
    3 : B := (F And (FL_CF Or FL_ZF)) <> 0;
    4 : B := (F And FL_SF) <> 0;
    5 : B := (F And FL_PF) <> 0;
    6 : B := ((F And FL_SF) <> 0) <> ((F And FL_OF) <> 0);
  Else
    B := ((F And FL_ZF) <> 0) Or (((F And FL_SF) <> 0) <> ((F And FL_OF) <> 0));
  End;
  If (C And 1) <> 0 Then B := Not B;
  XCond := B;
End;

{ operation du groupe 1 : 0 ADD, 1 OR, 2 ADC, 3 SBB, 4 AND, 5 SUB, 6 XOR,
  7 CMP ; rend le resultat (masque) }
Function XAlu(Op, D, S, Sz : LongInt) : LongInt;
Var R, C, M : LongInt;
Begin
  M := XMask(Sz);
  D := D And M; S := S And M;
  Case Op Of
    0 : Begin R := D + S; XLOp := LZ_ADD; End;
    1 : Begin R := D Or S; XLOp := LZ_LOG; End;
    2 : Begin C := XCF; R := D + S + C; XLOp := LZ_ADC; XLCin := C; End;
    3 : Begin C := XCF; R := D - S - C; XLOp := LZ_SBB; XLCin := C; End;
    4 : Begin R := D And S; XLOp := LZ_LOG; End;
    6 : Begin R := D Xor S; XLOp := LZ_LOG; End;
  Else
    Begin R := D - S; XLOp := LZ_SUB; End;
  End;
  R := R And M;
  XLRes := R; XLDst := D; XLSrc := S; XLSz := Sz;
  XAlu := R;
End;

Function XInc(D, Sz : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := XCF;
  D := D And XMask(Sz);
  XLDst := D; XLSrc := 1; XLRes := (D + 1) And XMask(Sz); XLSz := Sz; XLCin := C; XLOp := LZ_INC;
  XInc := XLRes;
End;

Function XDec(D, Sz : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := XCF;
  D := D And XMask(Sz);
  XLDst := D; XLSrc := 1; XLRes := (D - 1) And XMask(Sz); XLSz := Sz; XLCin := C; XLOp := LZ_DEC;
  XDec := XLRes;
End;

Function XNeg(D, Sz : LongInt) : LongInt;
Begin
  XNeg := XAlu(5, 0, D, Sz);
End;

{ drapeaux d'un resultat logique (TEST, etc.) }
Procedure XLogic(R, Sz : LongInt);
Begin
  XLRes := R And XMask(Sz); XLDst := 0; XLSrc := 0; XLSz := Sz; XLOp := LZ_LOG;
End;

{ fixe CF et OF (et garde les autres drapeaux) }
Procedure XSetCO(Cf, Of_ : Boolean);
Begin
  XFlagsSync;
  XFl := XFl And Not (FL_CF Or FL_OF);
  If Cf Then XFl := XFl Or FL_CF;
  If Of_ Then XFl := XFl Or FL_OF;
End;

{ groupe 2 : 0 ROL, 1 ROR, 2 RCL, 3 RCR, 4 SHL, 5 SHR, 6 SAL, 7 SAR }
Function XShift(Op, D, Cnt, Sz : LongInt) : LongInt;
Var M, S, Bits, R, C, K, Of_ : LongInt;
Begin
  M := XMask(Sz); S := XSign(Sz); Bits := Sz * 8;
  D := D And M;
  Cnt := Cnt And $1F;
  If Cnt = 0 Then
  Begin
    XShift := D;
    Exit;
  End;
  R := D;
  Case Op Of
    0 : Begin
          K := Cnt Mod Bits;
          If K <> 0 Then R := ((D Shl K) Or (D Shr (Bits - K))) And M;
          If Sz < 4 Then R := ((D Shl K) Or (D Shr (Bits - K))) And M;
          C := R And 1;
          XSetCO(C <> 0, (((R And S) <> 0) Xor (C <> 0)));
        End;
    1 : Begin
          K := Cnt Mod Bits;
          If K <> 0 Then R := ((D Shr K) Or (D Shl (Bits - K))) And M;
          C := Ord((R And S) <> 0);
          XSetCO(C <> 0, ((R And S) <> 0) Xor ((R And (S Shr 1)) <> 0));
        End;
    2 : Begin
          C := XCF;
          If Sz = 1 Then Cnt := Cnt Mod 9 Else If Sz = 2 Then Cnt := Cnt Mod 17;
          For K := 1 To Cnt Do
          Begin
            Of_ := Ord((R And S) <> 0);
            R := ((R Shl 1) Or C) And M;
            C := Of_;
          End;
          XSetCO(C <> 0, ((R And S) <> 0) Xor (C <> 0));
        End;
    3 : Begin
          C := XCF;
          If Sz = 1 Then Cnt := Cnt Mod 9 Else If Sz = 2 Then Cnt := Cnt Mod 17;
          Of_ := Ord(((R And S) <> 0) Xor (C <> 0));
          For K := 1 To Cnt Do
          Begin
            Of_ := R And 1;
            R := ((R Shr 1) And (M Shr 1));
            If C <> 0 Then R := R Or S;
            C := Of_;
          End;
          XSetCO(C <> 0, ((R And S) <> 0) Xor ((R And (S Shr 1)) <> 0));
        End;
    4, 6 :
        Begin
          If Cnt <= Bits Then C := Ord((D Shl (Cnt - 1)) And S <> 0) Else C := 0;
          If Cnt >= 32 Then R := 0 Else R := (D Shl Cnt) And M;
          XLRes := R; XLDst := D; XLSrc := Cnt; XLSz := Sz; XLCin := C; XLOp := LZ_SHL;
        End;
    5 : Begin
          If Cnt <= Bits Then C := (D Shr (Cnt - 1)) And 1 Else C := 0;
          If Cnt >= 32 Then R := 0 Else R := (D Shr Cnt) And M;
          XLRes := R; XLDst := D; XLSrc := Cnt; XLSz := Sz; XLCin := C; XLOp := LZ_SHR;
        End;
  Else
    Begin
      R := XSx(D, Sz);
      If Cnt >= Bits Then
      Begin
        If R < 0 Then Begin R := -1; C := 1; End Else Begin R := 0; C := 0; End;
      End
      Else
      Begin
        C := (R Shr (Cnt - 1)) And 1;
        If Cnt - 1 >= 31 Then C := Ord(R < 0);
        For K := 1 To Cnt Do
          If R < 0 Then R := (R Shr 1) Or LongInt($80000000) Else R := R Shr 1;
      End;
      R := R And M;
      XLRes := R; XLDst := D; XLSrc := Cnt; XLSz := Sz; XLCin := C; XLOp := LZ_SAR;
    End;
  End;
  XShift := R;
End;

{ decalages doubles SHLD / SHRD (16 bits : rotation de la paire de 32
  bits, comme le processeur quand le compte depasse 16) }
Function XShd(Left : Boolean; D, S, Cnt, Sz : LongInt) : LongInt;
Var R, C, K, M, Sg, T : LongInt;
Begin
  Cnt := Cnt And $1F;
  M := XMask(Sz); Sg := XSign(Sz);
  D := D And M; S := S And M;
  If Cnt = 0 Then Begin XShd := D; Exit; End;
  If Sz = 2 Then
  Begin
    If Left Then
    Begin
      T := (D Shl 16) Or S;
      C := (T Shr (32 - Cnt)) And 1;
      R := (T Shl Cnt) Or ((T Shr (32 - Cnt)) And ((1 Shl Cnt) - 1));
      R := (R Shr 16) And $FFFF;
    End
    Else
    Begin
      T := (S Shl 16) Or D;
      C := (T Shr (Cnt - 1)) And 1;
      R := ((T Shr Cnt) And ($7FFFFFFF Shr (Cnt - 1))) Or (T Shl (32 - Cnt));
      R := R And $FFFF;
    End;
  End
  Else
  Begin
    R := D; C := 0;
    For K := 1 To Cnt Do
    Begin
      If Left Then
      Begin
        C := Ord((R And Sg) <> 0);
        R := (R Shl 1) Or Ord((S And Sg) <> 0);
        S := S Shl 1;
      End
      Else
      Begin
        C := R And 1;
        R := (R Shr 1) And $7FFFFFFF;
        If (S And 1) <> 0 Then R := R Or Sg;
        S := (S Shr 1) And $7FFFFFFF;
      End;
    End;
  End;
  XLogic(R, Sz);
  XFlagsSync;
  XFl := XFl And Not (FL_CF Or FL_OF);
  If C <> 0 Then XFl := XFl Or FL_CF;
  If ((R Xor D) And Sg) <> 0 Then XFl := XFl Or FL_OF;
  XShd := R;
End;

{ --- multiplication et division de 64 bits sans entier de 64 bits --- }
Var
  XHi, XLo : LongInt;

{ XHi:XLo := A * B (non signes) }
Procedure XUMul(A, B : LongInt);
Var A0, A1, B0, B1, P00, P01, P10, P11, T : LongInt;
Begin
  A0 := A And $FFFF; A1 := (A Shr 16) And $FFFF;
  B0 := B And $FFFF; B1 := (B Shr 16) And $FFFF;
  P00 := A0 * B0; P01 := A0 * B1; P10 := A1 * B0; P11 := A1 * B1;
  T := ((P00 Shr 16) And $FFFF) + (P01 And $FFFF) + (P10 And $FFFF);
  XLo := (P00 And $FFFF) Or (T Shl 16);
  T := ((T Shr 16) And $FFFF) + ((P01 Shr 16) And $FFFF) + ((P10 Shr 16) And $FFFF) + (P11 And $FFFF);
  XHi := (T And $FFFF) Or ((((T Shr 16) And $FFFF) + ((P11 Shr 16) And $FFFF)) Shl 16);
End;

{ XHi:XLo := A * B (signes) }
Procedure XSMul(A, B : LongInt);
Var Neg : Boolean;
Begin
  Neg := (A < 0) <> (B < 0);
  If A < 0 Then A := -A;
  If B < 0 Then B := -B;
  XUMul(A, B);
  If Neg Then
  Begin
    XLo := Not XLo; XHi := Not XHi;
    XLo := XLo + 1;
    If XLo = 0 Then XHi := XHi + 1;
  End;
End;

{ XLo := quotient, XHi := reste de (Hi:Lo) / D non signes ; faux si
  division par zero ou quotient de plus de 32 bits }
Function XUDiv(Hi, Lo, D : LongInt) : Boolean;
Var Q, R, K, Cy : LongInt;
Begin
  XUDiv := False;
  If D = 0 Then Exit;
  If Not XULt(Hi, D) Then Exit;
  If (Hi = 0) And (Lo >= 0) And (D > 0) Then
  Begin
    XLo := Lo Div D; XHi := Lo Mod D;
    XUDiv := True;
    Exit;
  End;
  R := Hi; Q := 0;
  For K := 31 DownTo 0 Do
  Begin
    Cy := R And LongInt($80000000);
    R := (R Shl 1) Or ((Lo Shr K) And 1);
    Q := Q Shl 1;
    If (Cy <> 0) Or Not XULt(R, D) Then
    Begin
      R := R - D;
      Q := Q Or 1;
    End;
  End;
  XLo := Q; XHi := R;
  XUDiv := True;
End;

{ division signee de (Hi:Lo) par D }
Function XSDiv(Hi, Lo, D : LongInt) : Boolean;
Var NegN, NegD : Boolean;
Begin
  XSDiv := False;
  If D = 0 Then Exit;
  NegN := Hi < 0; NegD := D < 0;
  If NegN Then
  Begin
    Lo := Not Lo; Hi := Not Hi; Lo := Lo + 1;
    If Lo = 0 Then Hi := Hi + 1;
  End;
  If NegD Then D := -D;
  If Not XUDiv(Hi, Lo, D) Then Exit;
  { quotient dans les bornes signees }
  If NegN <> NegD Then
  Begin
    If XULt(LongInt($80000000), XLo) Then Exit;
    XLo := -XLo;
  End
  Else If XLo < 0 Then Exit;
  If NegN Then XHi := -XHi;
  XSDiv := True;
End;
{ ---- TOOLS/X86/x3_prot.pas ---- }
{ ==================================================================== }
{ Emulateur x86 - x3 : pile, segments, interruptions, mode protege      }
{ ==================================================================== }

Var
  XShadow : Boolean;                { pas d'interruption apres MOV SS / STI }
  XNested : LongInt;                { exceptions imbriquees (#DF, triple faute) }

{ --- pile --- }
Procedure XPush(V, Sz : LongInt);
Var Sp : LongInt;
Begin
  If XSs32 Then
  Begin
    Sp := XR[XSP] - Sz;
    If Sz = 4 Then XLWrL(XBase[XSS] + Sp, V) Else XLWrW(XBase[XSS] + Sp, V);
    If XExc < 0 Then XR[XSP] := Sp;
  End
  Else
  Begin
    Sp := (XR[XSP] - Sz) And $FFFF;
    If Sz = 4 Then XLWrL(XBase[XSS] + Sp, V) Else XLWrW(XBase[XSS] + Sp, V);
    If XExc < 0 Then XR[XSP] := (XR[XSP] And LongInt($FFFF0000)) Or Sp;
  End;
End;

Function XPop(Sz : LongInt) : LongInt;
Var V : LongInt;
Begin
  If XSs32 Then
  Begin
    If Sz = 4 Then V := XLRdL(XBase[XSS] + XR[XSP]) Else V := XLRdW(XBase[XSS] + XR[XSP]);
    If XExc < 0 Then XR[XSP] := XR[XSP] + Sz;
  End
  Else
  Begin
    If Sz = 4 Then V := XLRdL(XBase[XSS] + (XR[XSP] And $FFFF)) Else V := XLRdW(XBase[XSS] + (XR[XSP] And $FFFF));
    If XExc < 0 Then XR[XSP] := (XR[XSP] And LongInt($FFFF0000)) Or ((XR[XSP] + Sz) And $FFFF);
  End;
  XPop := V;
End;

{ lecture de la pile sans la depiler (decalage D) }
Function XPeek(D, Sz : LongInt) : LongInt;
Var A : LongInt;
Begin
  If XSs32 Then A := XR[XSP] + D Else A := (XR[XSP] + D) And $FFFF;
  If Sz = 4 Then XPeek := XLRdL(XBase[XSS] + A) Else XPeek := XLRdW(XBase[XSS] + A);
End;

{ --- descripteurs --- }
Var
  XDLo, XDHi : LongInt;             { dernier descripteur lu }

{ lit le descripteur du selecteur (GDT ou LDT) ; faux s'il est hors de
  la table }
Function XDescRead(Sel : LongInt) : Boolean;
Var B, L, I : LongInt;
Begin
  XDescRead := False;
  I := Sel And $FFF8;
  If (Sel And 4) <> 0 Then Begin B := XLdtBase; L := XLdtLim; End
  Else Begin B := XGdtBase; L := XGdtLim; End;
  If I + 7 > L Then Exit;
  XSysAcc := True;
  XDLo := XLRdL(B + I);
  XDHi := XLRdL(B + I + 4);
  XSysAcc := False;
  If XExc >= 0 Then Exit;
  XDescRead := True;
End;

Procedure XDescWriteHi(Sel, Hi : LongInt);
Var B : LongInt;
Begin
  If (Sel And 4) <> 0 Then B := XLdtBase Else B := XGdtBase;
  XSysAcc := True;
  XLWrL(B + (Sel And $FFF8) + 4, Hi);
  XSysAcc := False;
End;

Function XDBase(Lo, Hi : LongInt) : LongInt;
Begin
  XDBase := ((Lo Shr 16) And $FFFF) Or ((Hi And $FF) Shl 16) Or (Hi And LongInt($FF000000));
End;

Function XDLimit(Lo, Hi : LongInt) : LongInt;
Var L : LongInt;
Begin
  L := (Lo And $FFFF) Or (Hi And $F0000);
  If (Hi And $800000) <> 0 Then L := (L Shl 12) Or $FFF;
  XDLimit := L;
End;

Function XDAtt(Hi : LongInt) : LongInt;
Begin
  XDAtt := ((Hi Shr 8) And $FF) Or ((Hi Shr 12) And $F00);
End;

Procedure XSetSeg(S, Sel, Lo, Hi : LongInt);
Begin
  XSel[S] := Sel And $FFFF;
  XBase[S] := XDBase(Lo, Hi);
  XLim[S] := XDLimit(Lo, Hi);
  XAtt[S] := XDAtt(Hi);
  If (S = XCS) Or (S = XSS) Then XModes;
End;

{ segment en mode reel / V86 }
Procedure XSetReal(S, Sel : LongInt);
Begin
  XSel[S] := Sel And $FFFF;
  XBase[S] := (Sel And $FFFF) Shl 4;
  If XV86 Then
  Begin
    XLim[S] := $FFFF;
    If S = XCS Then XAtt[S] := $FB Else XAtt[S] := $F3;
  End;
  If (S = XCS) Or (S = XSS) Then XModes;
End;

{ chargement d'un registre de segment de donnees ou de pile (MOV, POP,
  LDS...) ; faux si une faute est posee }
Function XLoadSeg(S, Sel : LongInt) : Boolean;
Var Dpl, Rpl, Ty : LongInt;
Begin
  XLoadSeg := False;
  Sel := Sel And $FFFF;
  If Not XPM Or XV86 Then
  Begin
    XSetReal(S, Sel);
    XLoadSeg := True;
    Exit;
  End;
  If (Sel And $FFFC) = 0 Then
  Begin
    If S = XSS Then Begin XFault(13, 0); Exit; End;
    XSel[S] := Sel; XBase[S] := 0; XLim[S] := 0; XAtt[S] := 0;
    XLoadSeg := True;
    Exit;
  End;
  If Not XDescRead(Sel) Then
  Begin
    XFault(13, Sel And $FFFC);
    Exit;
  End;
  Ty := (XDHi Shr 8) And $1F;
  Dpl := (XDHi Shr 13) And 3; Rpl := Sel And 3;
  If S = XSS Then
  Begin
    { donnees inscriptibles, RPL = DPL = CPL }
    If ((Ty And $1A) <> $12) Or (Rpl <> XCpl) Or (Dpl <> XCpl) Then
    Begin
      XFault(13, Sel And $FFFC);
      Exit;
    End;
    If (XDHi And $8000) = 0 Then Begin XFault(12, Sel And $FFFC); Exit; End;
  End
  Else
  Begin
    { donnees, ou code lisible }
    If ((Ty And $10) = 0) Or ((Ty And $1A) = $18) Then
    Begin
      XFault(13, Sel And $FFFC);
      Exit;
    End;
    { donnees ou code non conforme : DPL >= CPL et RPL }
    If ((Ty And $1C) <> $1C) And ((Dpl < XCpl) Or (Dpl < Rpl)) Then
    Begin
      XFault(13, Sel And $FFFC);
      Exit;
    End;
    If (XDHi And $8000) = 0 Then Begin XFault(11, Sel And $FFFC); Exit; End;
  End;
  { bit A (accede) }
  If (XDHi And $100) = 0 Then
  Begin
    XDHi := XDHi Or $100;
    XDescWriteHi(Sel, XDHi);
  End;
  XSetSeg(S, Sel, XDLo, XDHi);
  XLoadSeg := XExc < 0;
End;

{ CS charge pour un transfert (descripteur deja lu dans XDLo/XDHi) }
Procedure XSetCS(Sel, NewCpl : LongInt);
Begin
  If (XDHi And $100) = 0 Then
  Begin
    XDHi := XDHi Or $100;
    XDescWriteHi(Sel, XDHi);
  End;
  XSetSeg(XCS, (Sel And $FFFC) Or NewCpl, XDLo, XDHi);
  XCpl := NewCpl;
  XModes;
End;

{ segments de donnees inaccessibles au nouveau CPL : nuls }
Procedure XNullOuter;
Var S, Dpl, Ty : LongInt;
Begin
  For S := 0 To 5 Do
    If (S <> XCS) And (S <> XSS) Then
    Begin
      Ty := XAtt[S] And $1F;
      Dpl := (XAtt[S] Shr 5) And 3;
      If ((XSel[S] And $FFFC) <> 0) And (((Ty And $18) = $10) Or ((Ty And $1C) = $18)) And (Dpl < XCpl) Then
      Begin
        XSel[S] := 0; XBase[S] := 0; XLim[S] := 0; XAtt[S] := 0;
      End;
    End;
End;

{ pile du niveau Dpl dans la TSS courante }
Procedure XTssStack(Dpl : LongInt; Var Ss, Esp : LongInt);
Begin
  XSysAcc := True;
  If (XTrAtt And 8) <> 0 Then
  Begin
    Esp := XLRdL(XTrBase + 4 + Dpl * 8);
    Ss := XLRdW(XTrBase + 8 + Dpl * 8);
  End
  Else
  Begin
    Esp := XLRdW(XTrBase + 2 + Dpl * 4);
    Ss := XLRdW(XTrBase + 4 + Dpl * 4);
  End;
  XSysAcc := False;
End;

{ charge SS pour un changement de niveau (pile de la TSS ou de l'IRET) }
Function XLoadSSFor(Sel, Cpl : LongInt) : Boolean;
Var Ty, Dpl : LongInt;
Begin
  XLoadSSFor := False;
  If (Sel And $FFFC) = 0 Then Begin XFault(10, 0); Exit; End;
  If Not XDescRead(Sel) Then Begin XFault(10, Sel And $FFFC); Exit; End;
  Ty := (XDHi Shr 8) And $1F;
  Dpl := (XDHi Shr 13) And 3;
  If ((Ty And $1A) <> $12) Or (Dpl <> Cpl) Or ((Sel And 3) <> Cpl) Then
  Begin
    XFault(10, Sel And $FFFC);
    Exit;
  End;
  If (XDHi And $8000) = 0 Then Begin XFault(12, Sel And $FFFC); Exit; End;
  If (XDHi And $100) = 0 Then
  Begin
    XDHi := XDHi Or $100;
    XDescWriteHi(Sel, XDHi);
  End;
  XSetSeg(XSS, Sel, XDLo, XDHi);
  XLoadSSFor := True;
End;

{ --- changement de tache (TSS de 32 bits ; 16 bits : registres de base) --- }
Function XTaskSwitch(Sel, Kind : LongInt) : Boolean;
{ Kind : 0 JMP, 1 CALL / interruption, 2 IRET }
Var Lo, Hi, NB, NL, OB, Ty, Ft, K, NCs, NSs, NEip, NFl, Ldt, Cr3, Sg : LongInt; Is32 : Boolean;
    Segs : Array[0..5] Of LongInt;
Begin
  XTaskSwitch := False;
  If Not XDescRead(Sel) Then Begin XFault(13, Sel And $FFFC); Exit; End;
  Lo := XDLo; Hi := XDHi;
  Ty := (Hi Shr 8) And $1F;
  If (Ty <> 1) And (Ty <> 3) And (Ty <> 9) And (Ty <> $B) Then Begin XFault(13, Sel And $FFFC); Exit; End;
  If (Hi And $8000) = 0 Then Begin XFault(11, Sel And $FFFC); Exit; End;
  NB := XDBase(Lo, Hi); NL := XDLimit(Lo, Hi);
  Is32 := (Ty And 8) <> 0;
  If (Is32 And (NL < $67)) Or (Not Is32 And (NL < $2B)) Then Begin XFault(10, Sel And $FFFC); Exit; End;
  XFlagsSync;
  Ft := XFl;
  If Kind = 2 Then Ft := Ft And Not FL_NT;
  { etat courant -> ancienne TSS }
  OB := XTrBase;
  XSysAcc := True;
  If (XTrAtt And 8) <> 0 Then
  Begin
    XLWrL(OB + $20, XIp); XLWrL(OB + $24, Ft);
    For K := 0 To 7 Do XLWrL(OB + $28 + K * 4, XR[K]);
    For K := 0 To 5 Do XLWrW(OB + $48 + K * 4, XSel[K]);
  End
  Else
  Begin
    XLWrW(OB + $0E, XIp); XLWrW(OB + $10, Ft);
    For K := 0 To 7 Do XLWrW(OB + $12 + K * 2, XR[K]);
    For K := 0 To 3 Do XLWrW(OB + $22 + K * 2, XSel[K]);
  End;
  XSysAcc := False;
  If XExc >= 0 Then Exit;
  { occupation : ancienne libre (JMP, IRET), nouvelle occupee }
  If (Kind = 0) Or (Kind = 2) Then
    If XDescRead(XTrSel) Then XDescWriteHi(XTrSel, XDHi And Not $200);
  If Kind = 1 Then
  Begin
    XSysAcc := True;
    XLWrW(NB, XTrSel);
    XSysAcc := False;
  End;
  If Kind <> 2 Then
  Begin
    Hi := Hi Or $200;
    XDescWriteHi(Sel, Hi);
  End;
  { nouvelle TSS -> etat }
  XSysAcc := True;
  If Is32 Then
  Begin
    Cr3 := XLRdL(NB + $1C);
    NEip := XLRdL(NB + $20); NFl := XLRdL(NB + $24);
    For K := 0 To 7 Do XR[K] := XLRdL(NB + $28 + K * 4);
    For K := 0 To 5 Do Segs[K] := XLRdW(NB + $48 + K * 4);
    Ldt := XLRdW(NB + $60);
  End
  Else
  Begin
    Cr3 := XCr3;
    NEip := XLRdW(NB + $0E); NFl := XLRdW(NB + $10) Or (XFl And LongInt($FFFF0000));
    For K := 0 To 7 Do XR[K] := (XR[K] And LongInt($FFFF0000)) Or XLRdW(NB + $12 + K * 2);
    For K := 0 To 3 Do Segs[K] := XLRdW(NB + $22 + K * 2);
    Segs[4] := 0; Segs[5] := 0;
    Ldt := XLRdW(NB + $2A);
  End;
  XSysAcc := False;
  If XExc >= 0 Then Exit;
  If Kind = 1 Then NFl := NFl Or FL_NT;
  XTrSel := Sel; XTrBase := NB; XTrLim := NL; XTrAtt := XDAtt(Hi);
  XCr0 := XCr0 Or 8;                            { TS }
  If Is32 And (Cr3 <> XCr3) And XPG Then
  Begin
    XCr3 := Cr3;
    XTlbFlush;
  End
  Else If Is32 Then XCr3 := Cr3;
  XLOp := 0;
  XFl := (NFl And $3F7FD7) Or 2;
  XIp := NEip;
  XModes;
  { LDT }
  If (Ldt And $FFFC) = 0 Then Begin XLdtSel := 0; XLdtBase := 0; XLdtLim := 0; End
  Else
  Begin
    If (Ldt And 4) <> 0 Then Begin XFault(10, Ldt And $FFFC); Exit; End;
    If Not XDescRead(Ldt) Or (((XDHi Shr 8) And $1F) <> 2) Then Begin XFault(10, Ldt And $FFFC); Exit; End;
    XLdtSel := Ldt; XLdtBase := XDBase(XDLo, XDHi); XLdtLim := XDLimit(XDLo, XDHi);
  End;
  { segments : V86 ou mode protege }
  If (XFl And FL_VM) <> 0 Then
  Begin
    XCpl := 3;
    XModes;
    For K := 0 To 5 Do XSetReal(K, Segs[K]);
  End
  Else
  Begin
    NCs := Segs[XCS];
    XCpl := NCs And 3;
    If Not XDescRead(NCs) Then Begin XFault(10, NCs And $FFFC); Exit; End;
    XSetSeg(XCS, NCs, XDLo, XDHi);
    NSs := Segs[XSS];
    If Not XLoadSSFor(NSs, XCpl) Then Exit;
    For K := 0 To 5 Do
      If (K <> XCS) And (K <> XSS) Then
      Begin
        Sg := Segs[K];
        If Not XLoadSeg(K, Sg) Then Exit;
      End;
  End;
  XModes;
  XTaskSwitch := True;
End;

{ --- livraison d'une interruption ou d'une exception ---
  Kind : 0 materielle (externe), 1 INT n / INT3 / INTO (logicielle),
  2 exception du processeur }
Function XDeliver(Vec, Kind, Err : LongInt; HasErr : Boolean) : Boolean;
Var Lo, Hi, Ty, Dpl, Sel, Ofs, NCpl, Ss, Esp, OSs, OEsp, Fl, Sz, Ext, CDpl : LongInt;
    FromV86, Gate32 : Boolean;
Begin
  XDeliver := False;
  XFlagsSync;
  If Not XPM Then
  Begin
    { mode reel : table des vecteurs }
    XPush(XFl And $FFFF, 2);
    XPush(XSel[XCS], 2);
    XPush(XIp And $FFFF, 2);
    If XExc >= 0 Then Exit;
    XFl := XFl And Not (FL_IF Or FL_TF Or FL_AC);
    Ofs := XLRdW(Vec * 4);
    Sel := XLRdW(Vec * 4 + 2);
    XSetReal(XCS, Sel);
    XIp := Ofs;
    XDeliver := True;
    Exit;
  End;
  If Kind = 0 Then Ext := 1 Else Ext := 0;
  If Vec * 8 + 7 > XIdtLim Then Begin XFault(13, Vec * 8 + 2 + Ext); Exit; End;
  XSysAcc := True;
  Lo := XLRdL(XIdtBase + Vec * 8);
  Hi := XLRdL(XIdtBase + Vec * 8 + 4);
  XSysAcc := False;
  If XExc >= 0 Then Exit;
  Ty := (Hi Shr 8) And $1F;
  Dpl := (Hi Shr 13) And 3;
  If (Ty <> 5) And (Ty <> 6) And (Ty <> 7) And (Ty <> $E) And (Ty <> $F) Then
  Begin
    XFault(13, Vec * 8 + 2 + Ext);
    Exit;
  End;
  { INT n : DPL de la porte >= CPL (V86 : IOPL deja verifie) }
  If (Kind = 1) And (Dpl < XCpl) Then Begin XFault(13, Vec * 8 + 2); Exit; End;
  If (Hi And $8000) = 0 Then Begin XFault(11, Vec * 8 + 2 + Ext); Exit; End;
  If Ty = 5 Then
  Begin
    { porte de tache }
    Sel := (Lo Shr 16) And $FFFF;
    If Not XTaskSwitch(Sel, 1) Then Exit;
    If HasErr Then
    Begin
      If XSs32 Then XPush(Err, 4) Else XPush(Err, 2);
    End;
    XDeliver := XExc < 0;
    Exit;
  End;
  Gate32 := (Ty And 8) <> 0;
  If Gate32 Then Sz := 4 Else Sz := 2;
  Sel := (Lo Shr 16) And $FFFF;
  Ofs := (Lo And $FFFF);
  If Gate32 Then Ofs := Ofs Or (Hi And LongInt($FFFF0000));
  If (Sel And $FFFC) = 0 Then Begin XFault(13, Ext); Exit; End;
  If Not XDescRead(Sel) Then Begin XFault(13, (Sel And $FFFC) + Ext); Exit; End;
  If ((XDHi Shr 11) And 3) <> 3 Then Begin XFault(13, (Sel And $FFFC) + Ext); Exit; End;  { pas du code }
  CDpl := (XDHi Shr 13) And 3;
  If CDpl > XCpl Then Begin XFault(13, (Sel And $FFFC) + Ext); Exit; End;
  If (XDHi And $8000) = 0 Then Begin XFault(11, (Sel And $FFFC) + Ext); Exit; End;
  FromV86 := XV86;
  Fl := XFl;
  If ((XDHi And $400) = 0) And (CDpl < XCpl) Then
  Begin
    { niveau plus privilegie : pile de la TSS }
    NCpl := CDpl;
    If FromV86 And (NCpl <> 0) Then Begin XFault(13, (Sel And $FFFC) + Ext); Exit; End;
    Lo := XDLo; Hi := XDHi;
    XTssStack(NCpl, Ss, Esp);
    If XExc >= 0 Then Exit;
    OSs := XSel[XSS]; OEsp := XR[XSP];
    If FromV86 Then
    Begin
      XFl := XFl And Not FL_VM;
      XModes;
    End;
    XCpl := NCpl;
    If Not XLoadSSFor(Ss, NCpl) Then Exit;
    XR[XSP] := Esp;
    XModes;
    If FromV86 Then
    Begin
      XPush(XSel[XGS], Sz); XPush(XSel[XFS], Sz); XPush(XSel[XDS], Sz); XPush(XSel[XES], Sz);
    End;
    XPush(OSs, Sz); XPush(OEsp, Sz);
    XPush(Fl, Sz); XPush(XSel[XCS], Sz); XPush(XIp, Sz);
    If HasErr Then XPush(Err, Sz);
    If XExc >= 0 Then Exit;
    XDLo := Lo; XDHi := Hi;
    XSetCS(Sel, NCpl);
    If FromV86 Then
      For Ty := 0 To 5 Do
        If (Ty <> XCS) And (Ty <> XSS) Then
        Begin
          XSel[Ty] := 0; XBase[Ty] := 0; XLim[Ty] := 0; XAtt[Ty] := 0;
        End;
  End
  Else
  Begin
    If FromV86 Then Begin XFault(13, (Sel And $FFFC) + Ext); Exit; End;
    Lo := XDLo; Hi := XDHi;
    XPush(Fl, Sz); XPush(XSel[XCS], Sz); XPush(XIp, Sz);
    If HasErr Then XPush(Err, Sz);
    If XExc >= 0 Then Exit;
    XDLo := Lo; XDHi := Hi;
    XSetCS(Sel, XCpl);
  End;
  XIp := Ofs;
  If Not Gate32 Then XIp := XIp And $FFFF;
  XFl := XFl And Not (FL_TF Or FL_NT Or FL_RF Or FL_VM);
  If (Ty And 1) = 0 Then XFl := XFl And Not FL_IF;
  XModes;
  XDeliver := True;
End;

{ --- droits d'E/S : IOPL, carte des ports de la TSS --- }
Function XIoOk(Port, Sz : LongInt) : Boolean;
Var Iom, W, K : LongInt;
Begin
  XIoOk := True;
  If Not XPM Then Exit;
  If Not XV86 And (XCpl <= ((XFl Shr 12) And 3)) Then Exit;
  XIoOk := False;
  If ((XTrAtt And $1F) <> 9) And ((XTrAtt And $1F) <> $B) Then Exit;
  If XTrLim < $67 Then Exit;
  XSysAcc := True;
  Iom := XLRdW(XTrBase + $66);
  If Iom + (Port Shr 3) + 1 > XTrLim Then Begin XSysAcc := False; Exit; End;
  W := XLRdW(XTrBase + Iom + (Port Shr 3));
  XSysAcc := False;
  For K := 0 To Sz - 1 Do
    If ((W Shr ((Port And 7) + K)) And 1) <> 0 Then Exit;
  XIoOk := True;
End;

{ --- transferts lointains --- }
{ saut lointain (JMP ptr / JMP m) }
Procedure XFarJmp(Sel, Ofs : LongInt);
Var Ty, Dpl, Rpl, GSel, GOfs : LongInt;
Begin
  Sel := Sel And $FFFF;
  If Not XPM Or XV86 Then
  Begin
    XSetReal(XCS, Sel);
    XIp := Ofs;
    Exit;
  End;
  If (Sel And $FFFC) = 0 Then Begin XFault(13, 0); Exit; End;
  If Not XDescRead(Sel) Then Begin XFault(13, Sel And $FFFC); Exit; End;
  Ty := (XDHi Shr 8) And $1F; Dpl := (XDHi Shr 13) And 3; Rpl := Sel And 3;
  If (Ty And $18) = $18 Then
  Begin
    { code : conforme (DPL <= CPL) ou non (RPL <= CPL, DPL = CPL) }
    If (Ty And 4) <> 0 Then
    Begin
      If Dpl > XCpl Then Begin XFault(13, Sel And $FFFC); Exit; End;
    End
    Else If (Rpl > XCpl) Or (Dpl <> XCpl) Then Begin XFault(13, Sel And $FFFC); Exit; End;
    If (XDHi And $8000) = 0 Then Begin XFault(11, Sel And $FFFC); Exit; End;
    XSetCS(Sel, XCpl);
    XIp := Ofs;
    Exit;
  End;
  Case Ty Of
    4, $C :
      Begin
        { porte d'appel : meme niveau seulement }
        If (Dpl < XCpl) Or (Dpl < Rpl) Then Begin XFault(13, Sel And $FFFC); Exit; End;
        If (XDHi And $8000) = 0 Then Begin XFault(11, Sel And $FFFC); Exit; End;
        GSel := (XDLo Shr 16) And $FFFF;
        GOfs := XDLo And $FFFF;
        If Ty = $C Then GOfs := GOfs Or (XDHi And LongInt($FFFF0000));
        If Not XDescRead(GSel) Then Begin XFault(13, GSel And $FFFC); Exit; End;
        If ((XDHi Shr 11) And 3) <> 3 Then Begin XFault(13, GSel And $FFFC); Exit; End;
        If (XDHi And $8000) = 0 Then Begin XFault(11, GSel And $FFFC); Exit; End;
        XSetCS(GSel, XCpl);
        XIp := GOfs;
      End;
    5 : Begin
          If Not XTaskSwitch((XDLo Shr 16) And $FFFF, 0) Then ;
        End;
    1, 9 : If Not XTaskSwitch(Sel, 0) Then ;
  Else
    XFault(13, Sel And $FFFC);
  End;
End;

{ appel lointain (CALL ptr / CALL m) ; Sz : 2 ou 4 }
Procedure XFarCall(Sel, Ofs, Sz : LongInt);
Var Ty, Dpl, Rpl, GSel, GOfs, Cnt, NCpl, Ss, Esp, OSs, OEsp, OBase, K, Gs_ : LongInt;
    Par : Array[0..31] Of LongInt;
Begin
  Sel := Sel And $FFFF;
  If Not XPM Or XV86 Then
  Begin
    XPush(XSel[XCS], Sz);
    XPush(XIp, Sz);
    If XExc >= 0 Then Exit;
    XSetReal(XCS, Sel);
    XIp := Ofs;
    Exit;
  End;
  If (Sel And $FFFC) = 0 Then Begin XFault(13, 0); Exit; End;
  If Not XDescRead(Sel) Then Begin XFault(13, Sel And $FFFC); Exit; End;
  Ty := (XDHi Shr 8) And $1F; Dpl := (XDHi Shr 13) And 3; Rpl := Sel And 3;
  If (Ty And $18) = $18 Then
  Begin
    If (Ty And 4) <> 0 Then
    Begin
      If Dpl > XCpl Then Begin XFault(13, Sel And $FFFC); Exit; End;
    End
    Else If (Rpl > XCpl) Or (Dpl <> XCpl) Then Begin XFault(13, Sel And $FFFC); Exit; End;
    If (XDHi And $8000) = 0 Then Begin XFault(11, Sel And $FFFC); Exit; End;
    GSel := XDLo; Gs_ := XDHi;
    XPush(XSel[XCS], Sz);
    XPush(XIp, Sz);
    If XExc >= 0 Then Exit;
    XDLo := GSel; XDHi := Gs_;
    XSetCS(Sel, XCpl);
    XIp := Ofs;
    Exit;
  End;
  Case Ty Of
    4, $C :
      Begin
        If (Dpl < XCpl) Or (Dpl < Rpl) Then Begin XFault(13, Sel And $FFFC); Exit; End;
        If (XDHi And $8000) = 0 Then Begin XFault(11, Sel And $FFFC); Exit; End;
        GSel := (XDLo Shr 16) And $FFFF;
        GOfs := XDLo And $FFFF;
        Cnt := XDHi And $1F;
        If Ty = $C Then Begin GOfs := GOfs Or (XDHi And LongInt($FFFF0000)); Sz := 4; End Else Sz := 2;
        If Not XDescRead(GSel) Then Begin XFault(13, GSel And $FFFC); Exit; End;
        If ((XDHi Shr 11) And 3) <> 3 Then Begin XFault(13, GSel And $FFFC); Exit; End;
        Dpl := (XDHi Shr 13) And 3;
        If Dpl > XCpl Then Begin XFault(13, GSel And $FFFC); Exit; End;
        If (XDHi And $8000) = 0 Then Begin XFault(11, GSel And $FFFC); Exit; End;
        If ((XDHi And $400) = 0) And (Dpl < XCpl) Then
        Begin
          { vers un niveau plus privilegie : nouvelle pile, parametres copies }
          NCpl := Dpl;
          GSel := GSel; K := XDLo; Gs_ := XDHi;
          OSs := XSel[XSS]; OEsp := XR[XSP]; OBase := XBase[XSS];
          For Rpl := 0 To Cnt - 1 Do
          Begin
            If XSs32 Then K := OEsp + Rpl * Sz Else K := (OEsp + Rpl * Sz) And $FFFF;
            If Sz = 4 Then Par[Rpl] := XLRdL(OBase + K) Else Par[Rpl] := XLRdW(OBase + K);
          End;
          If XExc >= 0 Then Exit;
          XTssStack(NCpl, Ss, Esp);
          If XExc >= 0 Then Exit;
          XCpl := NCpl;
          If Not XLoadSSFor(Ss, NCpl) Then Exit;
          XR[XSP] := Esp;
          XModes;
          XPush(OSs, Sz); XPush(OEsp, Sz);
          For Rpl := Cnt - 1 DownTo 0 Do XPush(Par[Rpl], Sz);
          XPush(XSel[XCS], Sz); XPush(XIp, Sz);
          If XExc >= 0 Then Exit;
          XDLo := K; XDHi := Gs_;
          XSetCS(GSel, NCpl);
        End
        Else
        Begin
          K := XDLo; Gs_ := XDHi;
          XPush(XSel[XCS], Sz); XPush(XIp, Sz);
          If XExc >= 0 Then Exit;
          XDLo := K; XDHi := Gs_;
          XSetCS(GSel, XCpl);
        End;
        XIp := GOfs;
      End;
    5 : If Not XTaskSwitch((XDLo Shr 16) And $FFFF, 1) Then ;
    1, 9 : If Not XTaskSwitch(Sel, 1) Then ;
  Else
    XFault(13, Sel And $FFFC);
  End;
End;

{ RETF [n] ; Sz : 2 ou 4 }
Procedure XFarRet(Sz, N : LongInt);
Var Ofs, Sel, Rpl, Ty, Dpl, Ss, Esp, Lo, Hi : LongInt;
Begin
  If Not XPM Or XV86 Then
  Begin
    Ofs := XPeek(0, Sz); Sel := XPeek(Sz, Sz);
    If XExc >= 0 Then Exit;
    If XSs32 Then XR[XSP] := XR[XSP] + 2 * Sz + N
    Else XR[XSP] := (XR[XSP] And LongInt($FFFF0000)) Or ((XR[XSP] + 2 * Sz + N) And $FFFF);
    XSetReal(XCS, Sel);
    If Sz = 2 Then XIp := Ofs And $FFFF Else XIp := Ofs;
    Exit;
  End;
  Ofs := XPeek(0, Sz); Sel := XPeek(Sz, Sz) And $FFFF;
  If XExc >= 0 Then Exit;
  Rpl := Sel And 3;
  If Rpl < XCpl Then Begin XFault(13, Sel And $FFFC); Exit; End;
  If (Sel And $FFFC) = 0 Then Begin XFault(13, 0); Exit; End;
  If Not XDescRead(Sel) Then Begin XFault(13, Sel And $FFFC); Exit; End;
  Ty := (XDHi Shr 8) And $1F; Dpl := (XDHi Shr 13) And 3;
  If (Ty And $18) <> $18 Then Begin XFault(13, Sel And $FFFC); Exit; End;
  If ((Ty And 4) <> 0) And (Dpl > Rpl) Then Begin XFault(13, Sel And $FFFC); Exit; End;
  If ((Ty And 4) = 0) And (Dpl <> Rpl) Then Begin XFault(13, Sel And $FFFC); Exit; End;
  If (XDHi And $8000) = 0 Then Begin XFault(11, Sel And $FFFC); Exit; End;
  Lo := XDLo; Hi := XDHi;
  If Rpl > XCpl Then
  Begin
    { retour vers un niveau moins privilegie : SS:ESP depiles }
    Esp := XPeek(2 * Sz + N, Sz); Ss := XPeek(3 * Sz + N, Sz) And $FFFF;
    If XExc >= 0 Then Exit;
    XDLo := Lo; XDHi := Hi;
    XSetCS(Sel, Rpl);
    If Not XLoadSSFor(Ss, Rpl) Then Exit;
    If Sz = 2 Then XR[XSP] := (XR[XSP] And LongInt($FFFF0000)) Or (Esp And $FFFF) Else XR[XSP] := Esp;
    If XSs32 Then XR[XSP] := Esp + N Else XR[XSP] := (XR[XSP] And LongInt($FFFF0000)) Or ((Esp + N) And $FFFF);
    XNullOuter;
  End
  Else
  Begin
    If XSs32 Then XR[XSP] := XR[XSP] + 2 * Sz + N
    Else XR[XSP] := (XR[XSP] And LongInt($FFFF0000)) Or ((XR[XSP] + 2 * Sz + N) And $FFFF);
    XDLo := Lo; XDHi := Hi;
    XSetCS(Sel, XCpl);
  End;
  If Sz = 2 Then XIp := Ofs And $FFFF Else XIp := Ofs;
End;

{ IRET ; Sz : 2 ou 4 }
Procedure XIret(Sz : LongInt);
Var Ofs, Sel, Fl, Rpl, Ty, Dpl, Ss, Esp, Lo, Hi, Msk, K, Iopl : LongInt; Sg : Array[0..3] Of LongInt;
Begin
  XFlagsSync;
  If Not XPM Then
  Begin
    Ofs := XPeek(0, Sz); Sel := XPeek(Sz, Sz); Fl := XPeek(2 * Sz, Sz);
    If XExc >= 0 Then Exit;
    If XSs32 Then XR[XSP] := XR[XSP] + 3 * Sz
    Else XR[XSP] := (XR[XSP] And LongInt($FFFF0000)) Or ((XR[XSP] + 3 * Sz) And $FFFF);
    XSetReal(XCS, Sel);
    If Sz = 2 Then
    Begin
      XIp := Ofs And $FFFF;
      XFl := (XFl And LongInt($FFFF0000)) Or (Fl And $7FD5) Or 2;
    End
    Else
    Begin
      XIp := Ofs;
      XFl := (Fl And $257FD5) Or (XFl And $1A0000) Or 2;
    End;
    XLOp := 0;
    Exit;
  End;
  If XV86 Then
  Begin
    { V86 : IOPL 3 exige (sinon le moniteur traite l'instruction) }
    If ((XFl Shr 12) And 3) <> 3 Then Begin XFault(13, 0); Exit; End;
    Ofs := XPeek(0, Sz); Sel := XPeek(Sz, Sz); Fl := XPeek(2 * Sz, Sz);
    If XExc >= 0 Then Exit;
    XR[XSP] := (XR[XSP] And LongInt($FFFF0000)) Or ((XR[XSP] + 3 * Sz) And $FFFF);
    XSetReal(XCS, Sel);
    If Sz = 2 Then
    Begin
      XIp := Ofs And $FFFF;
      XFl := (XFl And LongInt($FFFF3000)) Or (Fl And $4FD5) Or 2;
    End
    Else
    Begin
      XIp := Ofs;
      XFl := (XFl And $1B3000) Or (Fl And $244FD5) Or 2;
    End;
    XLOp := 0;
    Exit;
  End;
  If (XFl And FL_NT) <> 0 Then
  Begin
    { retour de tache imbriquee : lien de la TSS }
    XSysAcc := True;
    Sel := XLRdW(XTrBase);
    XSysAcc := False;
    If XTaskSwitch(Sel, 2) Then ;
    Exit;
  End;
  Ofs := XPeek(0, Sz); Sel := XPeek(Sz, Sz) And $FFFF; Fl := XPeek(2 * Sz, Sz);
  If XExc >= 0 Then Exit;
  If Sz = 2 Then Fl := (Fl And $FFFF) Or (XFl And LongInt($FFFF0000));
  If ((Fl And FL_VM) <> 0) And (XCpl = 0) And (Sz = 4) Then
  Begin
    { retour en mode V86 }
    Esp := XPeek(12, 4); Ss := XPeek(16, 4);
    For K := 0 To 3 Do Sg[K] := XPeek(20 + K * 4, 4);
    If XExc >= 0 Then Exit;
    XFl := (Fl And $3F7FD5) Or 2;
    XLOp := 0;
    XCpl := 3;
    XModes;
    XSetReal(XCS, Sel);
    XSetReal(XSS, Ss);
    XSetReal(XES, Sg[0]); XSetReal(XDS, Sg[1]); XSetReal(XFS, Sg[2]); XSetReal(XGS, Sg[3]);
    XR[XSP] := Esp;
    XIp := Ofs And $FFFF;
    XModes;
    Exit;
  End;
  Rpl := Sel And 3;
  If Rpl < XCpl Then Begin XFault(13, Sel And $FFFC); Exit; End;
  If (Sel And $FFFC) = 0 Then Begin XFault(13, 0); Exit; End;
  If Not XDescRead(Sel) Then Begin XFault(13, Sel And $FFFC); Exit; End;
  Ty := (XDHi Shr 8) And $1F; Dpl := (XDHi Shr 13) And 3;
  If (Ty And $18) <> $18 Then Begin XFault(13, Sel And $FFFC); Exit; End;
  If ((Ty And 4) <> 0) And (Dpl > Rpl) Then Begin XFault(13, Sel And $FFFC); Exit; End;
  If ((Ty And 4) = 0) And (Dpl <> Rpl) Then Begin XFault(13, Sel And $FFFC); Exit; End;
  If (XDHi And $8000) = 0 Then Begin XFault(11, Sel And $FFFC); Exit; End;
  Lo := XDLo; Hi := XDHi;
  { drapeaux modifiables selon le niveau }
  Iopl := (XFl Shr 12) And 3;
  Msk := FL_ARITH Or FL_TF Or FL_DF Or FL_NT Or FL_RF Or FL_AC Or FL_ID;
  If XCpu386 Then Msk := Msk And Not (FL_AC Or FL_ID);
  If XCpl <= Iopl Then Msk := Msk Or FL_IF;
  If XCpl = 0 Then Msk := Msk Or FL_IOPL Or $180000;
  If Sz = 2 Then Msk := Msk And $FFFF;
  If Rpl > XCpl Then
  Begin
    Esp := XPeek(3 * Sz, Sz); Ss := XPeek(4 * Sz, Sz) And $FFFF;
    If XExc >= 0 Then Exit;
    XFl := (XFl And Not Msk) Or (Fl And Msk) Or 2;
    XLOp := 0;
    XDLo := Lo; XDHi := Hi;
    XSetCS(Sel, Rpl);
    If Not XLoadSSFor(Ss, Rpl) Then Exit;
    If Sz = 2 Then XR[XSP] := (XR[XSP] And LongInt($FFFF0000)) Or (Esp And $FFFF) Else XR[XSP] := Esp;
    XNullOuter;
  End
  Else
  Begin
    If XSs32 Then XR[XSP] := XR[XSP] + 3 * Sz
    Else XR[XSP] := (XR[XSP] And LongInt($FFFF0000)) Or ((XR[XSP] + 3 * Sz) And $FFFF);
    XFl := (XFl And Not Msk) Or (Fl And Msk) Or 2;
    XLOp := 0;
    XDLo := Lo; XDHi := Hi;
    XSetCS(Sel, XCpl);
  End;
  If Sz = 2 Then XIp := Ofs And $FFFF Else XIp := Ofs;
  XModes;
End;
{ ---- TOOLS/X86/x2_exec.pas ---- }
{ ==================================================================== }
{ Emulateur x86 - x2 : decodage et execution des instructions           }
{ ==================================================================== }

Var
  XOs32, XAs32 : Boolean;           { tailles d'operande et d'adresse }
  XOs : LongInt;                    { 2 ou 4 }
  XSegOv, XRep, XStartIp, XStartSp : LongInt;
  XMod, XRegF, XRm, XEaSeg, XEaOfs : LongInt;
  XTsc : LongInt;
  XHltReq : Boolean;

Procedure XFpuOp(B : LongInt); Forward;
Procedure XFpuWait; Forward;

{ --- lecture du flux d'instructions --- }
Function XFetchB : LongInt;
Begin
  XFetchB := XLRdB(XBase[XCS] + XIp);
  XIp := XIp + 1;
End;

Function XFetchW : LongInt;
Begin
  XFetchW := XLRdW(XBase[XCS] + XIp);
  XIp := XIp + 2;
End;

Function XFetchL : LongInt;
Begin
  XFetchL := XLRdL(XBase[XCS] + XIp);
  XIp := XIp + 4;
End;

{ immediat de la taille d'operande, etendu sur 32 bits }
Function XFetchV : LongInt;
Begin
  If XOs32 Then XFetchV := XFetchL Else XFetchV := XFetchW;
End;

Function XFetchSB : LongInt;
Var V : LongInt;
Begin
  V := XFetchB;
  If V >= $80 Then V := V - $100;
  XFetchSB := V;
End;

{ --- ModR/M et adresse effective --- }
Procedure XModRM;
Var M, Sib, B, I, Ofs, Seg : LongInt;
Begin
  M := XFetchB;
  XMod := (M Shr 6) And 3; XRegF := (M Shr 3) And 7; XRm := M And 7;
  If XMod = 3 Then Exit;
  Seg := XDS;
  If Not XAs32 Then
  Begin
    Case XRm Of
      0 : Ofs := XR[XBX] + XR[XSI];
      1 : Ofs := XR[XBX] + XR[XDI];
      2 : Begin Ofs := XR[XBP] + XR[XSI]; Seg := XSS; End;
      3 : Begin Ofs := XR[XBP] + XR[XDI]; Seg := XSS; End;
      4 : Ofs := XR[XSI];
      5 : Ofs := XR[XDI];
      6 : If XMod = 0 Then Ofs := 0 Else Begin Ofs := XR[XBP]; Seg := XSS; End;
    Else
      Ofs := XR[XBX];
    End;
    If XMod = 0 Then
    Begin
      If XRm = 6 Then Ofs := XFetchW;
    End
    Else If XMod = 1 Then Ofs := Ofs + XFetchSB
    Else Ofs := Ofs + XFetchW;
    Ofs := Ofs And $FFFF;
  End
  Else
  Begin
    If XRm = 4 Then
    Begin
      Sib := XFetchB;
      B := Sib And 7; I := (Sib Shr 3) And 7;
      If (B = 5) And (XMod = 0) Then Ofs := XFetchL
      Else
      Begin
        Ofs := XR[B];
        If (B = 4) Or (B = 5) Then Seg := XSS;
      End;
      If I <> 4 Then Ofs := Ofs + (XR[I] Shl ((Sib Shr 6) And 3));
    End
    Else If (XRm = 5) And (XMod = 0) Then Ofs := XFetchL
    Else
    Begin
      Ofs := XR[XRm];
      If XRm = 5 Then Seg := XSS;
    End;
    If XMod = 1 Then Ofs := Ofs + XFetchSB
    Else If XMod = 2 Then Ofs := Ofs + XFetchL;
  End;
  If XSegOv >= 0 Then Seg := XSegOv;
  XEaSeg := Seg; XEaOfs := Ofs;
End;

Function XGetRM(Sz : LongInt) : LongInt;
Begin
  If XMod = 3 Then XGetRM := XGetReg(XRm, Sz)
  Else XGetRM := XRdSz(XEaSeg, XEaOfs, Sz);
End;

Procedure XSetRM(Sz, V : LongInt);
Begin
  If XMod = 3 Then XSetReg(XRm, Sz, V)
  Else XWrSz(XEaSeg, XEaOfs, Sz, V);
End;

{ adresse effective + D (16 bits : dans le segment) }
Function XEaAt(D : LongInt) : LongInt;
Begin
  If XAs32 Then XEaAt := XEaOfs + D Else XEaAt := (XEaOfs + D) And $FFFF;
End;

{ --- saut relatif / absolu dans le segment de code --- }
Procedure XJump(T : LongInt);
Begin
  If XOs32 Then XIp := T Else XIp := T And $FFFF;
End;

{ --- instructions de chaine ---
  Op : A4 MOVS, A6 CMPS, AA STOS, AC LODS, AE SCAS, 6C INS, 6E OUTS }
Procedure XString(Op, Sz : LongInt);
Var Src, Cnt, N, Si, Di, St, V, W, AMask, Lim : LongInt; Rep : Boolean;
Begin
  If XSegOv >= 0 Then Src := XSegOv Else Src := XDS;
  If XAs32 Then AMask := -1 Else AMask := $FFFF;
  If (XFl And FL_DF) <> 0 Then St := -Sz Else St := Sz;
  Rep := XRep <> 0;
  If Rep Then
  Begin
    Cnt := XR[XCX] And AMask;
    If Cnt = 0 Then Exit;
  End
  Else Cnt := 1;
  { E/S : droits verifies une fois }
  If (Op = $6C) Or (Op = $6E) Then
    If Not XIoOk(XR[XDX] And $FFFF, Sz) Then Begin XFault(13, 0); Exit; End;
  Lim := 4096;
  N := 0;
  While (Cnt <> 0) And (N < Lim) Do
  Begin
    Si := XR[XSI] And AMask; Di := XR[XDI] And AMask;
    Case Op Of
      $A4 : Begin
              V := XRdSz(Src, Si, Sz);
              If XExc >= 0 Then Exit;
              XWrSz(XES, Di, Sz, V);
              If XExc >= 0 Then Exit;
              XR[XSI] := (XR[XSI] And Not AMask) Or ((Si + St) And AMask);
              XR[XDI] := (XR[XDI] And Not AMask) Or ((Di + St) And AMask);
            End;
      $A6 : Begin
              V := XRdSz(Src, Si, Sz);
              If XExc >= 0 Then Exit;
              W := XRdSz(XES, Di, Sz);
              If XExc >= 0 Then Exit;
              V := XAlu(7, V, W, Sz);
              XR[XSI] := (XR[XSI] And Not AMask) Or ((Si + St) And AMask);
              XR[XDI] := (XR[XDI] And Not AMask) Or ((Di + St) And AMask);
            End;
      $AA : Begin
              XWrSz(XES, Di, Sz, XR[XAX]);
              If XExc >= 0 Then Exit;
              XR[XDI] := (XR[XDI] And Not AMask) Or ((Di + St) And AMask);
            End;
      $AC : Begin
              V := XRdSz(Src, Si, Sz);
              If XExc >= 0 Then Exit;
              XSetReg(XAX, Sz, V);
              XR[XSI] := (XR[XSI] And Not AMask) Or ((Si + St) And AMask);
            End;
      $AE : Begin
              W := XRdSz(XES, Di, Sz);
              If XExc >= 0 Then Exit;
              V := XAlu(7, XR[XAX], W, Sz);
              XR[XDI] := (XR[XDI] And Not AMask) Or ((Di + St) And AMask);
            End;
      $6C : Begin
              If Not XLWrOk(XBase[XES] + Di, Sz) Then Exit;
              V := XHostIn(XR[XDX] And $FFFF, Sz);
              XWrSz(XES, Di, Sz, V);
              If XExc >= 0 Then Exit;
              XR[XDI] := (XR[XDI] And Not AMask) Or ((Di + St) And AMask);
            End;
      $6E : Begin
              V := XRdSz(Src, Si, Sz);
              If XExc >= 0 Then Exit;
              XHostOut(XR[XDX] And $FFFF, Sz, V);
              XR[XSI] := (XR[XSI] And Not AMask) Or ((Si + St) And AMask);
            End;
    End;
    Inc(N);
    If Rep Then
    Begin
      Cnt := (Cnt - 1) And AMask;
      XR[XCX] := (XR[XCX] And Not AMask) Or Cnt;
      If (Op = $A6) Or (Op = $AE) Then
      Begin
        If (XRep = $F3) And Not XCond(4) Then Exit;
        If (XRep = $F2) And XCond(4) Then Exit;
      End;
    End
    Else Cnt := 0;
  End;
  { REP inacheve : l'instruction reprend (interruptions entre-temps) }
  If Cnt <> 0 Then XIp := XStartIp;
End;

{ --- E/S --- }
Procedure XInOut(Port, Sz : LongInt; IsIn : Boolean);
Var V : LongInt;
Begin
  If Not XIoOk(Port, Sz) Then Begin XFault(13, 0); Exit; End;
  If XHostIoExit(Port) Then
  Begin
    { sortie vers l'hote (format IOIO de SVM) }
    V := (Port Shl 16) Or $80;
    If IsIn Then V := V Or 1;
    If Sz = 1 Then V := V Or $10 Else If Sz = 2 Then V := V Or $20 Else V := V Or $40;
    XExit := XE_IO; XInfo1 := V; XInfo2 := XIp; XNext := XIp;
    XIp := XStartIp;
    Exit;
  End;
  If IsIn Then
  Begin
    V := XHostIn(Port, Sz);
    XSetReg(XAX, Sz, V);
  End
  Else XHostOut(Port, Sz, XR[XAX]);
End;

{ --- instructions privilegiees --- }
Function XPriv : Boolean;
Begin
  XPriv := True;
  If XPM And ((XCpl <> 0) Or XV86) Then
  Begin
    XFault(13, 0);
    XPriv := False;
  End;
End;

{ IOPL suffisant pour CLI, STI, PUSHF... }
Function XIoplOk : Boolean;
Begin
  XIoplOk := True;
  If XPM And (XV86 And (((XFl Shr 12) And 3) <> 3) Or Not XV86 And (XCpl > ((XFl Shr 12) And 3))) Then
  Begin
    XFault(13, 0);
    XIoplOk := False;
  End;
End;

Procedure XSetCr0(V : LongInt);
Begin
  V := V Or $10;
  If ((V Xor XCr0) And LongInt($80010001)) <> 0 Then XTlbFlush;
  XCr0 := V;
  If (V And 1) = 0 Then XCpl := 0;
  XModes;
End;

{ ecriture de EFLAGS par POPF (Sz 2 ou 4) }
Procedure XPopf(V, Sz : LongInt);
Var Msk, Iopl : LongInt;
Begin
  XFlagsSync;
  Iopl := (XFl Shr 12) And 3;
  Msk := FL_ARITH Or FL_TF Or FL_DF Or FL_NT Or FL_AC Or FL_ID;
  { 80386 : ni AC (80486) ni ID (CPUID) ; 8086 : ni NT ni IOPL (80286) }
  If XCpu386 Then Msk := Msk And Not (FL_AC Or FL_ID);
  If XCpu86 Then Msk := FL_ARITH Or FL_TF Or FL_DF;
  If XCpu86 Then Msk := Msk Or FL_IF
  Else If Not XPM Then Msk := Msk Or FL_IF Or FL_IOPL
  Else If XV86 Then Msk := Msk Or FL_IF
  Else
  Begin
    If XCpl = 0 Then Msk := Msk Or FL_IOPL;
    If XCpl <= Iopl Then Msk := Msk Or FL_IF;
  End;
  If Sz = 2 Then Msk := Msk And $FFFF;
  XFl := (XFl And Not Msk) Or (V And Msk) Or 2;
End;

{ CPUID : Pentium Pro sans APIC (FPU, PSE, TSC, MSR, CX8, CMOV) }
Procedure XCpuid;
Var L : LongInt;
Begin
  L := XR[XAX];
  If L = 0 Then
  Begin
    XR[XAX] := 1;
    XR[XBX] := $756E6547; XR[XDX] := $49656E69; XR[XCX] := $6C65746E;   { GenuineIntel }
  End
  Else If L = 1 Then
  Begin
    XR[XAX] := $611; XR[XBX] := 0; XR[XCX] := 0;
    XR[XDX] := $1 Or $8 Or $10 Or $20 Or $100 Or $8000;
  End
  Else If L = LongInt($80000000) Then
  Begin
    XR[XAX] := LongInt($80000000); XR[XBX] := 0; XR[XCX] := 0; XR[XDX] := 0;
  End
  Else
  Begin
    XR[XAX] := 0; XR[XBX] := 0; XR[XCX] := 0; XR[XDX] := 0;
  End;
End;

{ LAR / LSL / VERR / VERW : descripteur visible ? }
Function XDescVisible(Sel : LongInt; Var Ty : LongInt) : Boolean;
Var Dpl : LongInt;
Begin
  XDescVisible := False;
  If (Sel And $FFFC) = 0 Then Exit;
  If Not XDescRead(Sel) Then Exit;
  Ty := (XDHi Shr 8) And $1F;
  Dpl := (XDHi Shr 13) And 3;
  If ((Ty And $1C) <> $1C) And ((Dpl < XCpl) Or (Dpl < (Sel And 3))) Then Exit;
  XDescVisible := True;
End;

Procedure XSetZF(B : Boolean);
Begin
  XFlagsSync;
  If B Then XFl := XFl Or FL_ZF Else XFl := XFl And Not FL_ZF;
End;

{ --- instructions de deux octets (0F xx) --- }
Procedure XOp0F;
Var B, V, W, S, Sz, Ty, K, Ofs, Bit, Base, Hi, Lo : LongInt; C : Boolean;
Begin
  B := XFetchB;
  Sz := XOs;
  If XCpu386 And (XExc < 0) Then
  Begin
    { 80386 : les instructions du 80486, du Pentium et du Pentium Pro
      n'existent pas (INT 6) ; INVLPG (0F 01 /7) et CR4 (0F 20/22 /4)
      se voient a l'octet ModRM qui suit }
    If B In [$08, $09, $0D, $18..$1F, $30..$35, $40..$4F, $A2, $B0, $B1, $C0, $C1, $C7, $C8..$CF] Then
    Begin
      XFaultN(6);
      Exit;
    End;
    If B In [$01, $20, $22] Then
    Begin
      V := XLRdB(XBase[XCS] + XIp);
      If XExc >= 0 Then Exit;
      If (((V Shr 3) And 7) = 7) And (B = $01) Or (((V Shr 3) And 7) = 4) And (B <> $01) Then
      Begin
        XFaultN(6);
        Exit;
      End;
    End;
  End;
  Case B Of
    $00 : Begin                                         { groupe 6 }
            If Not XPM Or XV86 Then Begin XFaultN(6); Exit; End;
            XModRM;
            Case XRegF Of
              0 : Begin If XMod = 3 Then XSetReg(XRm, Sz, XLdtSel) Else XSetRM(2, XLdtSel); End;
              1 : Begin If XMod = 3 Then XSetReg(XRm, Sz, XTrSel) Else XSetRM(2, XTrSel); End;
              2 : Begin                                 { LLDT }
                    If Not XPriv Then Exit;
                    V := XGetRM(2);
                    If XExc >= 0 Then Exit;
                    If (V And $FFFC) = 0 Then Begin XLdtSel := 0; XLdtBase := 0; XLdtLim := 0; Exit; End;
                    If (V And 4) <> 0 Then Begin XFault(13, V And $FFFC); Exit; End;
                    If Not XDescRead(V) Or (((XDHi Shr 8) And $1F) <> 2) Then Begin XFault(13, V And $FFFC); Exit; End;
                    If (XDHi And $8000) = 0 Then Begin XFault(11, V And $FFFC); Exit; End;
                    XLdtSel := V; XLdtBase := XDBase(XDLo, XDHi); XLdtLim := XDLimit(XDLo, XDHi);
                  End;
              3 : Begin                                 { LTR }
                    If Not XPriv Then Exit;
                    V := XGetRM(2);
                    If XExc >= 0 Then Exit;
                    If ((V And $FFFC) = 0) Or ((V And 4) <> 0) Then Begin XFault(13, V And $FFFC); Exit; End;
                    If Not XDescRead(V) Then Begin XFault(13, V And $FFFC); Exit; End;
                    Ty := (XDHi Shr 8) And $1F;
                    If (Ty <> 1) And (Ty <> 9) Then Begin XFault(13, V And $FFFC); Exit; End;
                    If (XDHi And $8000) = 0 Then Begin XFault(11, V And $FFFC); Exit; End;
                    XDHi := XDHi Or $200;
                    XDescWriteHi(V, XDHi);
                    XTrSel := V; XTrBase := XDBase(XDLo, XDHi); XTrLim := XDLimit(XDLo, XDHi);
                    XTrAtt := XDAtt(XDHi);
                  End;
              4, 5 :
                  Begin                                 { VERR / VERW }
                    V := XGetRM(2);
                    If XExc >= 0 Then Exit;
                    C := XDescVisible(V, Ty);
                    If XExc >= 0 Then Exit;
                    If C Then
                    Begin
                      If XRegF = 4 Then C := ((Ty And $10) <> 0) And (((Ty And 8) = 0) Or ((Ty And 2) <> 0))
                      Else C := (Ty And $1A) = $12;
                    End;
                    XSetZF(C);
                  End;
            Else
              XFaultN(6);
            End;
          End;
    $01 : Begin                                         { groupe 7 }
            XModRM;
            Case XRegF Of
              0, 1 :
                  Begin                                 { SGDT / SIDT }
                    If XMod = 3 Then Begin XFaultN(6); Exit; End;
                    If XRegF = 0 Then Begin V := XGdtLim; W := XGdtBase; End
                    Else Begin V := XIdtLim; W := XIdtBase; End;
                    If Not XOs32 Then W := W And $FFFFFF;
                    XWrW(XEaSeg, XEaOfs, V);
                    XWrL(XEaSeg, XEaAt(2), W);
                  End;
              2, 3 :
                  Begin                                 { LGDT / LIDT }
                    If XMod = 3 Then Begin XFaultN(6); Exit; End;
                    If Not XPriv Then Exit;
                    V := XRdW(XEaSeg, XEaOfs);
                    W := XRdL(XEaSeg, XEaAt(2));
                    If XExc >= 0 Then Exit;
                    If Not XOs32 Then W := W And $FFFFFF;
                    If XRegF = 2 Then Begin XGdtLim := V; XGdtBase := W; End
                    Else Begin XIdtLim := V; XIdtBase := W; End;
                  End;
              4 : Begin                                 { SMSW }
                    If XMod = 3 Then XSetReg(XRm, Sz, XCr0) Else XSetRM(2, XCr0);
                  End;
              6 : Begin                                 { LMSW }
                    If Not XPriv Then Exit;
                    V := XGetRM(2);
                    If XExc >= 0 Then Exit;
                    XSetCr0((XCr0 And Not $E) Or (V And $F) Or (XCr0 And 1));
                  End;
              7 : Begin                                 { INVLPG }
                    If XMod = 3 Then Begin XFaultN(6); Exit; End;
                    If Not XPriv Then Exit;
                    XTlbFlush;
                  End;
            Else
              XFaultN(6);
            End;
          End;
    $02, $03 :
          Begin                                         { LAR / LSL }
            If Not XPM Or XV86 Then Begin XFaultN(6); Exit; End;
            XModRM;
            V := XGetRM(2);
            If XExc >= 0 Then Exit;
            C := XDescVisible(V, Ty);
            If XExc >= 0 Then Exit;
            If C Then
            Begin
              If B = 2 Then C := Ty In [1, 2, 3, 4, 5, 9, $B, $C, $10..$1F]
              Else C := Ty In [1, 2, 3, 9, $B, $10..$1F];
            End;
            If C Then
            Begin
              If B = 2 Then W := XDHi And $00FFFF00 Else W := XDLimit(XDLo, XDHi);
              XSetReg(XRegF, Sz, W);
            End;
            XSetZF(C);
          End;
    $06 : Begin If XPriv Then XCr0 := XCr0 And Not 8; End;   { CLTS }
    $08, $09 : Begin If XPriv Then ; End;                     { INVD, WBINVD }
    $0B : XFaultN(6);                                          { UD2 }
    $0D, $18..$1F : XModRM;                                    { indications, NOP Ev }
    $20 : Begin                                                { MOV r32, CRn }
            XModRM;
            If Not XPriv Then Exit;
            Case XRegF Of
              0 : V := XCr0; 2 : V := XCr2; 3 : V := XCr3; 4 : V := XCr4;
            Else
              Begin XFaultN(6); Exit; End;
            End;
            XR[XRm] := V;
          End;
    $22 : Begin                                                { MOV CRn, r32 }
            XModRM;
            If Not XPriv Then Exit;
            V := XR[XRm];
            Case XRegF Of
              0 : XSetCr0(V);
              2 : XCr2 := V;
              3 : Begin XCr3 := V; XTlbFlush; End;
              4 : Begin XCr4 := V And $10; XTlbFlush; End;
            Else
              XFaultN(6);
            End;
          End;
    $21 : Begin XModRM; If XPriv Then XR[XRm] := XDr[XRegF]; End;
    $23 : Begin XModRM; If XPriv Then XDr[XRegF] := XR[XRm]; End;
    $24, $26 : Begin XModRM; If XPriv Then If B = $24 Then XR[XRm] := 0; End;  { registres de test }
    $30 : Begin                                                { WRMSR }
            If Not XPriv Then Exit;
            Case XR[XCX] Of
              $10 : Begin XTscLo := XR[XAX]; XTscHi := XR[XDX]; End;
              $174 : XMsrSysCs := XR[XAX];
              $175 : XMsrSysEsp := XR[XAX];
              $176 : XMsrSysEip := XR[XAX];
            End;
          End;
    $31 : Begin                                                { RDTSC }
            If XPM And (XCpl <> 0) And ((XCr4 And 4) <> 0) Then Begin XFault(13, 0); Exit; End;
            XR[XAX] := XTscLo; XR[XDX] := XTscHi;
          End;
    $32 : Begin                                                { RDMSR }
            If Not XPriv Then Exit;
            XR[XAX] := 0; XR[XDX] := 0;
            Case XR[XCX] Of
              $10 : Begin XR[XAX] := XTscLo; XR[XDX] := XTscHi; End;
              $174 : XR[XAX] := XMsrSysCs;
              $175 : XR[XAX] := XMsrSysEsp;
              $176 : XR[XAX] := XMsrSysEip;
            End;
          End;
    $40..$4F :
          Begin                                                { CMOVcc }
            XModRM;
            V := XGetRM(Sz);
            If XExc >= 0 Then Exit;
            If XCond(B And 15) Then XSetReg(XRegF, Sz, V)
            Else If Sz = 4 Then XR[XRegF] := XR[XRegF];
          End;
    $80..$8F :
          Begin                                                { Jcc rel16/32 }
            V := XFetchV;
            If XExc >= 0 Then Exit;
            If Not XOs32 Then V := XSx(V, 2);
            If XCond(B And 15) Then XJump(XIp + V);
          End;
    $90..$9F :
          Begin                                                { SETcc }
            XModRM;
            If XCond(B And 15) Then XSetRM(1, 1) Else XSetRM(1, 0);
          End;
    $A0 : XPush(XSel[XFS], Sz);
    $A1 : Begin V := XPop(Sz); If XExc < 0 Then If Not XLoadSeg(XFS, V) Then XR[XSP] := XStartSp; End;
    $A8 : XPush(XSel[XGS], Sz);
    $A9 : Begin V := XPop(Sz); If XExc < 0 Then If Not XLoadSeg(XGS, V) Then XR[XSP] := XStartSp; End;
    $A2 : XCpuid;
    $A3, $AB, $B3, $BB, $BA :
          Begin                                                { BT, BTS, BTR, BTC }
            XModRM;
            If B = $BA Then
            Begin
              Bit := XFetchB;
              K := XRegF - 4;
              If K < 0 Then Begin XFaultN(6); Exit; End;
              Bit := Bit And (Sz * 8 - 1);
              Ofs := 0;
            End
            Else
            Begin
              Case B Of $A3 : K := 0; $AB : K := 1; $B3 : K := 2; Else K := 3; End;
              Bit := XGetReg(XRegF, Sz);
              If XMod = 3 Then
              Begin
                Bit := Bit And (Sz * 8 - 1);
                Ofs := 0;
              End
              Else
              Begin
                If Sz = 2 Then Bit := XSx(Bit, 2);
                { decalage d'octets signe (Bit Div 8, arrondi vers le bas) }
                If Bit >= 0 Then Ofs := (Bit Shr 3) And Not (Sz - 1)
                Else Ofs := -((((-Bit) + Sz * 8 - 1) Div (Sz * 8)) * Sz);
                Bit := Bit And (Sz * 8 - 1);
              End;
            End;
            If XMod = 3 Then V := XGetReg(XRm, Sz)
            Else
            Begin
              XEaOfs := XEaAt(Ofs);
              V := XRdSz(XEaSeg, XEaOfs, Sz);
            End;
            If XExc >= 0 Then Exit;
            C := ((V Shr Bit) And 1) <> 0;
            XFlagsSync;
            If C Then XFl := XFl Or FL_CF Else XFl := XFl And Not FL_CF;
            Case K Of
              1 : V := V Or (1 Shl Bit);
              2 : V := V And Not (1 Shl Bit);
              3 : V := V Xor (1 Shl Bit);
            End;
            If K <> 0 Then XSetRM(Sz, V);
          End;
    $A4, $A5, $AC, $AD :
          Begin                                                { SHLD / SHRD }
            XModRM;
            V := XGetRM(Sz);
            If XExc >= 0 Then Exit;
            If (B = $A4) Or (B = $AC) Then S := XFetchB Else S := XR[XCX] And $FF;
            If (S And $1F) = 0 Then Exit;
            V := XShd(B < $A8, V, XGetReg(XRegF, Sz), S, Sz);
            XSetRM(Sz, V);
          End;
    $AF : Begin                                                { IMUL Gv, Ev }
            XModRM;
            V := XGetRM(Sz);
            If XExc >= 0 Then Exit;
            W := XGetReg(XRegF, Sz);
            If Sz = 4 Then
            Begin
              XSMul(W, V);
              XR[XRegF] := XLo;
              C := Not (((XHi = 0) And (XLo >= 0)) Or ((XHi = -1) And (XLo < 0)));
              XLogic(XLo, 4);
            End
            Else
            Begin
              V := XSx(V, 2) * XSx(W, 2);
              XSetReg(XRegF, 2, V);
              C := (V < -32768) Or (V > 32767);
              XLogic(V, 2);
            End;
            XSetCO(C, C);
          End;
    $B0, $B1 :
          Begin                                                { CMPXCHG }
            If B = $B0 Then Sz := 1;
            XModRM;
            V := XGetRM(Sz);
            If XExc >= 0 Then Exit;
            W := XAlu(7, XR[XAX], V, Sz);
            If XCond(4) Then XSetRM(Sz, XGetReg(XRegF, Sz))
            Else
            Begin
              XSetRM(Sz, V);
              If XExc >= 0 Then Exit;
              XSetReg(XAX, Sz, V);
            End;
          End;
    $B2, $B4, $B5 :
          Begin                                                { LSS / LFS / LGS }
            XModRM;
            If XMod = 3 Then Begin XFaultN(6); Exit; End;
            V := XRdSz(XEaSeg, XEaOfs, Sz);
            W := XRdW(XEaSeg, XEaAt(Sz));
            If XExc >= 0 Then Exit;
            If B = $B2 Then S := XSS Else If B = $B4 Then S := XFS Else S := XGS;
            If Not XLoadSeg(S, W) Then Exit;
            XSetReg(XRegF, Sz, V);
            If S = XSS Then XShadow := True;
          End;
    $B6, $B7, $BE, $BF :
          Begin                                                { MOVZX / MOVSX }
            XModRM;
            If (B And 1) = 0 Then V := XGetRM(1) Else V := XGetRM(2);
            If XExc >= 0 Then Exit;
            If B >= $BE Then
            Begin
              If (B And 1) = 0 Then V := XSx(V, 1) Else V := XSx(V, 2);
            End;
            XSetReg(XRegF, Sz, V);
          End;
    $BC, $BD :
          Begin                                                { BSF / BSR }
            XModRM;
            V := XGetRM(Sz);
            If XExc >= 0 Then Exit;
            If Sz = 2 Then V := V And $FFFF;
            If V = 0 Then
            Begin
              XSetZF(True);
              Exit;
            End;
            If B = $BC Then
            Begin
              K := 0;
              While ((V Shr K) And 1) = 0 Do Inc(K);
            End
            Else
            Begin
              K := Sz * 8 - 1;
              While ((V Shr K) And 1) = 0 Do Dec(K);
            End;
            XSetReg(XRegF, Sz, K);
            XLogic(1, 4);
            XSetZF(False);
          End;
    $C0, $C1 :
          Begin                                                { XADD }
            If B = $C0 Then Sz := 1;
            XModRM;
            V := XGetRM(Sz);
            If XExc >= 0 Then Exit;
            W := XGetReg(XRegF, Sz);
            S := XAlu(0, V, W, Sz);
            XSetRM(Sz, S);
            If XExc >= 0 Then Exit;
            XSetReg(XRegF, Sz, V);
          End;
    $C7 : Begin                                                { CMPXCHG8B }
            XModRM;
            If (XMod = 3) Or (XRegF <> 1) Then Begin XFaultN(6); Exit; End;
            Lo := XRdL(XEaSeg, XEaOfs);
            Hi := XRdL(XEaSeg, XEaAt(4));
            If XExc >= 0 Then Exit;
            If (Lo = XR[XAX]) And (Hi = XR[XDX]) Then
            Begin
              XWrL(XEaSeg, XEaOfs, XR[XBX]);
              XWrL(XEaSeg, XEaAt(4), XR[XCX]);
              If XExc >= 0 Then Exit;
              XSetZF(True);
            End
            Else
            Begin
              XWrL(XEaSeg, XEaOfs, Lo);
              XWrL(XEaSeg, XEaAt(4), Hi);
              If XExc >= 0 Then Exit;
              XR[XAX] := Lo; XR[XDX] := Hi;
              XSetZF(False);
            End;
          End;
    $C8..$CF :
          Begin                                                { BSWAP }
            V := XR[B And 7];
            XR[B And 7] := ((V Shr 24) And $FF) Or ((V Shr 8) And $FF00) Or ((V And $FF00) Shl 8) Or (V Shl 24);
          End;
  Else
    XFaultN(6);
  End;
End;

{ --- une instruction --- }
Procedure XStep;
Var B, Op, V, W, S, Sz, K, N, Sel, Ofs, T, Lv, Fp : LongInt; C, Pre : Boolean;
Begin
  XStartIp := XIp; XStartSp := XR[XSP];
  XSegOv := -1; XRep := 0;
  XOs32 := XCs32; XAs32 := XCs32;
  Pre := True;
  Repeat
    B := XFetchB;
    If XExc >= 0 Then Exit;
    { 8086 : 64h a 67h ne sont pas des prefixes (sauts 74h a 77h), F1h
      est un second LOCK }
    If XCpu86 And ((B = $F1) Or (B = $F0)) Then Continue;
    If XCpu86 And (B >= $64) And (B <= $67) Then Break;
    Case B Of
      $26 : XSegOv := XES;
      $2E : XSegOv := XCS;
      $36 : XSegOv := XSS;
      $3E : XSegOv := XDS;
      $64 : XSegOv := XFS;
      $65 : XSegOv := XGS;
      $66 : XOs32 := Not XCs32;
      $67 : XAs32 := Not XCs32;
      $F0 : ;
      $F2, $F3 : XRep := B;
    Else
      Pre := False;
    End;
  Until Not Pre;
  If XOs32 Then XOs := 4 Else XOs := 2;
  Sz := XOs;
  If XCpu86 Then
  Begin
    { codes du 8086 : 60h-6Fh sont des sauts conditionnels (70h-7Fh),
      C0h/C1h des RET, C8h/C9h des RETF, 0Fh est POP CS }
    Case B Of
      $60..$6F : B := B + $10;
      $C0 : B := $C2;
      $C1 : B := $C3;
      $C8 : B := $CA;
      $C9 : B := $CB;
      $0F : Begin
              V := XPop(2);
              If XExc >= 0 Then Exit;
              XSetReal(XCS, V);
              XShadow := True;
              Exit;
            End;
      $54 : Begin                                       { PUSH SP du 8086 }
              XPush((XR[XSP] - 2) And $FFFF, 2);
              Exit;
            End;
      $9C : Begin                                       { PUSHF : bits 12-15 a 1 }
              XPush((XFlags And $0FFF) Or $F000, 2);
              Exit;
            End;
      $D2, $D3 : Begin                                  { nombre non reduit modulo 32 }
                   If B = $D2 Then Sz := 1;
                   XModRM;
                   V := XGetRM(Sz);
                   If XExc >= 0 Then Exit;
                   N := XR[XCX] And $FF;
                   If N = 0 Then Exit;
                   While N > 0 Do
                   Begin
                     If N > 31 Then K := 31 Else K := N;
                     V := XShift(XRegF, V, K, Sz);
                     N := N - K;
                   End;
                   XSetRM(Sz, V);
                   Exit;
                 End;
      $8C, $8E : Begin                                  { registre de segment sur 2 bits }
                   XModRM;
                   S := XRegF And 3;
                   If B = $8C Then XSetRM(2, XSel[S])
                   Else
                   Begin
                     V := XGetRM(2);
                     If XExc >= 0 Then Exit;
                     XSetReal(S, V);
                     If S = XSS Then XShadow := True;
                   End;
                   Exit;
                 End;
    End;
  End;
  Case B Of
    $00..$05, $08..$0D, $10..$15, $18..$1D, $20..$25, $28..$2D, $30..$35, $38..$3D :
      Begin
        Op := (B Shr 3) And 7;
        Case B And 7 Of
          0, 1 :
            Begin
              If (B And 1) = 0 Then Sz := 1;
              XModRM;
              V := XGetRM(Sz);
              If XExc >= 0 Then Exit;
              V := XAlu(Op, V, XGetReg(XRegF, Sz), Sz);
              If Op <> 7 Then XSetRM(Sz, V);
            End;
          2, 3 :
            Begin
              If (B And 1) = 0 Then Sz := 1;
              XModRM;
              V := XGetRM(Sz);
              If XExc >= 0 Then Exit;
              V := XAlu(Op, XGetReg(XRegF, Sz), V, Sz);
              If Op <> 7 Then XSetReg(XRegF, Sz, V);
            End;
          4 : Begin
                V := XFetchB;
                If XExc >= 0 Then Exit;
                V := XAlu(Op, XR[XAX], V, 1);
                If Op <> 7 Then XSetR8(0, V);
              End;
        Else
          Begin
            V := XFetchV;
            If XExc >= 0 Then Exit;
            V := XAlu(Op, XR[XAX], V, Sz);
            If Op <> 7 Then XSetReg(XAX, Sz, V);
          End;
        End;
      End;
    $06 : XPush(XSel[XES], Sz);
    $0E : XPush(XSel[XCS], Sz);
    $16 : XPush(XSel[XSS], Sz);
    $1E : XPush(XSel[XDS], Sz);
    $07, $17, $1F :
      Begin
        V := XPop(Sz);
        If XExc >= 0 Then Exit;
        If B = $07 Then S := XES Else If B = $17 Then S := XSS Else S := XDS;
        If Not XLoadSeg(S, V) Then Begin XR[XSP] := XStartSp; Exit; End;
        If S = XSS Then XShadow := True;
      End;
    $0F : XOp0F;
    $27, $2F :
      Begin                                             { DAA / DAS }
        XFlagsSync;
        V := XR[XAX] And $FF; W := V;
        C := (XFl And FL_CF) <> 0;
        K := XFl And FL_AF;
        XFl := XFl And Not (FL_CF Or FL_AF);
        If ((V And $F) > 9) Or (K <> 0) Then
        Begin
          If B = $27 Then V := V + 6 Else V := V - 6;
          { retenue ou emprunt de cette correction : CF aussi }
          If (V > $FF) Or (V < 0) Then XFl := XFl Or FL_CF;
          XFl := XFl Or FL_AF;
        End;
        If (W > $99) Or C Then
        Begin
          If B = $27 Then V := V + $60 Else V := V - $60;
          XFl := XFl Or FL_CF;
        End;
        V := V And $FF;
        XSetR8(0, V);
        T := XFl And (FL_CF Or FL_AF);
        XLogic(V, 1);
        XFlagsSync;
        XFl := XFl Or T;
      End;
    $37, $3F :
      Begin                                             { AAA / AAS }
        XFlagsSync;
        If ((XR[XAX] And $F) > 9) Or ((XFl And FL_AF) <> 0) Then
        Begin
          If B = $37 Then
          Begin
            V := (XR[XAX] And $FFFF) + $106;
          End
          Else
          Begin
            { AX - 6 sur 16 bits, puis AH - 1 (comme le processeur) }
            V := ((XR[XAX] And $FFFF) - 6) And $FFFF;
            V := (V And $FF) Or (((((V Shr 8) And $FF) - 1) And $FF) Shl 8);
          End;
          XR[XAX] := (XR[XAX] And LongInt($FFFF0000)) Or (V And $FFFF);
          XFl := XFl Or FL_AF Or FL_CF;
        End
        Else XFl := XFl And Not (FL_AF Or FL_CF);
        XR[XAX] := XR[XAX] And LongInt($FFFFFF0F);
      End;
    $40..$47 : XSetReg(B And 7, Sz, XInc(XR[B And 7], Sz));
    $48..$4F : XSetReg(B And 7, Sz, XDec(XR[B And 7], Sz));
    $50..$57 : XPush(XR[B And 7], Sz);
    $58..$5F :
      Begin
        V := XPop(Sz);
        If XExc >= 0 Then Exit;
        XSetReg(B And 7, Sz, V);
      End;
    $60 : Begin                                         { PUSHA }
            T := XR[XSP];
            For K := 0 To 7 Do
            Begin
              If K = 4 Then XPush(T, Sz) Else XPush(XR[K], Sz);
              If XExc >= 0 Then Exit;
            End;
          End;
    $61 : Begin                                         { POPA }
            For K := 7 DownTo 0 Do
            Begin
              V := XPop(Sz);
              If XExc >= 0 Then Exit;
              If K <> 4 Then XSetReg(K, Sz, V);
            End;
          End;
    $62 : Begin                                         { BOUND }
            XModRM;
            If XMod = 3 Then Begin XFaultN(6); Exit; End;
            V := XRdSz(XEaSeg, XEaOfs, Sz); W := XRdSz(XEaSeg, XEaAt(Sz), Sz);
            If XExc >= 0 Then Exit;
            T := XSx(XGetReg(XRegF, Sz), Sz);
            If (T < XSx(V, Sz)) Or (T > XSx(W, Sz)) Then XFaultN(5);
          End;
    $63 : Begin                                         { ARPL }
            If Not XPM Or XV86 Then Begin XFaultN(6); Exit; End;
            XModRM;
            V := XGetRM(2);
            If XExc >= 0 Then Exit;
            W := XGetReg(XRegF, 2);
            If (V And 3) < (W And 3) Then
            Begin
              XSetRM(2, (V And $FFFC) Or (W And 3));
              XSetZF(True);
            End
            Else XSetZF(False);
          End;
    $68 : Begin V := XFetchV; If XExc < 0 Then XPush(V, Sz); End;
    $6A : Begin V := XFetchSB; If XExc < 0 Then XPush(V, Sz); End;
    $69, $6B :
      Begin                                             { IMUL Gv, Ev, I }
        XModRM;
        V := XGetRM(Sz);
        If XExc >= 0 Then Exit;
        If B = $6B Then W := XFetchSB Else W := XSx(XFetchV, Sz);
        If XExc >= 0 Then Exit;
        If Sz = 4 Then
        Begin
          XSMul(V, W);
          XR[XRegF] := XLo;
          C := Not (((XHi = 0) And (XLo >= 0)) Or ((XHi = -1) And (XLo < 0)));
          XLogic(XLo, 4);
        End
        Else
        Begin
          V := XSx(V, 2) * W;
          XSetReg(XRegF, 2, V);
          C := (V < -32768) Or (V > 32767);
          XLogic(V, 2);
        End;
        XSetCO(C, C);
      End;
    $6C : XString($6C, 1);
    $6D : XString($6C, Sz);
    $6E : XString($6E, 1);
    $6F : XString($6E, Sz);
    $70..$7F :
      Begin
        V := XFetchSB;
        If XExc >= 0 Then Exit;
        If XCond(B And 15) Then XJump(XIp + V);
      End;
    $80..$83 :
      Begin                                             { groupe 1 }
        If (B And 1) = 0 Then Sz := 1;
        XModRM;
        V := XGetRM(Sz);
        If XExc >= 0 Then Exit;
        If B = $81 Then W := XFetchV
        Else If B = $83 Then W := XFetchSB
        Else W := XFetchB;
        If XExc >= 0 Then Exit;
        V := XAlu(XRegF, V, W, Sz);
        If XRegF <> 7 Then XSetRM(Sz, V);
      End;
    $84, $85 :
      Begin                                             { TEST }
        If B = $84 Then Sz := 1;
        XModRM;
        V := XGetRM(Sz);
        If XExc >= 0 Then Exit;
        XLogic(V And XGetReg(XRegF, Sz), Sz);
      End;
    $86, $87 :
      Begin                                             { XCHG }
        If B = $86 Then Sz := 1;
        XModRM;
        V := XGetRM(Sz);
        If XExc >= 0 Then Exit;
        XSetRM(Sz, XGetReg(XRegF, Sz));
        If XExc >= 0 Then Exit;
        XSetReg(XRegF, Sz, V);
      End;
    $88..$8B :
      Begin                                             { MOV }
        If (B And 1) = 0 Then Sz := 1;
        XModRM;
        If (B And 2) = 0 Then XSetRM(Sz, XGetReg(XRegF, Sz))
        Else
        Begin
          V := XGetRM(Sz);
          If XExc >= 0 Then Exit;
          XSetReg(XRegF, Sz, V);
        End;
      End;
    $8C : Begin                                         { MOV Ew, Sreg }
            XModRM;
            If XRegF > 5 Then Begin XFaultN(6); Exit; End;
            If XMod = 3 Then XSetReg(XRm, Sz, XSel[XRegF]) Else XSetRM(2, XSel[XRegF]);
          End;
    $8D : Begin                                         { LEA }
            XModRM;
            If XMod = 3 Then Begin XFaultN(6); Exit; End;
            XSetReg(XRegF, Sz, XEaOfs);
          End;
    $8E : Begin                                         { MOV Sreg, Ew }
            XModRM;
            If (XRegF = XCS) Or (XRegF > 5) Then Begin XFaultN(6); Exit; End;
            V := XGetRM(2);
            If XExc >= 0 Then Exit;
            If XLoadSeg(XRegF, V) Then If XRegF = XSS Then XShadow := True;
          End;
    $8F : Begin                                         { POP Ev }
            V := XPop(Sz);
            If XExc >= 0 Then Exit;
            XModRM;
            If XExc >= 0 Then Exit;
            XSetRM(Sz, V);
          End;
    $90 : If XRep = $F3 Then ;                          { NOP, PAUSE }
    $91..$97 :
      Begin
        V := XGetReg(B And 7, Sz);
        XSetReg(B And 7, Sz, XR[XAX]);
        XSetReg(XAX, Sz, V);
      End;
    $98 : If XOs32 Then XR[XAX] := XSx(XR[XAX], 2)
          Else XR[XAX] := (XR[XAX] And LongInt($FFFF0000)) Or (XSx(XR[XAX], 1) And $FFFF);
    $99 : If XOs32 Then Begin If XR[XAX] < 0 Then XR[XDX] := -1 Else XR[XDX] := 0; End
          Else If (XR[XAX] And $8000) <> 0 Then XR[XDX] := XR[XDX] Or $FFFF
          Else XR[XDX] := XR[XDX] And LongInt($FFFF0000);
    $9A : Begin                                         { CALL ptr16:16/32 }
            Ofs := XFetchV; Sel := XFetchW;
            If XExc >= 0 Then Exit;
            XFarCall(Sel, Ofs, Sz);
          End;
    $9B : XFpuWait;
    $9C : Begin                                         { PUSHF }
            If XV86 And (((XFl Shr 12) And 3) <> 3) Then Begin XFault(13, 0); Exit; End;
            V := XFlags And Not (FL_VM Or FL_RF);
            XPush(V, Sz);
          End;
    $9D : Begin                                         { POPF }
            If XV86 And (((XFl Shr 12) And 3) <> 3) Then Begin XFault(13, 0); Exit; End;
            V := XPop(Sz);
            If XExc >= 0 Then Exit;
            XPopf(V, Sz);
          End;
    $9E : Begin                                         { SAHF }
            XFlagsSync;
            XFl := (XFl And Not $D5) Or ((XR[XAX] Shr 8) And $D5) Or 2;
          End;
    $9F : XSetR8(4, (XFlags And $D5) Or 2);             { LAHF }
    $A0..$A3 :
      Begin                                             { MOV accumulateur, moffs }
        If (B And 1) = 0 Then Sz := 1;
        If XAs32 Then Ofs := XFetchL Else Ofs := XFetchW;
        If XExc >= 0 Then Exit;
        If XSegOv >= 0 Then S := XSegOv Else S := XDS;
        If B < $A2 Then
        Begin
          V := XRdSz(S, Ofs, Sz);
          If XExc >= 0 Then Exit;
          XSetReg(XAX, Sz, V);
        End
        Else XWrSz(S, Ofs, Sz, XR[XAX]);
      End;
    $A4, $A6, $AA, $AC, $AE : XString(B, 1);
    $A5, $A7, $AB, $AD, $AF : XString(B - 1, Sz);
    $A8 : Begin V := XFetchB; If XExc < 0 Then XLogic(XR[XAX] And V, 1); End;
    $A9 : Begin V := XFetchV; If XExc < 0 Then XLogic(XR[XAX] And V, Sz); End;
    $B0..$B7 : Begin V := XFetchB; If XExc < 0 Then XSetR8(B And 7, V); End;
    $B8..$BF : Begin V := XFetchV; If XExc < 0 Then XSetReg(B And 7, Sz, V); End;
    $C0, $C1, $D0..$D3 :
      Begin                                             { groupe 2 }
        If (B And 1) = 0 Then Sz := 1;
        XModRM;
        V := XGetRM(Sz);
        If XExc >= 0 Then Exit;
        If B <= $C1 Then N := XFetchB Else If B <= $D1 Then N := 1 Else N := XR[XCX] And $FF;
        If XExc >= 0 Then Exit;
        If (N And $1F) = 0 Then Exit;
        V := XShift(XRegF, V, N, Sz);
        XSetRM(Sz, V);
      End;
    $C2, $C3 :
      Begin                                             { RET near }
        If B = $C2 Then N := XFetchW Else N := 0;
        V := XPop(Sz);
        If XExc >= 0 Then Exit;
        If XSs32 Then XR[XSP] := XR[XSP] + N
        Else XR[XSP] := (XR[XSP] And LongInt($FFFF0000)) Or ((XR[XSP] + N) And $FFFF);
        XJump(V);
      End;
    $C4, $C5 :
      Begin                                             { LES / LDS }
        XModRM;
        If XMod = 3 Then Begin XFaultN(6); Exit; End;
        V := XRdSz(XEaSeg, XEaOfs, Sz);
        W := XRdW(XEaSeg, XEaAt(Sz));
        If XExc >= 0 Then Exit;
        If B = $C4 Then S := XES Else S := XDS;
        If Not XLoadSeg(S, W) Then Exit;
        XSetReg(XRegF, Sz, V);
      End;
    $C6, $C7 :
      Begin                                             { MOV Ev, I }
        If B = $C6 Then Sz := 1;
        XModRM;
        If Sz = 1 Then V := XFetchB Else V := XFetchV;
        If XExc >= 0 Then Exit;
        XSetRM(Sz, V);
      End;
    $C8 : Begin                                         { ENTER }
            N := XFetchW; Lv := XFetchB And $1F;
            If XExc >= 0 Then Exit;
            XPush(XR[XBP], Sz);
            If XExc >= 0 Then Exit;
            Fp := XR[XSP];
            If Lv > 0 Then
            Begin
              T := XR[XBP];
              For K := 1 To Lv - 1 Do
              Begin
                If XSs32 Then T := T - Sz Else T := (T And LongInt($FFFF0000)) Or ((T - Sz) And $FFFF);
                If XSs32 Then V := XRdSz(XSS, T, Sz) Else V := XRdSz(XSS, T And $FFFF, Sz);
                If XExc >= 0 Then Exit;
                XPush(V, Sz);
                If XExc >= 0 Then Exit;
              End;
              XPush(Fp, Sz);
              If XExc >= 0 Then Exit;
            End;
            If XSs32 Then Begin XR[XBP] := Fp; XR[XSP] := XR[XSP] - N; End
            Else
            Begin
              XR[XBP] := (XR[XBP] And LongInt($FFFF0000)) Or (Fp And $FFFF);
              XR[XSP] := (XR[XSP] And LongInt($FFFF0000)) Or ((XR[XSP] - N) And $FFFF);
            End;
          End;
    $C9 : Begin                                         { LEAVE }
            T := XR[XSP];
            If XSs32 Then XR[XSP] := XR[XBP]
            Else XR[XSP] := (XR[XSP] And LongInt($FFFF0000)) Or (XR[XBP] And $FFFF);
            V := XPop(Sz);
            If XExc >= 0 Then Begin XR[XSP] := T; Exit; End;
            XSetReg(XBP, Sz, V);
          End;
    $CA, $CB :
      Begin                                             { RETF }
        If B = $CA Then N := XFetchW Else N := 0;
        If XExc >= 0 Then Exit;
        XFarRet(Sz, N);
      End;
    $CC, $CD, $CE :
      Begin                                             { INT3, INT n, INTO }
        If B = $CC Then N := 3
        Else If B = $CD Then N := XFetchB
        Else
        Begin
          If Not XCond(0) Then Exit;
          N := 4;
        End;
        If XExc >= 0 Then Exit;
        If XV86 And (((XFl Shr 12) And 3) <> 3) Then Begin XFault(13, 0); Exit; End;
        If XDeliver(N, 1, 0, False) Then ;
      End;
    $CF : XIret(Sz);
    $D4 : Begin                                         { AAM }
            N := XFetchB;
            If XExc >= 0 Then Exit;
            If N = 0 Then Begin XFaultN(0); Exit; End;
            V := XR[XAX] And $FF;
            W := ((V Div N) Shl 8) Or (V Mod N);
            XR[XAX] := (XR[XAX] And LongInt($FFFF0000)) Or W;
            XLogic(W, 1);
          End;
    $D5 : Begin                                         { AAD }
            N := XFetchB;
            If XExc >= 0 Then Exit;
            V := ((XR[XAX] And $FF) + ((XR[XAX] Shr 8) And $FF) * N) And $FF;
            XR[XAX] := (XR[XAX] And LongInt($FFFF0000)) Or V;
            XLogic(V, 1);
          End;
    $D6 : If XCF <> 0 Then XSetR8(0, $FF) Else XSetR8(0, 0);   { SALC }
    $D7 : Begin                                         { XLAT }
            If XSegOv >= 0 Then S := XSegOv Else S := XDS;
            If XAs32 Then Ofs := XR[XBX] + (XR[XAX] And $FF) Else Ofs := (XR[XBX] + (XR[XAX] And $FF)) And $FFFF;
            V := XRdB(S, Ofs);
            If XExc < 0 Then XSetR8(0, V);
          End;
    $D8..$DF : XFpuOp(B);
    $E0..$E3 :
      Begin                                             { LOOPNZ, LOOPZ, LOOP, JCXZ }
        V := XFetchSB;
        If XExc >= 0 Then Exit;
        If B = $E3 Then
        Begin
          If XAs32 Then C := XR[XCX] = 0 Else C := (XR[XCX] And $FFFF) = 0;
        End
        Else
        Begin
          If XAs32 Then Begin XR[XCX] := XR[XCX] - 1; C := XR[XCX] <> 0; End
          Else
          Begin
            XR[XCX] := (XR[XCX] And LongInt($FFFF0000)) Or ((XR[XCX] - 1) And $FFFF);
            C := (XR[XCX] And $FFFF) <> 0;
          End;
          If B = $E0 Then C := C And Not XCond(4)
          Else If B = $E1 Then C := C And XCond(4);
        End;
        If C Then XJump(XIp + V);
      End;
    $E4..$E7 :
      Begin
        N := XFetchB;
        If XExc >= 0 Then Exit;
        If (B And 1) = 0 Then Sz := 1;
        XInOut(N, Sz, B < $E6);
      End;
    $EC..$EF :
      Begin
        If (B And 1) = 0 Then Sz := 1;
        XInOut(XR[XDX] And $FFFF, Sz, B < $EE);
      End;
    $E8 : Begin                                         { CALL rel }
            V := XFetchV;
            If XExc >= 0 Then Exit;
            If Not XOs32 Then V := XSx(V, 2);
            XPush(XIp, Sz);
            If XExc >= 0 Then Exit;
            XJump(XIp + V);
          End;
    $E9 : Begin
            V := XFetchV;
            If XExc >= 0 Then Exit;
            If Not XOs32 Then V := XSx(V, 2);
            XJump(XIp + V);
          End;
    $EA : Begin                                         { JMP ptr }
            Ofs := XFetchV; Sel := XFetchW;
            If XExc >= 0 Then Exit;
            XFarJmp(Sel, Ofs);
          End;
    $EB : Begin
            V := XFetchSB;
            If XExc >= 0 Then Exit;
            XJump(XIp + V);
          End;
    $F1 : If XDeliver(1, 1, 0, False) Then ;            { ICEBP }
    $F4 : Begin                                         { HLT }
            If XPM And (XCpl <> 0) Then Begin XFault(13, 0); Exit; End;
            XHltReq := True;
          End;
    $F5 : Begin XFlagsSync; XFl := XFl Xor FL_CF; End;
    $F6, $F7 :
      Begin                                             { groupe 3 }
        If B = $F6 Then Sz := 1;
        XModRM;
        V := XGetRM(Sz);
        If XExc >= 0 Then Exit;
        Case XRegF Of
          0, 1 : Begin
                   If Sz = 1 Then W := XFetchB Else W := XFetchV;
                   If XExc < 0 Then XLogic(V And W, Sz);
                 End;
          2 : XSetRM(Sz, Not V);
          3 : XSetRM(Sz, XNeg(V, Sz));
          4 : Begin                                     { MUL }
                If Sz = 1 Then
                Begin
                  W := (XR[XAX] And $FF) * (V And $FF);
                  XR[XAX] := (XR[XAX] And LongInt($FFFF0000)) Or W;
                  C := W > $FF;
                  XLogic(W, 1);
                End
                Else If Sz = 2 Then
                Begin
                  XUMul(XR[XAX] And $FFFF, V And $FFFF);
                  W := XLo;
                  XR[XAX] := (XR[XAX] And LongInt($FFFF0000)) Or (W And $FFFF);
                  XR[XDX] := (XR[XDX] And LongInt($FFFF0000)) Or ((W Shr 16) And $FFFF);
                  C := (W And LongInt($FFFF0000)) <> 0;
                  XLogic(W, 2);
                End
                Else
                Begin
                  XUMul(XR[XAX], V);
                  XR[XAX] := XLo; XR[XDX] := XHi;
                  C := XHi <> 0;
                  XLogic(XLo, 4);
                End;
                XSetCO(C, C);
              End;
          5 : Begin                                     { IMUL }
                If Sz = 1 Then
                Begin
                  W := XSx(XR[XAX], 1) * XSx(V, 1);
                  XR[XAX] := (XR[XAX] And LongInt($FFFF0000)) Or (W And $FFFF);
                  C := (W < -128) Or (W > 127);
                  XLogic(W, 1);
                End
                Else If Sz = 2 Then
                Begin
                  W := XSx(XR[XAX], 2) * XSx(V, 2);
                  XR[XAX] := (XR[XAX] And LongInt($FFFF0000)) Or (W And $FFFF);
                  XR[XDX] := (XR[XDX] And LongInt($FFFF0000)) Or ((W Shr 16) And $FFFF);
                  C := (W < -32768) Or (W > 32767);
                  XLogic(W, 2);
                End
                Else
                Begin
                  XSMul(XR[XAX], V);
                  XR[XAX] := XLo; XR[XDX] := XHi;
                  C := Not (((XHi = 0) And (XLo >= 0)) Or ((XHi = -1) And (XLo < 0)));
                  XLogic(XLo, 4);
                End;
                XSetCO(C, C);
              End;
          6 : Begin                                     { DIV }
                If Sz = 1 Then
                Begin
                  V := V And $FF;
                  W := XR[XAX] And $FFFF;
                  If (V = 0) Or (W Div V > $FF) Then Begin XFaultN(0); Exit; End;
                  XR[XAX] := (XR[XAX] And LongInt($FFFF0000)) Or ((W Mod V) Shl 8) Or (W Div V);
                End
                Else If Sz = 2 Then
                Begin
                  V := V And $FFFF;
                  W := (XR[XAX] And $FFFF) Or ((XR[XDX] And $FFFF) Shl 16);
                  If Not XUDiv(0, W, V) Or XULt($FFFF, XLo) Then Begin XFaultN(0); Exit; End;
                  XR[XAX] := (XR[XAX] And LongInt($FFFF0000)) Or (XLo And $FFFF);
                  XR[XDX] := (XR[XDX] And LongInt($FFFF0000)) Or (XHi And $FFFF);
                End
                Else
                Begin
                  If Not XUDiv(XR[XDX], XR[XAX], V) Then Begin XFaultN(0); Exit; End;
                  XR[XAX] := XLo; XR[XDX] := XHi;
                End;
              End;
          7 : Begin                                     { IDIV }
                If Sz = 1 Then
                Begin
                  V := XSx(V, 1);
                  W := XSx(XR[XAX], 2);
                  If V = 0 Then Begin XFaultN(0); Exit; End;
                  T := W Div V;
                  If (T > 127) Or (T < -128) Then Begin XFaultN(0); Exit; End;
                  XR[XAX] := (XR[XAX] And LongInt($FFFF0000)) Or (((W Mod V) And $FF) Shl 8) Or (T And $FF);
                End
                Else If Sz = 2 Then
                Begin
                  V := XSx(V, 2);
                  W := (XR[XAX] And $FFFF) Or (XR[XDX] Shl 16);
                  If V = 0 Then Begin XFaultN(0); Exit; End;
                  If (W = LongInt($80000000)) And (V = -1) Then Begin XFaultN(0); Exit; End;
                  T := W Div V;
                  If (T > 32767) Or (T < -32768) Then Begin XFaultN(0); Exit; End;
                  XR[XAX] := (XR[XAX] And LongInt($FFFF0000)) Or (T And $FFFF);
                  XR[XDX] := (XR[XDX] And LongInt($FFFF0000)) Or ((W Mod V) And $FFFF);
                End
                Else
                Begin
                  If Not XSDiv(XR[XDX], XR[XAX], V) Then Begin XFaultN(0); Exit; End;
                  XR[XAX] := XLo; XR[XDX] := XHi;
                End;
              End;
        End;
      End;
    $F8 : Begin XFlagsSync; XFl := XFl And Not FL_CF; End;
    $F9 : Begin XFlagsSync; XFl := XFl Or FL_CF; End;
    $FA : If XIoplOk Then XFl := XFl And Not FL_IF;
    $FB : If XIoplOk Then
          Begin
            If (XFl And FL_IF) = 0 Then XShadow := True;
            XFl := XFl Or FL_IF;
          End;
    $FC : XFl := XFl And Not FL_DF;
    $FD : XFl := XFl Or FL_DF;
    $FE : Begin                                         { groupe 4 }
            XModRM;
            V := XGetRM(1);
            If XExc >= 0 Then Exit;
            If XRegF = 0 Then XSetRM(1, XInc(V, 1))
            Else If XRegF = 1 Then XSetRM(1, XDec(V, 1))
            Else XFaultN(6);
          End;
    $FF : Begin                                         { groupe 5 }
            XModRM;
            Case XRegF Of
              0, 1 :
                Begin
                  V := XGetRM(Sz);
                  If XExc >= 0 Then Exit;
                  If XRegF = 0 Then XSetRM(Sz, XInc(V, Sz)) Else XSetRM(Sz, XDec(V, Sz));
                End;
              2 : Begin                                 { CALL Ev }
                    V := XGetRM(Sz);
                    If XExc >= 0 Then Exit;
                    XPush(XIp, Sz);
                    If XExc >= 0 Then Exit;
                    XJump(V);
                  End;
              4 : Begin                                 { JMP Ev }
                    V := XGetRM(Sz);
                    If XExc >= 0 Then Exit;
                    XJump(V);
                  End;
              3, 5 :
                  Begin                                 { CALL / JMP m16:16/32 }
                    If XMod = 3 Then Begin XFaultN(6); Exit; End;
                    Ofs := XRdSz(XEaSeg, XEaOfs, Sz);
                    Sel := XRdW(XEaSeg, XEaAt(Sz));
                    If XExc >= 0 Then Exit;
                    If XRegF = 3 Then XFarCall(Sel, Ofs, Sz) Else XFarJmp(Sel, Ofs);
                  End;
              6 : Begin                                 { PUSH Ev }
                    V := XGetRM(Sz);
                    If XExc >= 0 Then Exit;
                    XPush(V, Sz);
                  End;
            Else
              XFaultN(6);
            End;
          End;
  Else
    XFaultN(6);
  End;
End;
{ ---- TOOLS/X86/x4_fpu.pas ---- }
{ ==================================================================== }
{ Emulateur x86 - x4 : coprocesseur x87                                 }
{ ==================================================================== }
{ Les huit registres sont des Double (53 bits de mantisse au lieu de
  64) ; les formats de la memoire (reels de 32, 64 et 80 bits, entiers
  de 16, 32 et 64 bits, DCB) sont convertis exactement quand c'est
  possible. Les exceptions du x87 sont masquees (resultats NaN, infinis),
  comme le fait la configuration par defaut (mot de controle 037Fh). }

Var
  XFpR : Array[0..7] Of Double;     { registres physiques }
  XFpE : Array[0..7] Of Boolean;    { vide }
  XFpTop, XFpCw, XFpSw : LongInt;
  XFpTmp : Double;
  XFpLo, XFpHi : LongInt;           { echange 64 bits }

Function XDBits(Lo, Hi : LongInt) : Double;
Var D : Double;
Begin
  PXL(LongInt(@D))^ := Lo;
  PXL(LongInt(@D) + 4)^ := Hi;
  XDBits := D;
End;

Procedure XDSplit(D : Double);
Begin
  XFpTmp := D;
  XFpLo := PXL(LongInt(@XFpTmp))^;
  XFpHi := PXL(LongInt(@XFpTmp) + 4)^;
End;

Function XNan : Double;
Begin
  XNan := XDBits(0, LongInt($FFF80000));
End;

Function XIsNan(D : Double) : Boolean;
Begin
  XDSplit(D);
  XIsNan := ((XFpHi And $7FF00000) = $7FF00000) And (((XFpHi And $FFFFF) <> 0) Or (XFpLo <> 0));
End;

Procedure XFpInit;
Var K : LongInt;
Begin
  XFpCw := $37F; XFpSw := 0; XFpTop := 0;
  For K := 0 To 7 Do Begin XFpE[K] := True; XFpR[K] := 0; End;
End;

Function XSt(I : LongInt) : Double;
Begin
  XSt := XFpR[(XFpTop + I) And 7];
End;

Procedure XStSet(I : LongInt; D : Double);
Begin
  XFpR[(XFpTop + I) And 7] := D;
  XFpE[(XFpTop + I) And 7] := False;
End;

Procedure XFpPush(D : Double);
Begin
  XFpTop := (XFpTop - 1) And 7;
  If Not XFpE[XFpTop] Then
  Begin
    XFpSw := XFpSw Or $241;          { debordement de pile : IE, SF, C1 }
    D := XNan;
  End;
  XFpR[XFpTop] := D;
  XFpE[XFpTop] := False;
End;

Procedure XFpPop;
Begin
  XFpE[XFpTop] := True;
  XFpTop := (XFpTop + 1) And 7;
End;

{ --- conversions de la memoire --- }
Function XF32(V : LongInt) : Double;
Var Ex, Fr, Hi, Lo : LongInt;
Begin
  Ex := (V Shr 23) And $FF; Fr := V And $7FFFFF;
  If Ex = 0 Then
  Begin
    { zero ou denormal : valeur exacte par calcul }
    If Fr = 0 Then Hi := 0 Else
    Begin
      XFpTmp := Fr * 1.4012984643248170709E-45;
      If V < 0 Then XFpTmp := -XFpTmp;
      XF32 := XFpTmp;
      Exit;
    End;
    Lo := 0;
  End
  Else If Ex = $FF Then
  Begin
    Hi := $7FF00000 Or (Fr Shr 3); Lo := Fr Shl 29;
  End
  Else
  Begin
    Hi := ((Ex - 127 + 1023) Shl 20) Or (Fr Shr 3); Lo := Fr Shl 29;
  End;
  If V < 0 Then Hi := Hi Or LongInt($80000000);
  XF32 := XDBits(Lo, Hi);
End;

Function XToF32(D : Double) : LongInt;
Var S : Single;
Begin
  S := D;
  XToF32 := PXL(LongInt(@S))^;
End;

{ reel de 80 bits a l'adresse lineaire A }
Function XF80(A : LongInt) : Double;
Var MLo, MHi, Ex, Sg, E, Hi, Lo : LongInt;
Begin
  MLo := XLRdL(A); MHi := XLRdL(A + 4); Ex := XLRdW(A + 8);
  Sg := Ex And $8000; Ex := Ex And $7FFF;
  If (Ex = 0) And (MLo = 0) And (MHi = 0) Then
  Begin
    If Sg <> 0 Then XF80 := XDBits(0, LongInt($80000000)) Else XF80 := 0;
    Exit;
  End;
  If Ex = $7FFF Then
  Begin
    If ((MHi And $7FFFFFFF) = 0) And (MLo = 0) Then Hi := $7FF00000 Else Hi := $7FF80000;
    If Sg <> 0 Then Hi := Hi Or LongInt($80000000);
    XF80 := XDBits(0, Hi);
    Exit;
  End;
  { normalisation (bit entier explicite) }
  While (MHi >= 0) And ((MHi <> 0) Or (MLo <> 0)) Do
  Begin
    MHi := (MHi Shl 1) Or ((MLo Shr 31) And 1);
    MLo := MLo Shl 1;
    Dec(Ex);
  End;
  E := Ex - 16383 + 1023;
  If E >= $7FF Then
  Begin
    Hi := $7FF00000;
    If Sg <> 0 Then Hi := Hi Or LongInt($80000000);
    XF80 := XDBits(0, Hi);
    Exit;
  End;
  If E <= 0 Then
  Begin
    XF80 := 0;
    Exit;
  End;
  { 52 bits de fraction : MHi bits 30..0 et MLo bits 31..11 }
  Hi := (E Shl 20) Or ((MHi Shr 11) And $FFFFF);
  Lo := (MHi Shl 21) Or ((MLo Shr 11) And $1FFFFF);
  If Sg <> 0 Then Hi := Hi Or LongInt($80000000);
  XF80 := XDBits(Lo, Hi);
End;

Procedure XToF80(A : LongInt; D : Double);
Var Hi, Lo, Ex, Sg, MHi, MLo : LongInt;
Begin
  XDSplit(D);
  Hi := XFpHi; Lo := XFpLo;
  Sg := 0;
  If Hi < 0 Then Sg := $8000;
  Ex := (Hi Shr 20) And $7FF;
  If (Ex = 0) And ((Hi And $FFFFF) = 0) And (Lo = 0) Then
  Begin
    MHi := 0; MLo := 0; Ex := 0;
  End
  Else If Ex = $7FF Then
  Begin
    MHi := LongInt($80000000) Or ((Hi And $FFFFF) Shl 11) Or ((Lo Shr 21) And $7FF);
    MLo := Lo Shl 11;
    Ex := $7FFF;
  End
  Else If Ex = 0 Then
  Begin
    { denormal du Double : normalise }
    MHi := ((Hi And $FFFFF) Shl 11) Or ((Lo Shr 21) And $7FF);
    MLo := Lo Shl 11;
    Ex := 1 - 1023 + 16383;
    While MHi >= 0 Do
    Begin
      MHi := (MHi Shl 1) Or ((MLo Shr 31) And 1);
      MLo := MLo Shl 1;
      Dec(Ex);
    End;
  End
  Else
  Begin
    MHi := LongInt($80000000) Or ((Hi And $FFFFF) Shl 11) Or ((Lo Shr 21) And $7FF);
    MLo := Lo Shl 11;
    Ex := Ex - 1023 + 16383;
  End;
  XLWrL(A, MLo); XLWrL(A + 4, MHi); XLWrW(A + 8, Ex Or Sg);
End;

{ partie entiere vers moins l'infini }
Function XFloor(D : Double) : Double;
Var T : Double;
Begin
  T := Int(D);
  If T > D Then T := T - 1;
  XFloor := T;
End;

{ arrondi selon le mot de controle (RC) }
Function XRound(D : Double) : Double;
Var F, R : Double;
Begin
  If XIsNan(D) Then Begin XRound := D; Exit; End;
  If (D > 4.5E15) Or (D < -4.5E15) Then Begin XRound := D; Exit; End;
  Case (XFpCw Shr 10) And 3 Of
    0 : Begin
          F := XFloor(D);
          R := D - F;
          If (R > 0.5) Or ((R = 0.5) And (Frac(F / 2) <> 0)) Then F := F + 1;
          XRound := F;
        End;
    1 : XRound := XFloor(D);
    2 : XRound := -XFloor(-D);
  Else
    XRound := Int(D);
  End;
End;

{ entier signe de 32 bits (indefini 80000000h hors bornes) }
Function XToI32(D : Double) : LongInt;
Begin
  D := XRound(D);
  If XIsNan(D) Or (D > 2147483647.0) Or (D < -2147483648.0) Then XToI32 := LongInt($80000000)
  Else XToI32 := Trunc(D);
End;

{ entier de 64 bits -> XFpLo, XFpHi }
Procedure XToI64(D : Double);
Var H, L : Double;
Begin
  D := XRound(D);
  If XIsNan(D) Or (D >= 9.2233720368547758E18) Or (D < -9.2233720368547758E18) Then
  Begin
    XFpLo := 0; XFpHi := LongInt($80000000);
    Exit;
  End;
  H := XFloor(D / 4294967296.0);
  L := D - H * 4294967296.0;
  If L >= 2147483648.0 Then L := L - 4294967296.0;
  XFpHi := Trunc(H);
  XFpLo := Trunc(L);
End;

Function XFromI64(Lo, Hi : LongInt) : Double;
Var L : Double;
Begin
  L := Lo;
  If Lo < 0 Then L := L + 4294967296.0;
  XFromI64 := Hi * 4294967296.0 + L;
End;

{ --- operations --- }
Function XArith(Op : LongInt; A, B : Double) : Double;
Begin
  Case Op Of
    0 : XArith := A + B;
    1 : XArith := A * B;
    4 : XArith := A - B;
    5 : XArith := B - A;
    6 : If B = 0 Then
        Begin
          If A = 0 Then XArith := XNan
          Else If (A < 0) <> (PXL(LongInt(@B) + 4)^ < 0) Then XArith := XDBits(0, LongInt($FFF00000))
          Else XArith := XDBits(0, $7FF00000);
          XFpSw := XFpSw Or 4;
        End
        Else XArith := A / B;
  Else
    If A = 0 Then
    Begin
      If B = 0 Then XArith := XNan
      Else If (B < 0) <> (PXL(LongInt(@A) + 4)^ < 0) Then XArith := XDBits(0, LongInt($FFF00000))
      Else XArith := XDBits(0, $7FF00000);
      XFpSw := XFpSw Or 4;
    End
    Else XArith := B / A;
  End;
End;

{ codes de condition d'une comparaison (C3 C2 C0) }
Procedure XFCom(A, B : Double);
Begin
  XFpSw := XFpSw And Not $4500;
  If XIsNan(A) Or XIsNan(B) Then XFpSw := XFpSw Or $4500
  Else If A < B Then XFpSw := XFpSw Or $100
  Else If A = B Then XFpSw := XFpSw Or $4000;
End;

{ FCOMI : ZF, PF, CF }
Procedure XFComI(A, B : Double);
Begin
  XFlagsSync;
  XFl := XFl And Not (FL_ZF Or FL_PF Or FL_CF Or FL_OF Or FL_SF Or FL_AF);
  If XIsNan(A) Or XIsNan(B) Then XFl := XFl Or FL_ZF Or FL_PF Or FL_CF
  Else If A < B Then XFl := XFl Or FL_CF
  Else If A = B Then XFl := XFl Or FL_ZF;
End;

Function XArcTan2(Y, X : Double) : Double;
Begin
  If X > 0 Then XArcTan2 := ArcTan(Y / X)
  Else If X < 0 Then
  Begin
    If Y >= 0 Then XArcTan2 := ArcTan(Y / X) + Pi Else XArcTan2 := ArcTan(Y / X) - Pi;
  End
  Else If Y > 0 Then XArcTan2 := Pi / 2
  Else If Y < 0 Then XArcTan2 := -Pi / 2
  Else XArcTan2 := 0;
End;

Function XLog2(D : Double) : Double;
Begin
  If XIsNan(D) Or (D < 0) Then XLog2 := XNan
  Else If D = 0 Then XLog2 := XDBits(0, LongInt($FFF00000))
  Else XLog2 := Ln(D) / Ln(2.0);
End;

{ mot d'etiquettes (2 bits par registre) }
Function XFpTags : LongInt;
Var K, T, D : LongInt;
Begin
  T := 0;
  For K := 0 To 7 Do
  Begin
    If XFpE[K] Then D := 3
    Else If XFpR[K] = 0 Then D := 1
    Else If XIsNan(XFpR[K]) Then D := 2
    Else D := 0;
    T := T Or (D Shl (K * 2));
  End;
  XFpTags := T;
End;

Function XFpStatus : LongInt;
Begin
  XFpStatus := (XFpSw And $C7FF) Or (XFpTop Shl 11);
End;

{ FNSTENV / FLDENV (Sz32 : format de 28 octets, sinon 14) }
Procedure XFpEnvSave(Seg, Ofs : LongInt; Sz32 : Boolean);
Begin
  If Sz32 Then
  Begin
    XWrL(Seg, Ofs, XFpCw Or LongInt($FFFF0000));
    XWrL(Seg, Ofs + 4, XFpStatus Or LongInt($FFFF0000));
    XWrL(Seg, Ofs + 8, XFpTags Or LongInt($FFFF0000));
    XWrL(Seg, Ofs + 12, 0); XWrL(Seg, Ofs + 16, 0);
    XWrL(Seg, Ofs + 20, 0); XWrL(Seg, Ofs + 24, LongInt($FFFF0000));
  End
  Else
  Begin
    XWrW(Seg, Ofs, XFpCw); XWrW(Seg, Ofs + 2, XFpStatus); XWrW(Seg, Ofs + 4, XFpTags);
    XWrW(Seg, Ofs + 6, 0); XWrW(Seg, Ofs + 8, 0); XWrW(Seg, Ofs + 10, 0); XWrW(Seg, Ofs + 12, 0);
  End;
End;

Procedure XFpEnvLoad(Seg, Ofs : LongInt; Sz32 : Boolean);
Var Cw, Sw, Tw, K : LongInt;
Begin
  If Sz32 Then
  Begin
    Cw := XRdL(Seg, Ofs); Sw := XRdL(Seg, Ofs + 4); Tw := XRdL(Seg, Ofs + 8);
  End
  Else
  Begin
    Cw := XRdW(Seg, Ofs); Sw := XRdW(Seg, Ofs + 2); Tw := XRdW(Seg, Ofs + 4);
  End;
  If XExc >= 0 Then Exit;
  XFpCw := Cw And $FFFF; XFpSw := Sw And $FFFF;
  XFpTop := (XFpSw Shr 11) And 7;
  For K := 0 To 7 Do XFpE[K] := ((Tw Shr (K * 2)) And 3) = 3;
End;

Procedure XFpuWait;
Begin
  If ((XCr0 And 8) <> 0) And ((XCr0 And 2) <> 0) Then XFaultN(7);
End;

{ --- instruction D8 a DF --- }
Procedure XFpuOp(B : LongInt);
Var Op, I, V, W, K, Lin, Sz : LongInt; D, E : Double; Sz32 : Boolean;
Begin
  If (XCr0 And $C) <> 0 Then
  Begin
    { EM (pas de coprocesseur) ou TS (changement de tache) : #NM }
    XFaultN(7);
    Exit;
  End;
  XModRM;
  If XExc >= 0 Then Exit;
  Op := XRegF;
  If XMod <> 3 Then
  Begin
    Lin := XBase[XEaSeg] + XEaOfs;
    Case B Of
      $D8, $DA, $DC, $DE :
        Begin
          Case B Of
            $D8 : D := XF32(XRdL(XEaSeg, XEaOfs));
            $DA : D := XRdL(XEaSeg, XEaOfs);
            $DC : D := XDBits(XRdL(XEaSeg, XEaOfs), XRdL(XEaSeg, XEaAt(4)));
          Else
            D := XSx(XRdW(XEaSeg, XEaOfs), 2);
          End;
          If XExc >= 0 Then Exit;
          If (Op = 2) Or (Op = 3) Then
          Begin
            XFCom(XSt(0), D);
            If Op = 3 Then XFpPop;
          End
          Else XStSet(0, XArith(Op, XSt(0), D));
        End;
      $D9 :
        Case Op Of
          0 : Begin
                V := XRdL(XEaSeg, XEaOfs);
                If XExc < 0 Then XFpPush(XF32(V));
              End;
          2, 3 :
              Begin
                XWrL(XEaSeg, XEaOfs, XToF32(XSt(0)));
                If (XExc < 0) And (Op = 3) Then XFpPop;
              End;
          4 : XFpEnvLoad(XEaSeg, XEaOfs, XOs32);
          5 : Begin
                V := XRdW(XEaSeg, XEaOfs);
                If XExc < 0 Then XFpCw := V;
              End;
          6 : XFpEnvSave(XEaSeg, XEaOfs, XOs32);
          7 : XWrW(XEaSeg, XEaOfs, XFpCw);
        Else
          XFaultN(6);
        End;
      $DB :
        Case Op Of
          0 : Begin
                V := XRdL(XEaSeg, XEaOfs);
                If XExc < 0 Then XFpPush(V);
              End;
          1, 2, 3 :
              Begin
                If Op = 1 Then
                Begin
                  K := XFpCw; XFpCw := XFpCw Or $C00;
                  V := XToI32(XSt(0));
                  XFpCw := K;
                End
                Else V := XToI32(XSt(0));
                XWrL(XEaSeg, XEaOfs, V);
                If (XExc < 0) And (Op <> 2) Then XFpPop;
              End;
          5 : Begin
                D := XF80(Lin);
                If XExc < 0 Then XFpPush(D);
              End;
          7 : Begin
                If Not XLWrOk(Lin, 10) Then Exit;
                XToF80(Lin, XSt(0));
                If XExc < 0 Then XFpPop;
              End;
        Else
          XFaultN(6);
        End;
      $DD :
        Case Op Of
          0 : Begin
                V := XRdL(XEaSeg, XEaOfs); W := XRdL(XEaSeg, XEaAt(4));
                If XExc < 0 Then XFpPush(XDBits(V, W));
              End;
          1, 2, 3 :
              Begin
                If Op = 1 Then
                Begin
                  K := XFpCw; XFpCw := XFpCw Or $C00;
                  XToI64(XSt(0));
                  XFpCw := K;
                End
                Else XDSplit(XSt(0));
                If Not XLWrOk(Lin, 8) Then Exit;
                XWrL(XEaSeg, XEaOfs, XFpLo); XWrL(XEaSeg, XEaAt(4), XFpHi);
                If (XExc < 0) And (Op <> 2) Then XFpPop;
              End;
          4 : Begin                                     { FRSTOR }
                XFpEnvLoad(XEaSeg, XEaOfs, XOs32);
                If XExc >= 0 Then Exit;
                If XOs32 Then K := 28 Else K := 14;
                For I := 0 To 7 Do
                Begin
                  D := XF80(XBase[XEaSeg] + XEaAt(K + I * 10));
                  If XExc >= 0 Then Exit;
                  XFpR[(XFpTop + I) And 7] := D;
                End;
              End;
          6 : Begin                                     { FNSAVE }
                If XOs32 Then K := 28 Else K := 14;
                If Not XLWrOk(Lin, K + 80) Then Exit;
                XFpEnvSave(XEaSeg, XEaOfs, XOs32);
                For I := 0 To 7 Do XToF80(XBase[XEaSeg] + XEaAt(K + I * 10), XSt(I));
                If XExc < 0 Then XFpInit;
              End;
          7 : XWrW(XEaSeg, XEaOfs, XFpStatus);
        Else
          XFaultN(6);
        End;
      $DF :
        Case Op Of
          0 : Begin
                V := XRdW(XEaSeg, XEaOfs);
                If XExc < 0 Then XFpPush(XSx(V, 2));
              End;
          1, 2, 3 :
              Begin
                If Op = 1 Then
                Begin
                  K := XFpCw; XFpCw := XFpCw Or $C00;
                  V := XToI32(XSt(0));
                  XFpCw := K;
                End
                Else V := XToI32(XSt(0));
                If (V > 32767) Or (V < -32768) Then V := $8000;
                XWrW(XEaSeg, XEaOfs, V);
                If (XExc < 0) And (Op <> 2) Then XFpPop;
              End;
          4 : Begin                                     { FBLD }
                D := 0; E := 1;
                For I := 0 To 8 Do
                Begin
                  V := XLRdB(Lin + I);
                  D := D + (V And 15) * E; E := E * 10;
                  D := D + ((V Shr 4) And 15) * E; E := E * 10;
                End;
                If (XLRdB(Lin + 9) And $80) <> 0 Then D := -D;
                If XExc < 0 Then XFpPush(D);
              End;
          5 : Begin
                V := XRdL(XEaSeg, XEaOfs); W := XRdL(XEaSeg, XEaAt(4));
                If XExc < 0 Then XFpPush(XFromI64(V, W));
              End;
          6 : Begin                                     { FBSTP }
                If Not XLWrOk(Lin, 10) Then Exit;
                D := XRound(XSt(0));
                If D < 0 Then Begin K := $80; D := -D; End Else K := 0;
                For I := 0 To 8 Do
                Begin
                  E := XFloor(D / 100);
                  V := Trunc(D - E * 100);
                  XLWrB(Lin + I, (V Mod 10) Or ((V Div 10) Shl 4));
                  D := E;
                End;
                XLWrB(Lin + 9, K);
                If XExc < 0 Then XFpPop;
              End;
          7 : Begin
                XToI64(XSt(0));
                If Not XLWrOk(Lin, 8) Then Exit;
                XWrL(XEaSeg, XEaOfs, XFpLo); XWrL(XEaSeg, XEaAt(4), XFpHi);
                If XExc < 0 Then XFpPop;
              End;
        Else
          XFaultN(6);
        End;
    End;
    Exit;
  End;
  { formes registre }
  I := XRm;
  Case B Of
    $D8 : If (Op = 2) Or (Op = 3) Then
          Begin
            XFCom(XSt(0), XSt(I));
            If Op = 3 Then XFpPop;
          End
          Else XStSet(0, XArith(Op, XSt(0), XSt(I)));
    $DC : If (Op = 2) Or (Op = 3) Then
          Begin
            XFCom(XSt(0), XSt(I));
            If Op = 3 Then XFpPop;
          End
          Else
          Begin
            If Op >= 4 Then Op := Op Xor 1;
            XStSet(I, XArith(Op, XSt(I), XSt(0)));
          End;
    $DE : If Op = 3 Then
          Begin
            If I = 1 Then
            Begin
              XFCom(XSt(0), XSt(1));
              XFpPop; XFpPop;
            End
            Else XFaultN(6);
          End
          Else If Op = 2 Then
          Begin
            XFCom(XSt(0), XSt(I));
            XFpPop;
          End
          Else
          Begin
            If Op >= 4 Then Op := Op Xor 1;
            XStSet(I, XArith(Op, XSt(I), XSt(0)));
            XFpPop;
          End;
    $D9 :
      Case Op Of
        0 : XFpPush(XSt(I));
        1 : Begin
              D := XSt(0); XStSet(0, XSt(I)); XStSet(I, D);
            End;
        2 : ;                                           { FNOP }
        3 : Begin XStSet(I, XSt(0)); XFpPop; End;       { FSTP1 (non documentee) }
        4 : Case I Of
              0 : XStSet(0, -XSt(0));
              1 : XStSet(0, Abs(XSt(0)));
              4 : XFCom(XSt(0), 0);
              5 : Begin                                 { FXAM }
                    XFpSw := XFpSw And Not $4700;
                    K := (XFpTop) And 7;
                    D := XSt(0);
                    XDSplit(D);
                    If XFpHi < 0 Then XFpSw := XFpSw Or $200;
                    If XFpE[K] Then XFpSw := XFpSw Or $4100
                    Else If XIsNan(D) Then XFpSw := XFpSw Or $100
                    Else If (XFpHi And $7FF00000) = $7FF00000 Then XFpSw := XFpSw Or $500
                    Else If D = 0 Then XFpSw := XFpSw Or $4000
                    Else If (XFpHi And $7FF00000) = 0 Then XFpSw := XFpSw Or $4400
                    Else XFpSw := XFpSw Or $400;
                  End;
            Else
              XFaultN(6);
            End;
        5 : Case I Of
              0 : XFpPush(1);
              1 : XFpPush(3.3219280948873623479);
              2 : XFpPush(1.4426950408889634074);
              3 : XFpPush(Pi);
              4 : XFpPush(0.30102999566398119521);
              5 : XFpPush(0.69314718055994530942);
              6 : XFpPush(0);
            Else
              XFaultN(6);
            End;
        6 : Case I Of
              0 : XStSet(0, Exp(XSt(0) * 0.69314718055994530942) - 1);           { F2XM1 }
              1 : Begin XStSet(1, XSt(1) * XLog2(XSt(0))); XFpPop; End;          { FYL2X }
              2 : Begin                                                           { FPTAN }
                    D := XSt(0);
                    XStSet(0, Sin(D) / Cos(D));
                    XFpPush(1);
                    XFpSw := XFpSw And Not $400;
                  End;
              3 : Begin XStSet(1, XArcTan2(XSt(1), XSt(0))); XFpPop; End;        { FPATAN }
              4 : Begin                                                           { FXTRACT }
                    D := XSt(0);
                    If D = 0 Then
                    Begin
                      XStSet(0, XDBits(0, LongInt($FFF00000)));
                      XFpPush(D);
                    End
                    Else
                    Begin
                      XDSplit(D);
                      K := ((XFpHi Shr 20) And $7FF) - 1023;
                      XStSet(0, K);
                      XFpPush(XDBits(XFpLo, (XFpHi And LongInt($800FFFFF)) Or $3FF00000));
                    End;
                  End;
              5 :
                  Begin                                                           { FPREM1 }
                    D := XSt(0); E := XSt(1);
                    If E = 0 Then XStSet(0, XNan)
                    Else
                    Begin
                      XFpTmp := D / E;
                      W := XFpCw; XFpCw := XFpCw And Not $C00;
                      XFpTmp := XRound(XFpTmp);
                      XFpCw := W;
                      XStSet(0, D - XFpTmp * E);
                      K := Trunc(Abs(XFpTmp) - XFloor(Abs(XFpTmp) / 8) * 8);
                      XFpSw := XFpSw And Not $4700;
                      If (K And 1) <> 0 Then XFpSw := XFpSw Or $200;
                      If (K And 2) <> 0 Then XFpSw := XFpSw Or $4000;
                      If (K And 4) <> 0 Then XFpSw := XFpSw Or $100;
                    End;
                  End;
              6 : XFpTop := (XFpTop - 1) And 7;
              7 : XFpTop := (XFpTop + 1) And 7;
            End;
        7 : Case I Of
              0 : Begin                                                           { FPREM }
                    D := XSt(0); E := XSt(1);
                    If E = 0 Then XStSet(0, XNan)
                    Else
                    Begin
                      XFpTmp := Int(D / E);
                      XStSet(0, D - XFpTmp * E);
                      K := Trunc(Abs(XFpTmp) - XFloor(Abs(XFpTmp) / 8) * 8);
                      XFpSw := XFpSw And Not $4700;
                      If (K And 1) <> 0 Then XFpSw := XFpSw Or $200;
                      If (K And 2) <> 0 Then XFpSw := XFpSw Or $4000;
                      If (K And 4) <> 0 Then XFpSw := XFpSw Or $100;
                    End;
                  End;
              1 : Begin XStSet(1, XSt(1) * XLog2(XSt(0) + 1)); XFpPop; End;      { FYL2XP1 }
              2 : If XSt(0) < 0 Then XStSet(0, XNan) Else XStSet(0, Sqrt(XSt(0)));
              3 : Begin                                                           { FSINCOS }
                    D := XSt(0);
                    XStSet(0, Sin(D));
                    XFpPush(Cos(D));
                    XFpSw := XFpSw And Not $400;
                  End;
              4 : XStSet(0, XRound(XSt(0)));
              5 : Begin                                                           { FSCALE }
                    D := XSt(1);
                    If (D > 3000) Then D := 3000 Else If D < -3000 Then D := -3000;
                    K := Trunc(D);
                    E := XSt(0);
                    While K > 0 Do Begin E := E * 2; Dec(K); End;
                    While K < 0 Do Begin E := E / 2; Inc(K); End;
                    XStSet(0, E);
                  End;
              6 : Begin XStSet(0, Sin(XSt(0))); XFpSw := XFpSw And Not $400; End;
              7 : Begin XStSet(0, Cos(XSt(0))); XFpSw := XFpSw And Not $400; End;
            End;
      End;
    $DA : If (Op = 5) And (I = 1) Then
          Begin
            XFCom(XSt(0), XSt(1));
            XFpPop; XFpPop;
          End
          Else If Op < 4 Then
          Begin
            { FCMOVB, FCMOVE, FCMOVBE, FCMOVU }
            Case Op Of
              0 : W := 2; 1 : W := 4; 2 : W := 6;
            Else
              W := $A;
            End;
            If XCond(W) Then XStSet(0, XSt(I));
          End
          Else XFaultN(6);
    $DB : If Op < 4 Then
          Begin
            Case Op Of
              0 : W := 3; 1 : W := 5; 2 : W := 7;
            Else
              W := $B;
            End;
            If XCond(W) Then XStSet(0, XSt(I));
          End
          Else If Op = 4 Then
          Begin
            Case I Of
              2 : XFpSw := XFpSw And $7F00;             { FNCLEX }
              3 : XFpInit;                              { FNINIT }
              0, 1, 4 : ;
            Else
              XFaultN(6);
            End;
          End
          Else If (Op = 5) Or (Op = 6) Then XFComI(XSt(0), XSt(I))
          Else XFaultN(6);
    $DD : Case Op Of
            0 : XFpE[(XFpTop + I) And 7] := True;       { FFREE }
            1 : Begin D := XSt(0); XStSet(0, XSt(I)); XStSet(I, D); End;
            2 : XStSet(I, XSt(0));
            3 : Begin XStSet(I, XSt(0)); XFpPop; End;
            4 : XFCom(XSt(0), XSt(I));
            5 : Begin XFCom(XSt(0), XSt(I)); XFpPop; End;
          Else
            XFaultN(6);
          End;
    $DF : If (Op = 4) And (I = 0) Then XSetReg(XAX, 2, XFpStatus)
          Else If (Op = 5) Or (Op = 6) Then
          Begin
            XFComI(XSt(0), XSt(I));
            XFpPop;
          End
          Else If Op = 0 Then
          Begin
            XFpE[(XFpTop + I) And 7] := True;
            XFpPop;
          End
          Else If (Op = 1) Then
          Begin
            D := XSt(0); XStSet(0, XSt(I)); XStSet(I, D);
          End
          Else If (Op = 2) Or (Op = 3) Then
          Begin
            XStSet(I, XSt(0)); XFpPop;
          End
          Else XFaultN(6);
  End;
End;
{ ---- TOOLS/X86/x5_run.pas ---- }
{ ==================================================================== }
{ Emulateur x86 - x5 : execution d'une tranche (cadre de KrnVirt)       }
{ ==================================================================== }
{ XRun(cadre) suit le contrat de KrnVirt(2, cadre) d'OS2-Zero : les
  registres generaux, EIP et EFLAGS sont repris du cadre a chaque appel ;
  les segments seulement si le bit 0 de fSET est mis (mode reel : base =
  selecteur * 16) ; le bit 2 remet le processeur a zero. fIRQ (>= 0) est
  un vecteur a livrer des que l'invite l'accepte (IF = 1, hors de l'ombre
  de STI / MOV SS), puis remis a -1. La tranche se termine sur :
  - une E/S vers un port que l'hote veut traiter lui-meme (XHostIoExit :
    services du BIOS) : XE_IO, fINFO1 au format IOIO de SVM, fNEXT ;
  - HLT sans interruption a livrer : XE_HLT (fNEXT apres HLT) ;
  - la fin de la tranche (XSlice instructions) : XE_INTR ;
  - une triple faute : XE_SHUT. }

Const
  { indices du cadre (LongInt) }
  xfAX = 0; xfBX = 1; xfCX = 2; xfDX = 3; xfSI = 4; xfDI = 5; xfBP = 6; xfSP = 7;
  xfIP = 8; xfFL = 9; xfCS = 10; xfDS = 11; xfES = 12; xfSS = 13; xfFS = 14; xfGS = 15;
  xfCSB = 16; xfDSB = 17; xfESB = 18; xfSSB = 19; xfFSB = 20; xfGSB = 21;
  xfCR0 = 22; xfCR3 = 23; xfCR4 = 24; xfSET = 25; xfIRQ = 26; xfEXIT = 27;
  xfINFO1 = 28; xfINFO2 = 29; xfNEXT = 30; xfRAW = 31; xfCPL = 32; xfEFER = 33; xfCSA = 34;

Var
  XSlice : LongInt;                 { instructions par tranche }
  XReady : Boolean;
  XCnt : Array[0..15] Of LongInt;   { sorties par genre }
  XExcCnt, XIrqCnt : LongInt;
  { journal des dernieres exceptions : vecteur, CS, EIP, code d'erreur }
  XExLog : Array[0..63] Of LongInt;
  XExLogN : LongInt;
  { l'hote annule l'interruption en attente (fIRQ) pendant la tranche :
    l'invite a reprogramme le PIC, le vecteur calcule avant est perime }
  XIrqCancel : Boolean;

{ masque les exceptions du coprocesseur de l'hote (un calcul de
  l'invite peut donner l'infini ou NaN) }
Procedure XHostFpuQuiet;
Var Cw : LongInt;
Begin
  Cw := $27F;
  asm
    fldcw Cw
  end;
End;

{ choix du processeur emule : 86 (8086), 386 (80386), 686 (moteur
  complet : 80486 / Pentium Pro, avec CPUID, CR4 et les pages de 4 Mo) }
Procedure XSetCpu(C : LongInt);
Begin
  If (C <> 86) And (C <> 686) Then C := 386;
  XCpu := C;
  XCpu86 := C = 86;
  XCpu386 := C = 386;
End;

{ remise a zero du processeur (mode reel, F000:FFF0 comme un 8086) }
Procedure XReset;
Var K : LongInt;
Begin
  For K := 0 To 7 Do XR[K] := 0;
  { signature du processeur dans DX apres la remise a zero : 80386DX
    (0308h), Pentium Pro (0611h) ; rien sur le 8086 }
  If XCpu86 Then XR[XDX] := 0 Else If XCpu386 Then XR[XDX] := $0308 Else XR[XDX] := $611;
  If XCpu86 Then XA20 := $FFFFF;
  XFl := 2; XLOp := 0;
  XCr0 := $10; XCr2 := 0; XCr3 := 0; XCr4 := 0;
  For K := 0 To 7 Do XDr[K] := 0;
  XCpl := 0;
  For K := 0 To 5 Do
  Begin
    XSel[K] := 0; XBase[K] := 0; XLim[K] := $FFFF; XAtt[K] := $93;
  End;
  XAtt[XCS] := $9B;
  XSel[XCS] := $F000; XBase[XCS] := $F0000; XIp := $FFF0;
  XGdtBase := 0; XGdtLim := $FFFF; XIdtBase := 0; XIdtLim := $3FF;
  XLdtSel := 0; XLdtBase := 0; XLdtLim := $FFFF;
  XTrSel := 0; XTrBase := 0; XTrLim := $FFFF; XTrAtt := $8B;
  XShadow := False; XNested := 0;
  XFpInit;
  XTlbFlush;
  XModes;
End;

{ premiere utilisation : tables }
Procedure XInit(Mem, Size : LongInt);
Begin
  XParityInit;
  XMem := Mem; XMemSize := Size;
  XA20 := -1;
  If XCpu86 Then XA20 := $FFFFF;
  XVgaTrap := False;
  XExc := -1;
  XSlice := 20000;
  XReset;
  XReady := True;
End;

Procedure XSetA20(On : Boolean);
Begin
  If On Then XA20 := -1 Else XA20 := Not $100000;
  { 8086 : 20 lignes d'adresse, repli a 1 Mo }
  If XCpu86 Then XA20 := $FFFFF;
  XTlbFlush;
End;

Procedure XSetVgaTrap(On : Boolean);
Begin
  If On = XVgaTrap Then Exit;
  XVgaTrap := On;
  XTlbFlush;
End;

{ livraison d'une exception (fautes imbriquees : #DF, puis triple faute) }
Procedure XRaise;
Var V, E : LongInt; H : Boolean;
Begin
  V := XExc; E := XErr; H := XErrOn;
  XExc := -1;
  Inc(XExcCnt);
  XExLog[(XExLogN And 15) * 4] := V; XExLog[(XExLogN And 15) * 4 + 1] := XSel[XCS];
  XExLog[(XExLogN And 15) * 4 + 2] := XIp; XExLog[(XExLogN And 15) * 4 + 3] := E;
  Inc(XExLogN);
  If XNested >= 2 Then
  Begin
    XExit := XE_SHUT;
    Exit;
  End;
  Inc(XNested);
  If XDeliver(V, 2, E, H) Then
  Begin
    XNested := 0;
    Exit;
  End;
  { faute pendant la livraison }
  XExc := -1;
  If V = 8 Then
  Begin
    XExit := XE_SHUT;
    Exit;
  End;
  Inc(XNested);
  If XDeliver(8, 2, 0, True) Then XNested := 0
  Else XExit := XE_SHUT;
  XExc := -1;
End;

Function XRun(F : LongInt) : LongInt;
Var N, Irq, Set_, Tf : LongInt; Real : Boolean;
Begin
  XHostFpuQuiet;
  Set_ := PXL(F + xfSET * 4)^;
  If (Set_ And 4) <> 0 Then XReset;
  XR[XAX] := PXL(F + xfAX * 4)^; XR[XCX] := PXL(F + xfCX * 4)^;
  XR[XDX] := PXL(F + xfDX * 4)^; XR[XBX] := PXL(F + xfBX * 4)^;
  XR[XSP] := PXL(F + xfSP * 4)^; XR[XBP] := PXL(F + xfBP * 4)^;
  XR[XSI] := PXL(F + xfSI * 4)^; XR[XDI] := PXL(F + xfDI * 4)^;
  XIp := PXL(F + xfIP * 4)^;
  XFl := (PXL(F + xfFL * 4)^ And $3F7FD7) Or 2;
  XLOp := 0;
  XModes;
  If (Set_ And 1) <> 0 Then
  Begin
    Real := Not XPM Or XV86;
    If Real Then
    Begin
      XSetReal(XES, PXL(F + xfES * 4)^); XSetReal(XCS, PXL(F + xfCS * 4)^);
      XSetReal(XSS, PXL(F + xfSS * 4)^); XSetReal(XDS, PXL(F + xfDS * 4)^);
      XSetReal(XFS, PXL(F + xfFS * 4)^); XSetReal(XGS, PXL(F + xfGS * 4)^);
    End;
  End;
  PXL(F + xfSET * 4)^ := 0;
  Irq := PXL(F + xfIRQ * 4)^;
  XExit := 0; XInfo1 := 0; XInfo2 := 0; XNext := 0;
  XHltReq := False;
  N := 0;
  XIrqCancel := False;
  While N < XSlice Do
  Begin
    If XIrqCancel Then
    Begin
      XIrqCancel := False;
      Irq := -1;
      PXL(F + xfIRQ * 4)^ := -1;
    End;
    { interruption de l'hote a livrer }
    If (Irq >= 0) And ((XFl And FL_IF) <> 0) And Not XShadow Then
    Begin
      Inc(XIrqCnt);
      If XDeliver(Irq, 0, 0, False) Then
      Begin
        Irq := -1;
        PXL(F + xfIRQ * 4)^ := -1;
        { l'hote accuse reception (cycle INTA du 8259A) avant que le
          gestionnaire de l'invite n'envoie sa fin d'interruption }
        XExit := XE_INTR;
        Break;
      End
      Else
      Begin
        XStartIp := XIp; XStartSp := XR[XSP];
        XRaise;
        If XExit <> 0 Then Break;
      End;
    End;
    XShadow := False;
    Tf := XFl And FL_TF;
    XStep;
    Inc(N);
    If (XExc = 6) And XCpu86 Then
    Begin
      { le 8086 n'a pas d'INT 6 : code non defini ignore }
      XExc := -1;
    End;
    If XExc >= 0 Then
    Begin
      { faute : l'instruction est reprise apres le gestionnaire (sur le
        8086, INT 0 revient apres la division) }
      If Not (XCpu86 And (XExc = 0)) Then XIp := XStartIp;
      XR[XSP] := XStartSp;
      XRaise;
      If XExit <> 0 Then Break;
      Continue;
    End;
    If Not XCs32 Then XIp := XIp And $FFFF;
    If XHltReq Then
    Begin
      XHltReq := False;
      If (Irq >= 0) And ((XFl And FL_IF) <> 0) Then Continue;
      XExit := XE_HLT; XNext := XIp; XIp := XStartIp;
      Break;
    End;
    If XExit <> 0 Then Break;
    { pas a pas (TF) : #DB apres l'instruction }
    If (Tf <> 0) And ((XFl And FL_TF) <> 0) Then
      If XDeliver(1, 2, 0, False) Then ;
  End;
  XTscLo := XTscLo + N * 4;
  If (XTscLo >= 0) And (XTscLo < N * 4) Then XTscHi := XTscHi + 1;
  XInsCnt := XInsCnt + N;
  If XExit = 0 Then XExit := XE_INTR;
  Inc(XCnt[XExit And 15]);
  { registres -> cadre }
  XFlagsSync;
  PXL(F + xfAX * 4)^ := XR[XAX]; PXL(F + xfCX * 4)^ := XR[XCX];
  PXL(F + xfDX * 4)^ := XR[XDX]; PXL(F + xfBX * 4)^ := XR[XBX];
  PXL(F + xfSP * 4)^ := XR[XSP]; PXL(F + xfBP * 4)^ := XR[XBP];
  PXL(F + xfSI * 4)^ := XR[XSI]; PXL(F + xfDI * 4)^ := XR[XDI];
  PXL(F + xfIP * 4)^ := XIp; PXL(F + xfFL * 4)^ := XFl;
  PXL(F + xfES * 4)^ := XSel[XES]; PXL(F + xfCS * 4)^ := XSel[XCS];
  PXL(F + xfSS * 4)^ := XSel[XSS]; PXL(F + xfDS * 4)^ := XSel[XDS];
  PXL(F + xfFS * 4)^ := XSel[XFS]; PXL(F + xfGS * 4)^ := XSel[XGS];
  PXL(F + xfESB * 4)^ := XBase[XES]; PXL(F + xfCSB * 4)^ := XBase[XCS];
  PXL(F + xfSSB * 4)^ := XBase[XSS]; PXL(F + xfDSB * 4)^ := XBase[XDS];
  PXL(F + xfFSB * 4)^ := XBase[XFS]; PXL(F + xfGSB * 4)^ := XBase[XGS];
  PXL(F + xfCR0 * 4)^ := XCr0; PXL(F + xfCR3 * 4)^ := XCr3; PXL(F + xfCR4 * 4)^ := XCr4;
  PXL(F + xfCPL * 4)^ := XCpl; PXL(F + xfEFER * 4)^ := 0;
  If (XAtt[XCS] And XA_D) <> 0 Then PXL(F + xfCSA * 4)^ := 1 Else PXL(F + xfCSA * 4)^ := 0;
  PXL(F + xfEXIT * 4)^ := XExit;
  PXL(F + xfINFO1 * 4)^ := XInfo1; PXL(F + xfINFO2 * 4)^ := XInfo2;
  PXL(F + xfNEXT * 4)^ := XNext; PXL(F + xfRAW * 4)^ := XExit;
  XRun := XExit;
End;
{ <<< Emulateur x86 }

Const
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CONTROL = $0030; WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A;
  WM_USER = $1000; WM_VMEND = WM_USER + 1; WM_VMTITLE = WM_USER + 2;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MENU = 4; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10; SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_CHECKBOX = 1; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_READONLY = $40;
  CBS_DROPDOWNLIST = 4;
  EM_SETTEXTLIMIT = $0143;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONWARNING = $20;
  MB_INFORMATION = $30; MB_ERROR = $40; MB_MOVEABLE = $4000;
  MBID_OK = 1; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20;
  KC_KEYUP = $40;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_PAGEUP = $11; VK_PAGEDOWN = $12;
  VK_END = $13; VK_HOME = $14; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E; VK_NEWLINE = $08;
  VK_F1 = $20;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKCYAN = 13;
  CLR_PALEGRAY = 15; CLR_BLUE = 1;
  { commandes }
  CM_NEW = 101; CM_ADD = 102; CM_REMOVE = 103; CM_QUIT = 104;
  CM_START = 201; CM_SETTINGS = 202; CM_INFO = 203; CM_REFRESH = 204;
  CM_HELP = 301; CM_ABOUT = 302;
  CM_PAUSE = 401; CM_RESET = 402; CM_CAD = 403; CM_POWER = 404; CM_FLOPPY = 405; CM_EJECT = 406;
  CM_ZOOM = 407; CM_VMINFO = 408;
  CM_CDCHOOSE = 410; CM_CDEJECT = 411; CM_FDCHOOSE = 412; CM_FDEJECT = 413; CM_DISKINFO = 414;
  WM_BUTTON2DOWN = $0074;
  ID_LIST = 10; ID_BNEW = 11; ID_BSET = 12; ID_BDEL = 13; ID_BSTART = 14; ID_BINFO = 15;
  ID_OK = 1; ID_CANCEL = 2;
  ID_NAME = 20; ID_TYPE = 21; ID_MEM = 22; ID_HD = 23; ID_FD = 24; ID_NEWHD = 25; ID_HDSZ = 26;
  ID_HD2 = 27; ID_CPU = 31;
  IniApp = 'PM_EmulateurPC';
  { KrnVirt (aiguillage local : VXM_EMU, l'emulateur en Pascal) }
  VX_INFO = 0; VX_CREATE = 1; VX_RUN = 2; VX_DESTROY = 3; VX_FONT = 4; VX_CLEAR = 5;
  VXM_SVM = 1; VXM_VMX = 2; VXM_V86 = 3; VXM_EMU = 4;
  { processeurs emules (TVm.Cpu) }
  CPU_8086 = 86; CPU_80386 = 386; CPU_P6 = 686;
  VXE_IO = 1; VXE_HLT = 2; VXE_INTR = 3; VXE_SHUT = 4; VXE_NPF = 5; VXE_FAIL = 6; VXE_EXC = 7;
  VXE_OTHER = 8;
  { cadre des registres (indices de LongInt) }
  fAX = 0; fBX = 1; fCX = 2; fDX = 3; fSI = 4; fDI = 5; fBP = 6; fSP = 7; fIP = 8; fFL = 9;
  fCS = 10; fDS = 11; fES = 12; fSS = 13; fFS = 14; fGS = 15; fCSB = 16; fDSB = 17; fESB = 18;
  fSSB = 19; fFSB = 20; fGSB = 21; fCR0 = 22; fCR3 = 23; fCR4 = 24; fSET = 25; fIRQ = 26;
  fEXIT = 27; fINFO1 = 28; fINFO2 = 29; fNEXT = 30; fRAW = 31; fCPL = 32; fEFER = 33;
  fCSA = 34;                { bit 0 : segment de code 32 bits }
  { BIOS de l'invite }
  RomStub = $1000;          { F000:1000 + 8n : talon du vecteur n }
  RomInt08 = $E000; RomInt09 = $E03B; RomIrqM = $E04E; RomIrqS = $E055; RomPost = $E05E;
  RomIret = $FF53; RomCfg = $E6F5; RomFdpt = $EFC7; RomHdpt = $E401; RomVpt = $F0A4;
  RomF8 = $FA6E;            { police 8 x 8, caracteres 0 a 127 (adresse du PC) }
  RomF8A = $A000;           { police 8 x 8 complete (A400h : 128 a 255) }
  RomF16 = $C000;           { police 8 x 16 }
  RomF14 = $D000;           { police 8 x 14 }
  { etats de la machine }
  VS_OFF = 0; VS_RUN = 1; VS_PAUSE = 2; VS_HALT = 3;
  { disques }
  DK_RAW = 1; DK_VHDFIX = 2; DK_VHDDYN = 3; DK_VDIFIX = 4; DK_VDIDYN = 5;
  MaxVm = 32;
  { affichage : image de 640 x 480 ; hauteur montree ScrH : 400 (texte 80 x 25
    en 8 x 16, 320 x 200 double), 350 (mode 10h) ou 480 (mode 12h) }
  SW_ = 640; SH_ = 480;

  { code 16 bits du BIOS (nasm, org 0E000h, segment F000) :
    int08 : compteur 0040:006C (minuit 1800B0h), INT 1Ch, EOI ;
    int09 : IN AL,60h, INT 15h AH=4Fh, OUT 0EFh (traduction), EOI ;
    irqm / irqs : EOI du maitre / de l'esclave ; post : OUT 0EDh }
  BiosHex = '501EB840008ED8FF066C007504FF066E00833E6E00187219813E6C00B0007211C7066C000000C7066E000000C606700001CD1CFAB020E6201F58CF50E460B44FF9CD157302E6EFFAB020E62058CF50B020E62058CF50B020E6A0E62058CFE6EDEBFC';
  { secteur d'amorce de l'essai (/TEST) : INT 10h 0Eh, INT 13h 02h, 43h et
    42h, minuterie, INT 16h, mode 13h, INT 15h 88h ; resultats sur E9h }
  TBoot1 = 'FA31C08ED88EC08ED0BC007CFB8816127DBE237DE8EC00B80102BB0080B90200B6008A16127DCD13720C813E00805A5A7504B052E6E9C70600823412B443B000BE137D8A16127DCD13721FC70600820000B442BE137D8A16127DCD13720C813E008234127504B057E6E9A16C0483C005F439066C';
  TBoot3 = '00055564803E1005557406B041E6E9EB04B021E6E9B02EE6E9FAF4AC08C07409B40EBB0700CD10EBF2C3001000010000820000B80B0000000000004D616368696E65207669727475656C6C65203A20616D6F7263616765206475206469737175650D0A004573736169207465726D696E652E0D0A';
  { secteur d'essai du 8086 (/TEST, essai 6) : 1 PUSHF rend les bits 12
    a 15 a 1, 2 le code 61h est JNO, 3 PUSH SP empile SP - 2, 4 SHL de 33
    donne 0, 5 FFFF:0510 = 0000:0500 (repli a 1 Mo), 6 INT 12h = 640 ;
    resultats sur E9h, puis HLT (interruptions masquees) }
  TBoot86 = 'FA31C08ED88ED0BC007C9C582500F03D00F07504B031E6E931C06102EB069090B032E6E989E3545883EB0239D87504B033E6E9B80100B121D3E085C07504B034E6E9B8FFFF8EC0C7060005341226813E100534127504B035E6E9CD123D80027504B036E6E9B02EE6E9FAF4EBFD';
  TBoot2 = '0472F9B054E6E9B400CD16E6E9B81300CD10B800A08EC026C60600000FB40FCD103C137504B047E6E9B80300CD10BE4C7DE85B00B488CD1583F8007404B058E6E90F01E0A8017406B02DE6E9EB3B31C08EC0B8FFFF8EE0E49224FCE69226C6060005AA64803E1005AA751AE4920C02E69226C606';

Type
  PByte = ^Byte;
  TVm = Record
    Used : Boolean;
    Name, OsType, Vbox, Hd0, Hd1, Fd, Uuid, Hd0Uuid, Hd1Uuid, Cd, CdUuid, Distro : String;
    MemMb, BootFd, BootCd : LongInt;
    Cpu : LongInt;                     { CPU_8086, CPU_80386 ou CPU_P6 }
  End;

{ ---- DOSCALLS ---- }
{ le vrai KrnVirt du noyau ne sert qu'a la police 8 x 16 (4) ; KrnVirt
  ci-dessous est l'aiguillage local vers l'emulateur }
Function KrnVirtK(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnVirt';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function KrnTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(Pb : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(A, B, P, N : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
{ ---- PMWIN ---- }
Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(HPar, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinShowWindow(H, Sh : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
{ ---- PMGPI ---- }
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
{ ---- VIOCALLS : police 8 x 16 du VGA ---- }
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
{ ---- profils (OS2.INI) ---- }
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';

Var
  Hab, Hmq, Dummy, InDlg, TestMode : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  Qmsg : Array[0..7] Of LongInt;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure WrB(A, V : LongInt);
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdB(A : LongInt) : LongInt;
Var Q : PByte;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Function RdW(A : LongInt) : LongInt;
Begin
  RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

Procedure WrL(A, V : LongInt);
Begin
  WrW(A, V And $FFFF);
  WrW(A + 2, (V Shr 16) And $FFFF);
End;

Function RdL(A : LongInt) : LongInt;
Begin
  RdL := RdB(A) Or (RdB(A + 1) Shl 8) Or (RdB(A + 2) Shl 16) Or (RdB(A + 3) Shl 24);
End;

{ grand-boutiste (VHD) }
Function RdBE(A : LongInt) : LongInt;
Begin
  RdBE := (RdB(A) Shl 24) Or (RdB(A + 1) Shl 16) Or (RdB(A + 2) Shl 8) Or RdB(A + 3);
End;

Procedure WrBE(A, V : LongInt);
Begin
  WrB(A, (V Shr 24) And 255); WrB(A + 1, (V Shr 16) And 255);
  WrB(A + 2, (V Shr 8) And 255); WrB(A + 3, V And 255);
End;

Procedure ZeroB(A, N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do WrB(A + K, 0);
End;

Procedure CopyB(Src, Dst, N : LongInt);
Var K : LongInt;
Begin
  If (N <= 0) Or (Src = Dst) Then Exit;
  If (Dst > Src) And (Dst < Src + N) Then
    For K := N - 1 DownTo 0 Do WrB(Dst + K, RdB(Src + K))
  Else
    For K := 0 To N - 1 Do WrB(Dst + K, RdB(Src + K));
End;

{ textes : `e -> e accent aigu, `g -> grave, `a -> a grave, `^ -> e
  circonflexe, `c -> cedille, `E -> E accent aigu, `o -> o circonflexe,
  `i -> i circonflexe, `u -> u grave, `A -> A grave, `b -> a circonflexe
  (page de code 850 de la police d'OS/2-0) }
Function Fr(S : String) : String;
Var R : String; K : LongInt; C : Char;
Begin
  R := ''; K := 1;
  While K <= Length(S) Do
  Begin
    C := S[K];
    If (C = '`') And (K < Length(S)) Then
    Begin
      Inc(K);
      Case S[K] Of
        'e' : C := Chr(130); 'g' : C := Chr(138); 'a' : C := Chr(133); '^' : C := Chr(136);
        'c' : C := Chr(135); 'E' : C := Chr(144); 'o' : C := Chr(147); 'i' : C := Chr(140);
        'u' : C := Chr(151); 'A' : C := Chr(183); 'b' : C := Chr(131); 'C' : C := Chr(128);
      Else
        C := S[K];
      End;
    End;
    R := R + C;
    Inc(K);
  End;
  Fr := R;
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  Z := LongInt(@NameZ);
End;

Function Z2(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ2), S);
  Z2 := LongInt(@NameZ2);
End;

Function GetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  C := RdB(A);
  While (C <> 0) And (Length(S) < 255) Do
  Begin
    S := S + Chr(C);
    Inc(A);
    C := RdB(A);
  End;
  GetZ := S;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function SVal(S : String) : LongInt;
Var V, E : LongInt;
Begin
  Val(S, V, E);
  If E <> 0 Then V := 0;
  SVal := V;
End;

Function Hex(V, N : LongInt) : String;
Const D : String[16] = '0123456789ABCDEF';
Var S : String; I : LongInt;
Begin
  S := '';
  For I := N - 1 DownTo 0 Do S := S + D[((V Shr (I * 4)) And 15) + 1];
  Hex := S;
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function S16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  S16 := V;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function UpS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpS := S;
End;

Function TrimS(S : String) : String;
Begin
  While (S <> '') And (S[1] <= ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
  TrimS := S;
End;

Function Bcd(V : LongInt) : LongInt;
Begin
  Bcd := ((V Div 10) Mod 10) * 16 + V Mod 10;
End;

{ millisecondes depuis le demarrage (QSV_MS_COUNT) }
Function NowMs : LongInt;
Var V : LongInt;
Begin
  V := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@V), 4);
  NowMs := V;
End;

{ journal : port serie COM1 }
Procedure Log(S : String);
Var I, C : LongInt;
Begin
  S := S + Chr(13) + Chr(10);
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    asm
      mov dx,3FDh
      mov ecx,100000
    @w:
      in al,dx
      test al,20h
      jnz @ok
      dec ecx
      jnz @w
    @ok:
      mov dx,3F8h
      mov eax,C
      out dx,al
    end;
  End;
End;

{ chemins }
Function DirOf(P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '\') And (P[K] <> '/') And (P[K] <> ':') Do Dec(K);
  DirOf := Copy(P, 1, K);
End;

Function NameOf(P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '\') And (P[K] <> '/') And (P[K] <> ':') Do Dec(K);
  NameOf := Copy(P, K + 1, 255);
End;

Function ExtOf(P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '.') And (P[K] <> '\') Do Dec(K);
  If (K > 0) And (P[K] = '.') Then ExtOf := UpS(Copy(P, K + 1, 8)) Else ExtOf := '';
End;

Function BaseOf(P : String) : String;
Var S : String; K : LongInt;
Begin
  S := NameOf(P);
  K := Length(S);
  While (K > 0) And (S[K] <> '.') Do Dec(K);
  If K > 1 Then S := Copy(S, 1, K - 1);
  BaseOf := S;
End;

{ fichiers (DosOpen) }
Function FOpen(Path : String; Wr : Boolean) : LongInt;
Var H, A, R : LongInt;
Begin
  H := -1; A := 0;
  If Wr Then R := DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, $01, $42, 0)
  Else R := DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, $01, $40, 0);
  If R <> 0 Then H := -1;
  FOpen := H;
End;

Function FCreate(Path : String) : LongInt;
Var H, A : LongInt;
Begin
  H := -1; A := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, $12, $42, 0) <> 0 Then H := -1;
  FCreate := H;
End;

Function FExists(Path : String) : Boolean;
Var H : LongInt;
Begin
  H := FOpen(Path, False);
  If H >= 0 Then Dummy := DosClose(H);
  FExists := H >= 0;
End;

Function FSeek(H, Pos : LongInt) : Boolean;
Var A : LongInt;
Begin
  A := 0;
  FSeek := DosSetFilePtr(H, Pos, 0, LongInt(@A)) = 0;
End;

Function FSize(H : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If DosSetFilePtr(H, 0, 2, LongInt(@A)) <> 0 Then A := 0;
  FSize := A;
End;

Function FRead(H, Pos, Buf, N : LongInt) : Boolean;
Var A : LongInt;
Begin
  FRead := False;
  If Not FSeek(H, Pos) Then Exit;
  A := 0;
  If DosRead(H, Buf, N, LongInt(@A)) <> 0 Then Exit;
  If A < N Then ZeroB(Buf + A, N - A);
  FRead := A > 0;
End;

Function FWrite(H, Pos, Buf, N : LongInt) : Boolean;
Var A : LongInt;
Begin
  FWrite := False;
  If Not FSeek(H, Pos) Then Exit;
  A := 0;
  If DosWrite(H, Buf, N, LongInt(@A)) <> 0 Then Exit;
  FWrite := A = N;
End;

{ ---- profils : OS2.INI, application PM_EmulateurPC ---- }
Function IniRead(Key : String) : String;
Var B : Array[0..299] Of Byte;
Begin
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, Z(IniApp), Z2(Key), 0, LongInt(@B), 290);
  IniRead := GetZ(LongInt(@B));
End;

Procedure IniWrite(Key, V : String);
Var B : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@B), V);
  If V = '' Then Dummy := PrfWriteProfileString(-1, Z(IniApp), Z2(Key), 0)
  Else Dummy := PrfWriteProfileString(-1, Z(IniApp), Z2(Key), LongInt(@B));
End;

{ messages longs (plus de 255 caracteres) : texte cumule dans LBuf }
Var
  LBuf : Array[0..8191] Of Byte;
  LLen : LongInt;

Procedure LClr;
Begin
  LLen := 0;
  LBuf[0] := 0;
End;

Procedure LAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If LLen < 8190 Then
    Begin
      LBuf[LLen] := Ord(S[K]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

Procedure LLine(S : String);
Begin
  LAdd(S + Chr(10));
End;

{ ==================================================================== }
{ Telechargement d'une image (http:// et https:// par TLS32.DLL)        }
{ ==================================================================== }

{ Bloc insere apres p1.pas (utilitaires WrB, RdB, RdL, IStr, UpS, TrimS,
  Hex, NowMs, Log, DirOf, BaseOf...). Le telechargement tourne dans un
  fil d'execution a part (DosCreateThread) ; la fenetre de progression
  lit DlState, DlTotal, DlDone, DlRate et DlErr sur une minuterie, et
  met DlAbort a 1 pour annuler.

  Logique reprise de GETSRC.PAS : connexion TCP (TCPIP32.DLL), tunnel
  CONNECT du proxy (SET HTTP_PROXY=hote:port, ou HTTPS_PROXY), poignee
  de main TLS (TLS32.DLL, une seule connexion a la fois), requete
  HTTP/1.1, redirections 301/302/303/307/308 (8 au plus), corps
  "chunked", Content-Length ou jusqu'a la fermeture. Le proxy n'est pas
  utilise pour localhost et les adresses privees (10.x, 172.16-31.x,
  192.168.x, 127.x).

  Le corps est recu directement dans un tampon de 64 Ko, ecrit par blocs
  de 64 Ko dans Dest + '.TMP' (ou, si ce nom est refuse, le nom de Dest
  avec l'extension .TMP), puis renomme en Dest (DosMove ; sinon recopie)
  une fois complet. Le .TMP est efface en cas d'erreur ou d'annulation.

  Le fil n'utilise ni Z ni Z2 (tampons NameZ partages avec la fenetre)
  mais ses propres tampons DlZBuf et DlZBuf2. }

Const
  DL_IDLE = 0; DL_CONNECT = 1; DL_GET = 2; DL_DONE = 3; DL_ERROR = 4; DL_CANCEL = 5;
  DlRSz = 32768;
  DlWSz = 65536;

{ ---- TCPIP32 et TLS32 (comme GETSRC.PAS) ---- }
Function NetSockInit : LongInt; External 'TCPIP32' Name 'sock_init';
Function NetSocket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function NetConnect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function NetSend(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function NetRecv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function NetSoClose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function NetSockErrno : LongInt; External 'TCPIP32' Name 'sock_errno';
Function NetGetHostByName(P : LongInt) : LongInt; External 'TCPIP32' Name 'gethostbyname';
Function NetTlsOpen(S, PHost : LongInt) : LongInt; External 'TLS32' Name 'TLSOPEN';
Function NetTlsSend(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSSEND';
Function NetTlsRecv(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSRECV';
Function NetTlsClose(H : LongInt) : LongInt; External 'TLS32' Name 'TLSCLOSE';
Function NetTlsError(B, Cb : LongInt) : LongInt; External 'TLS32' Name 'TLSERROR';
{ ---- DOSCALLS (absents de p1.pas) ---- }
Function DlDosMove(POld, PNew : LongInt) : LongInt; External 'DOSCALLS' Name 'DosMove';
Function DlDosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS' Name 'DosScanEnv';
Function DlDosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS' Name 'DosQueryFSInfo';

Var
  { interface : etat partage avec la fenetre de progression }
  DlState, DlTotal, DlDone, DlAbort, DlRate, DlHttp : LongInt;
  DlErr, DlUrl, DlDest, DlTmp : String;
  { essai (/TEST) : annuler apres DlTestCut octets (0 : jamais) }
  DlTestCut : LongInt;
  { connexion }
  DlTid, DlNetOk, DlSock, DlTls, DlConn, DlFh, DlPort, DlPxPort, DlT0 : LongInt;
  DlScheme, DlHost, DlPath, DlPxHost, DlLoc : String;
  DlRBuf : Array[0..DlRSz - 1] Of Byte;
  DlRPos, DlRLen : LongInt;
  DlWBuf : Array[0..DlWSz - 1] Of Byte;
  DlWLen : LongInt;
  DlSBuf : Array[0..1023] Of Byte;
  DlZBuf, DlZBuf2 : Array[0..299] Of Byte;
  { vitesse : un releve toutes les 500 ms, moyenne sur les 4 dernieres secondes }
  DlRtT, DlRtB : Array[0..7] Of LongInt;
  DlRtN, DlYT : LongInt;
  DlCrcT : Array[0..255] Of LongInt;

Function DlZ(S : String) : LongInt;
Begin
  PutZ(LongInt(@DlZBuf), S);
  DlZ := LongInt(@DlZBuf);
End;

Function DlZ2(S : String) : LongInt;
Begin
  PutZ(LongInt(@DlZBuf2), S);
  DlZ2 := LongInt(@DlZBuf2);
End;

{ copie rapide (zones disjointes) }
Procedure DlMove(Src, Dst, N : LongInt);
Begin
  If N <= 0 Then Exit;
  asm
    push esi
    push edi
    mov esi,Src
    mov edi,Dst
    mov ecx,N
    cld
    rep movsb
    pop edi
    pop esi
  end;
End;

Function DlLow(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  DlLow := S;
End;

Function DlHexD(C : Char) : LongInt;
Begin
  If (C >= '0') And (C <= '9') Then DlHexD := Ord(C) - 48
  Else If (C >= 'a') And (C <= 'f') Then DlHexD := Ord(C) - 87
  Else If (C >= 'A') And (C <= 'F') Then DlHexD := Ord(C) - 55
  Else DlHexD := -1;
End;

{ nombre decimal ; Def si illisible }
Function DlNum(S : String; Def : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  Val(TrimS(S), V, E);
  If E <> 0 Then DlNum := Def Else DlNum := V;
End;

Function DlEnv(N : String) : String;
Var P, K : LongInt; S : String;
Begin
  DlEnv := '';
  P := 0;
  If DlDosScanEnv(DlZ(N), LongInt(@P)) <> 0 Then Exit;
  If P = 0 Then Exit;
  S := ''; K := 0;
  While (K < 250) And (RdB(P + K) <> 0) Do
  Begin
    S := S + Chr(RdB(P + K));
    Inc(K);
  End;
  DlEnv := S;
End;

{ proxy : HTTP_PROXY (ou HTTPS_PROXY) = [http://]hote:port[/] }
Procedure DlReadProxy;
Var S : String; K : LongInt;
Begin
  S := TrimS(DlEnv('HTTP_PROXY'));
  If S = '' Then S := TrimS(DlEnv('HTTPS_PROXY'));
  If DlLow(Copy(S, 1, 7)) = 'http://' Then Delete(S, 1, 7);
  While (Length(S) > 0) And (S[Length(S)] = '/') Do Delete(S, Length(S), 1);
  DlPxHost := ''; DlPxPort := 0;
  K := Pos(':', S);
  If K > 1 Then
  Begin
    DlPxHost := Copy(S, 1, K - 1);
    DlPxPort := DlNum(Copy(S, K + 1, 6), 0);
    If (DlPxPort <= 0) Or (DlPxPort > 65535) Then DlPxHost := '';
  End;
End;

{ hote joint directement malgre le proxy : localhost et adresses privees }
Function DlDirect(H : String) : Boolean;
Var K, A, B : LongInt;
Begin
  H := DlLow(H);
  DlDirect := True;
  If (H = 'localhost') Or (Copy(H, 1, 4) = '127.') Or (Copy(H, 1, 3) = '10.') Or (Copy(H, 1, 8) = '192.168.') Then Exit;
  If Copy(H, 1, 4) = '172.' Then
  Begin
    A := 0; K := 5;
    While (K <= Length(H)) And (H[K] >= '0') And (H[K] <= '9') Do
    Begin
      A := A * 10 + Ord(H[K]) - 48;
      Inc(K);
    End;
    B := Ord((K <= Length(H)) And (H[K] = '.'));
    If (B = 1) And (A >= 16) And (A <= 31) Then Exit;
  End;
  DlDirect := False;
End;

Function DlSplit(Url : String) : Boolean;
Var K : LongInt; Rest : String;
Begin
  DlSplit := False;
  K := Pos('://', Url);
  If K = 0 Then Exit;
  DlScheme := DlLow(Copy(Url, 1, K - 1));
  Rest := Copy(Url, K + 3, 255);
  K := Pos('/', Rest);
  If K = 0 Then
  Begin
    DlHost := Rest; DlPath := '/';
  End
  Else
  Begin
    DlHost := Copy(Rest, 1, K - 1); DlPath := Copy(Rest, K, 255);
  End;
  If DlScheme = 'https' Then DlPort := 443 Else DlPort := 80;
  K := Pos(':', DlHost);
  If K > 0 Then
  Begin
    DlPort := DlNum(Copy(DlHost, K + 1, 6), DlPort);
    DlHost := Copy(DlHost, 1, K - 1);
  End;
  DlSplit := (DlHost <> '') And ((DlScheme = 'http') Or (DlScheme = 'https'));
End;

{ adresse de Location (absolue, //hote/..., /chemin ou relative) }
Function DlJoin(Url, Loc : String) : String;
Var Base : String; K : LongInt;
Begin
  If Pos('://', Loc) > 0 Then
  Begin
    DlJoin := Loc;
    Exit;
  End;
  If Not DlSplit(Url) Then
  Begin
    DlJoin := Loc;
    Exit;
  End;
  If Copy(Loc, 1, 2) = '//' Then
  Begin
    DlJoin := DlScheme + ':' + Loc;
    Exit;
  End;
  Base := DlScheme + '://' + DlHost;
  If ((DlScheme = 'https') And (DlPort <> 443)) Or ((DlScheme = 'http') And (DlPort <> 80)) Then
    Base := Base + ':' + IStr(DlPort);
  If Copy(Loc, 1, 1) = '/' Then DlJoin := Base + Loc
  Else
  Begin
    K := Length(DlPath);
    While (K > 0) And (DlPath[K] <> '/') Do Dec(K);
    DlJoin := Base + Copy(DlPath, 1, K) + Loc;
  End;
End;

Function DlHostIp(H : String; Var A0, A1, A2, A3 : LongInt) : Boolean;
Var K, N, V, R, P : LongInt; Num : Boolean; Ip : Array[0..3] Of LongInt; B : Array[0..259] Of Byte;
Begin
  DlHostIp := False;
  Num := H <> '';
  For K := 1 To Length(H) Do If Not (((H[K] >= '0') And (H[K] <= '9')) Or (H[K] = '.')) Then Num := False;
  If Num Then
  Begin
    N := 0; V := 0;
    For K := 1 To Length(H) Do
      If H[K] = '.' Then
      Begin
        If N < 4 Then Ip[N] := V And 255;
        Inc(N); V := 0;
      End
      Else V := V * 10 + Ord(H[K]) - 48;
    If N <> 3 Then Exit;
    Ip[3] := V And 255;
  End
  Else
  Begin
    For K := 1 To Length(H) Do B[K - 1] := Ord(H[K]);
    B[Length(H)] := 0;
    R := NetGetHostByName(LongInt(@B));
    If R = 0 Then Exit;
    P := RdL(RdL(R + 16));
    If P = 0 Then Exit;
    For K := 0 To 3 Do Ip[K] := RdB(P + K);
  End;
  A0 := Ip[0]; A1 := Ip[1]; A2 := Ip[2]; A3 := Ip[3];
  DlHostIp := True;
End;

Procedure DlClose;
Begin
  If DlConn <> 0 Then
  Begin
    If DlTls <> 0 Then Dummy := NetTlsClose(1);
    Dummy := NetSoClose(DlSock);
  End;
  DlConn := 0; DlTls := 0; DlRPos := 0; DlRLen := 0;
End;

Function DlSendB(P, N : LongInt) : Boolean;
Begin
  If DlTls <> 0 Then DlSendB := NetTlsSend(1, P, N) = N Else DlSendB := NetSend(DlSock, P, N, 0) = N;
End;

Function DlSendStr(S : String) : Boolean;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do DlSBuf[K - 1] := Ord(S[K]);
  DlSendStr := DlSendB(LongInt(@DlSBuf), Length(S));
End;

{ au plus N octets de la connexion ; 0 a la fermeture, -1 en cas d'erreur }
Function DlRecv(P, N : LongInt) : LongInt;
Begin
  If DlTls <> 0 Then DlRecv := NetTlsRecv(1, P, N) Else DlRecv := NetRecv(DlSock, P, N, 0);
End;

Function DlFill : Boolean;
Begin
  DlRPos := 0;
  DlRLen := DlRecv(LongInt(@DlRBuf), DlRSz);
  If DlRLen < 0 Then DlRLen := 0;
  DlFill := DlRLen > 0;
End;

Function DlGetB(Var C : LongInt) : Boolean;
Begin
  DlGetB := False;
  If DlRPos >= DlRLen Then If Not DlFill Then Exit;
  C := DlRBuf[DlRPos];
  Inc(DlRPos);
  DlGetB := True;
End;

{ ligne terminee par LF (sans CR) ; faux a la fermeture }
Function DlGetLine(Var S : String) : Boolean;
Var C : LongInt;
Begin
  DlGetLine := False;
  S := '';
  Repeat
    If Not DlGetB(C) Then Exit;
    If C = 10 Then
    Begin
      DlGetLine := True;
      Exit;
    End;
    If (C <> 13) And (Length(S) < 255) Then S := S + Chr(C);
  Until False;
End;

{ raison d'un echec de connect (sock_errno) }
Function DlSockMsg(E : LongInt; Who : String) : String;
Begin
  If E = 10061 Then DlSockMsg := Fr('Connexion refus`ee par ') + Who + '.'
  Else If E = 10060 Then DlSockMsg := Fr('Pas de r`eponse de ') + Who + Fr(' (d`elai d`epass`e).')
  Else If E = 10065 Then DlSockMsg := Who + Fr(' est injoignable (pas de route).')
  Else If E = 10050 Then DlSockMsg := Fr('Le r`eseau ne fonctionne pas (carte r`eseau, DHCP : voir IFCONFIG).')
  Else DlSockMsg := Fr('Connexion impossible `a ') + Who + ' (erreur ' + IStr(E) + ').';
End;

{ connexion a l'hote de DlHost/DlPort (proxy, tunnel CONNECT, TLS) }
Function DlOpen : Boolean;
Var Ad : Array[0..15] Of Byte; A0, A1, A2, A3, K, St, Port : LongInt; Host, Line : String;
    B : Array[0..259] Of Byte; Px : Boolean;
Begin
  DlOpen := False;
  DlClose;
  If DlNetOk = 0 Then
  Begin
    If NetSockInit = 0 Then DlNetOk := 1
    Else
    Begin
      DlErr := Fr('Le r`eseau n''est pas disponible (carte r`eseau, DHCP : voir IFCONFIG).');
      Exit;
    End;
  End;
  Px := (DlPxHost <> '') And Not DlDirect(DlHost);
  Host := DlHost; Port := DlPort;
  If Px Then
  Begin
    Host := DlPxHost; Port := DlPxPort;
  End;
  If Not DlHostIp(Host, A0, A1, A2, A3) Then
  Begin
    If Px Then DlErr := Fr('Proxy introuvable : ') + Host + ' (variable HTTP_PROXY).'
    Else DlErr := Fr('H`ote introuvable : ') + Host + Fr(' (nom inconnu ou serveur de noms injoignable).');
    Exit;
  End;
  For K := 0 To 15 Do Ad[K] := 0;
  Ad[0] := 16; Ad[1] := 2; Ad[2] := (Port Shr 8) And 255; Ad[3] := Port And 255;
  Ad[4] := A0; Ad[5] := A1; Ad[6] := A2; Ad[7] := A3;
  DlSock := NetSocket(2, 1, 0);
  If DlSock < 0 Then
  Begin
    DlErr := Fr('Impossible de cr`eer une connexion (socket).');
    Exit;
  End;
  If NetConnect(DlSock, LongInt(@Ad), 16) <> 0 Then
  Begin
    If Px Then DlErr := 'Proxy : ' + DlSockMsg(NetSockErrno, Host + ':' + IStr(Port))
    Else DlErr := DlSockMsg(NetSockErrno, Host + ':' + IStr(Port));
    Dummy := NetSoClose(DlSock);
    Exit;
  End;
  DlConn := 1; DlTls := 0; DlRPos := 0; DlRLen := 0;
  If DlScheme = 'https' Then
  Begin
    If Px Then
    Begin
      If Not DlSendStr('CONNECT ' + DlHost + ':' + IStr(DlPort) + ' HTTP/1.1' + #13#10 + 'Host: ' + DlHost + ':' +
                       IStr(DlPort) + #13#10#13#10) Then
      Begin
        DlErr := Fr('Le proxy ') + Host + Fr(' ne r`epond pas.');
        DlClose;
        Exit;
      End;
      St := 0;
      Repeat
        If Not DlGetLine(Line) Then
        Begin
          DlErr := Fr('Le proxy ') + Host + Fr(' a ferm`e la connexion.');
          DlClose;
          Exit;
        End;
        If (St = 0) And (Line <> '') Then
        Begin
          K := Pos(' ', Line);
          If K > 0 Then St := DlNum(Copy(Line, K + 1, 3), 0);
        End;
      Until Line = '';
      If (St < 200) Or (St > 299) Then
      Begin
        If St = 407 Then DlErr := Fr('Le proxy ') + Host + Fr(' demande une authentification (code 407).')
        Else DlErr := Fr('Le proxy ') + Host + ' refuse le tunnel vers ' + DlHost + ' (code ' + IStr(St) + ').';
        DlClose;
        Exit;
      End;
      { reste de la reponse du proxy : rien n'est attendu avant TLS }
      DlRPos := 0; DlRLen := 0;
    End;
    For K := 1 To Length(DlHost) Do B[K - 1] := Ord(DlHost[K]);
    B[Length(DlHost)] := 0;
    If NetTlsOpen(DlSock, LongInt(@B)) <> 1 Then
    Begin
      Dummy := NetTlsError(LongInt(@B), 250);
      Line := ''; K := 0;
      While (K < 200) And (B[K] <> 0) Do
      Begin
        Line := Line + Chr(B[K]);
        Inc(K);
      End;
      DlErr := Fr('Connexion s`ecuris`ee (TLS) impossible avec ') + DlHost + ' : ' + Line;
      Dummy := NetSoClose(DlSock);
      DlConn := 0;
      Exit;
    End;
    DlTls := 1;
  End;
  DlOpen := True;
End;

{ vitesse (octets par seconde sur les 4 dernieres secondes) ; cede le
  processeur toutes les 50 ms : TCPIP32 et TLS32 ne sont jamais
  interrompus par la minuterie, et sans cela la fenetre de progression
  (fil principal) ne serait pas servie pendant un transfert rapide }
Procedure DlTick;
Var T, I, J, Dt, Db : LongInt;
Begin
  T := NowMs;
  If (T - DlYT >= 50) Or (T < DlYT) Then
  Begin
    DlYT := T;
    Dummy := DosSleep(0);
  End;
  If (DlRtN > 0) And (T - DlRtT[(DlRtN - 1) And 7] < 500) Then Exit;
  I := DlRtN And 7;
  DlRtT[I] := T; DlRtB[I] := DlDone;
  Inc(DlRtN);
  If DlRtN > 8 Then J := DlRtN And 7 Else J := 0;
  Dt := T - DlRtT[J]; Db := DlDone - DlRtB[J];
  If Dt > 0 Then DlRate := (Db Div Dt) * 1000 + ((Db Mod Dt) * 1000) Div Dt;
End;

{ place libre en Ko sur l'unite du chemin P (0 : inconnue) }
Function DlFreeKb(P : String) : LongInt;
Var Buf : Array[0..23] Of Byte; D : LongInt;
Begin
  DlFreeKb := 0;
  D := 0;
  If (Length(P) >= 2) And (P[2] = ':') Then D := Ord(UpCase(P[1])) - 64;
  If DlDosQueryFSInfo(D, 1, LongInt(@Buf), 18) = 0 Then
    DlFreeKb := RdL(LongInt(@Buf) + 12) * ((RdL(LongInt(@Buf) + 4) * (RdB(LongInt(@Buf) + 16) Or
                (RdB(LongInt(@Buf) + 17) Shl 8))) Div 512) Div 2;
End;

{ tampon d'ecriture vers le .TMP ; faux si le disque est plein }
Function DlFlush : Boolean;
Var A, R : LongInt;
Begin
  DlFlush := True;
  If DlWLen <= 0 Then Exit;
  A := 0;
  R := DosWrite(DlFh, LongInt(@DlWBuf), DlWLen, LongInt(@A));
  If (R <> 0) Or (A <> DlWLen) Then
  Begin
    DlErr := Fr('Disque plein : impossible d''`ecrire ') + DlTmp + ' (' + IStr(DlDone) + Fr(' octets re`cus).');
    DlFlush := False;
  End;
  DlWLen := 0;
End;

{ octets recus : vitesse, tampon plein ecrit ; faux si le disque est plein }
Function DlGot(N : LongInt) : Boolean;
Begin
  DlGot := True;
  DlWLen := DlWLen + N;
  DlDone := DlDone + N;
  DlTick;
  If DlWLen >= DlWSz Then DlGot := DlFlush;
End;

{ au plus N octets du corps vers le tampon d'ecriture : d'abord ce qui
  reste dans DlRBuf, sinon directement de la connexion ; rend le nombre
  d'octets (0 : fermeture, -1 : erreur, -3 : disque plein) }
Function DlBody(N : LongInt) : LongInt;
Var R : LongInt;
Begin
  If N > DlWSz - DlWLen Then N := DlWSz - DlWLen;
  If DlRPos < DlRLen Then
  Begin
    If N > DlRLen - DlRPos Then N := DlRLen - DlRPos;
    DlMove(LongInt(@DlRBuf) + DlRPos, LongInt(@DlWBuf) + DlWLen, N);
    DlRPos := DlRPos + N;
    R := N;
  End
  Else
  Begin
    R := DlRecv(LongInt(@DlWBuf) + DlWLen, N);
    If R <= 0 Then
    Begin
      If R < 0 Then R := -1;
      DlBody := R;
      Exit;
    End;
  End;
  If Not DlGot(R) Then R := -3;
  DlBody := R;
End;

Procedure DlMkDirs(D : String);
Var K : LongInt;
Begin
  While (Length(D) > 3) And (D[Length(D)] = '\') Do Delete(D, Length(D), 1);
  If Length(D) <= 3 Then Exit;
  For K := 4 To Length(D) Do
    If D[K] = '\' Then Dummy := DosCreateDir(DlZ(Copy(D, 1, K - 1)), 0);
  Dummy := DosCreateDir(DlZ(D), 0);
End;

{ .TMP cree (Dest + '.TMP', sinon nom de Dest avec l'extension .TMP) }
Function DlCreateTmp : Boolean;
Var H, A : LongInt;
Begin
  DlCreateTmp := False;
  H := -1; A := 0;
  If DosOpen(DlZ(DlTmp), LongInt(@H), LongInt(@A), 0, 0, $12, $42, 0) <> 0 Then
  Begin
    { nom refuse (FAT 8.3 : deux points) }
    DlTmp := DirOf(DlDest) + BaseOf(DlDest) + '.TMP';
    H := -1; A := 0;
    If (UpS(DlTmp) = UpS(DlDest)) Or (DosOpen(DlZ(DlTmp), LongInt(@H), LongInt(@A), 0, 0, $12, $42, 0) <> 0) Then
    Begin
      DlErr := Fr('Impossible de cr`eer ') + DlTmp + Fr(' (disque plein, prot`eg`e ou dossier absent ?).');
      Exit;
    End;
  End;
  DlFh := H;
  DlCreateTmp := True;
End;

Procedure DlDropTmp;
Begin
  If DlFh >= 0 Then Dummy := DosClose(DlFh);
  DlFh := -1;
  Dummy := DosDelete(DlZ(DlTmp));
End;

{ une requete GET de Url ; corps ecrit dans le .TMP si la reponse est
  200 ; rend le code HTTP, -1 (erreur, DlErr) ou -2 (annule) ; DlLoc :
  en-tete Location }
Function DlGet(Url : String) : LongInt;
Var K, N, Chunk, Clen, Chunked, Got : LongInt; Line, HN, HV, PathQ, Req : String; Px : Boolean;
Begin
  DlGet := -1;
  DlLoc := '';
  If Not DlSplit(Url) Then
  Begin
    DlErr := 'Adresse non valable : ' + Url;
    Exit;
  End;
  If DlAbort <> 0 Then
  Begin
    DlGet := -2;
    Exit;
  End;
  DlState := DL_CONNECT;
  If Not DlOpen Then Exit;
  Px := (DlPxHost <> '') And Not DlDirect(DlHost);
  PathQ := DlPath;
  If Px And (DlScheme = 'http') Then PathQ := Url;
  Req := 'GET ' + PathQ + ' HTTP/1.1' + #13#10 + 'Host: ' + DlHost;
  If ((DlScheme = 'https') And (DlPort <> 443)) Or ((DlScheme = 'http') And (DlPort <> 80)) Then
    Req := Req + ':' + IStr(DlPort);
  Req := Req + #13#10 + 'User-Agent: OS2-Zero-EmulateurPC/1.0 (OS2-Zero)' + #13#10 + 'Accept: */*' + #13#10;
  If Not DlSendStr(Req) Then
  Begin
    DlClose;
    DlErr := 'Le serveur ' + DlHost + Fr(' a ferm`e la connexion.');
    Exit;
  End;
  If Not DlSendStr('Accept-Encoding: identity' + #13#10 + 'Connection: close' + #13#10#13#10) Then
  Begin
    DlClose;
    DlErr := 'Le serveur ' + DlHost + Fr(' a ferm`e la connexion.');
    Exit;
  End;
  If Not DlGetLine(Line) Then
  Begin
    DlClose;
    DlErr := 'Le serveur ' + DlHost + Fr(' a ferm`e la connexion sans r`epondre.');
    Exit;
  End;
  DlHttp := 0;
  K := Pos(' ', Line);
  If K > 0 Then DlHttp := DlNum(Copy(Line, K + 1, 3), 0);
  If (DlHttp < 100) Or (Copy(Line, 1, 5) <> 'HTTP/') Then
  Begin
    DlClose;
    DlErr := Fr('R`eponse illisible de ') + DlHost + ' (pas HTTP).';
    Exit;
  End;
  Clen := -1; Chunked := 0;
  Repeat
    If Not DlGetLine(Line) Then
    Begin
      DlClose;
      DlErr := Fr('R`eponse incompl`gte de ') + DlHost + '.';
      Exit;
    End;
    K := Pos(':', Line);
    If K > 0 Then
    Begin
      HN := DlLow(TrimS(Copy(Line, 1, K - 1))); HV := TrimS(Copy(Line, K + 1, 255));
      If HN = 'content-length' Then Clen := DlNum(HV, -1)
      Else If (HN = 'transfer-encoding') And (Pos('chunked', DlLow(HV)) > 0) Then Chunked := 1
      Else If HN = 'location' Then DlLoc := HV;
    End;
  Until Line = '';
  If DlHttp <> 200 Then
  Begin
    DlClose;
    DlGet := DlHttp;
    Exit;
  End;
  { 200 : le corps va dans le .TMP }
  If Chunked <> 0 Then Clen := -1;
  DlTotal := Clen;
  If Clen > 0 Then
  Begin
    K := DlFreeKb(DlTmp);
    If (K > 0) And (Clen Div 1024 + 64 > K) Then
    Begin
      DlClose;
      DlErr := 'Pas assez de place sur ' + Copy(DlDest, 1, 2) + ' : ' + IStr(Clen Div 1048576 + 1) + Fr(' Mo n`ecessaires, ') +
               IStr(K Div 1024) + ' Mo libres.';
      Exit;
    End;
  End;
  If Not DlCreateTmp Then
  Begin
    DlClose;
    Exit;
  End;
  DlState := DL_GET;
  DlWLen := 0; DlDone := 0; DlRtN := 0; DlRate := 0;
  DlTick;
  If Chunked <> 0 Then
  Begin
    Repeat
      If Not DlGetLine(Line) Then
      Begin
        DlErr := Fr('Connexion coup`ee pendant le t`el`echargement (') + IStr(DlDone) + Fr(' octets re`cus).');
        DlDropTmp; DlClose;
        Exit;
      End;
      Chunk := 0;
      K := 1;
      While (K <= Length(Line)) And (DlHexD(Line[K]) >= 0) Do
      Begin
        Chunk := Chunk * 16 + DlHexD(Line[K]);
        Inc(K);
      End;
      If Chunk = 0 Then
      Begin
        { fin : en-tetes de queue jusqu'a la ligne vide }
        Repeat Until (Not DlGetLine(Line)) Or (Line = '');
        Break;
      End;
      While Chunk > 0 Do
      Begin
        If DlAbort <> 0 Then
        Begin
          DlDropTmp; DlClose; DlGet := -2;
          Exit;
        End;
        N := DlBody(Chunk);
        If N <= 0 Then
        Begin
          If N <> -3 Then
            DlErr := Fr('Connexion coup`ee pendant le t`el`echargement (') + IStr(DlDone) + Fr(' octets re`cus).');
          DlDropTmp; DlClose;
          Exit;
        End;
        Chunk := Chunk - N;
      End;
      { CRLF apres le bloc }
      If Not DlGetLine(Line) Then
      Begin
        DlErr := Fr('Connexion coup`ee pendant le t`el`echargement (') + IStr(DlDone) + Fr(' octets re`cus).');
        DlDropTmp; DlClose;
        Exit;
      End;
    Until False;
  End
  Else
  Begin
    Got := 0;
    While (Clen < 0) Or (Got < Clen) Do
    Begin
      If DlAbort <> 0 Then
      Begin
        DlDropTmp; DlClose; DlGet := -2;
        Exit;
      End;
      If Clen >= 0 Then N := DlBody(Clen - Got) Else N := DlBody(DlWSz);
      If N = 0 Then
      Begin
        If Clen < 0 Then Break;
        DlErr := Fr('Transfert interrompu par ') + DlHost + ' (' + IStr(Got) + ' octets sur ' + IStr(Clen) + ').';
        DlDropTmp; DlClose;
        Exit;
      End;
      If N < 0 Then
      Begin
        If N <> -3 Then
        Begin
          If (DlTls = 0) And (NetSockErrno = 10060) Then
            DlErr := Fr('Connexion coup`ee : plus rien re`cu de ') + DlHost + ' depuis 60 s (' + IStr(Got) + ' octets).'
          Else
            DlErr := Fr('Connexion coup`ee pendant le t`el`echargement (') + IStr(Got) + Fr(' octets re`cus).');
        End;
        DlDropTmp; DlClose;
        Exit;
      End;
      Got := Got + N;
    End;
  End;
  DlClose;
  If Not DlFlush Then
  Begin
    DlDropTmp;
    Exit;
  End;
  Dummy := DosClose(DlFh);
  DlFh := -1;
  DlTotal := DlDone;
  DlGet := 200;
End;

Function DlHttpMsg(R : LongInt) : String;
Begin
  If R = 404 Then DlHttpMsg := Fr('Fichier introuvable sur le serveur (erreur HTTP 404).')
  Else If R = 410 Then DlHttpMsg := Fr('Fichier retir`e du serveur (erreur HTTP 410).')
  Else If (R = 401) Or (R = 403) Then DlHttpMsg := Fr('Acc`gs refus`e par le serveur (erreur HTTP ') + IStr(R) + ').'
  Else If R = 429 Then DlHttpMsg := Fr('Trop de demandes (erreur HTTP 429) : r`eessayez plus tard.')
  Else If R >= 500 Then DlHttpMsg := Fr('Erreur du serveur (HTTP ') + IStr(R) + Fr(') : r`eessayez plus tard.')
  Else DlHttpMsg := Fr('Le serveur a r`epondu : erreur HTTP ') + IStr(R) + '.';
End;

{ .TMP complet -> Dest (DosMove ; sinon recopie) }
Function DlRename : Boolean;
Var Hi, Ho, A, R, W : LongInt;
Begin
  DlRename := True;
  Dummy := DosDelete(DlZ(DlDest));
  If DlDosMove(DlZ(DlTmp), DlZ2(DlDest)) = 0 Then Exit;
  DlRename := False;
  Hi := -1; Ho := -1; A := 0;
  If DosOpen(DlZ(DlTmp), LongInt(@Hi), LongInt(@A), 0, 0, $01, $40, 0) <> 0 Then Hi := -1;
  A := 0;
  If DosOpen(DlZ2(DlDest), LongInt(@Ho), LongInt(@A), 0, 0, $12, $42, 0) <> 0 Then Ho := -1;
  If (Hi < 0) Or (Ho < 0) Then
  Begin
    If Hi >= 0 Then Dummy := DosClose(Hi);
    If Ho >= 0 Then Dummy := DosClose(Ho);
    DlErr := Fr('Impossible de cr`eer ') + DlDest + '.';
    Dummy := DosDelete(DlZ(DlTmp));
    Exit;
  End;
  Repeat
    R := 0;
    If DosRead(Hi, LongInt(@DlWBuf), DlWSz, LongInt(@R)) <> 0 Then R := -1;
    If R > 0 Then
    Begin
      W := 0;
      If (DosWrite(Ho, LongInt(@DlWBuf), R, LongInt(@W)) <> 0) Or (W <> R) Then R := -2;
    End;
  Until R <= 0;
  Dummy := DosClose(Hi);
  Dummy := DosClose(Ho);
  Dummy := DosDelete(DlZ(DlTmp));
  If R < 0 Then
  Begin
    Dummy := DosDelete(DlZ(DlDest));
    If R = -2 Then DlErr := Fr('Disque plein : impossible d''`ecrire ') + DlDest + '.'
    Else DlErr := 'Lecture impossible de ' + DlTmp + '.';
    Exit;
  End;
  DlRename := True;
End;

Function DlWorker(Arg : LongInt) : LongInt;
Var Url : String; R, Hops : LongInt; Again : Boolean;
Begin
  DlWorker := 0;
  Url := DlUrl; Hops := 0;
  DlMkDirs(DirOf(DlDest));
  Repeat
    Again := False;
    R := DlGet(Url);
    If (R = 301) Or (R = 302) Or (R = 303) Or (R = 307) Or (R = 308) Then
    Begin
      Inc(Hops);
      If DlLoc = '' Then
      Begin
        DlErr := 'Redirection (HTTP ' + IStr(R) + ') sans adresse.';
        R := -1;
      End
      Else If Hops > 8 Then
      Begin
        DlErr := 'Trop de redirections (' + Url + ').';
        R := -1;
      End
      Else
      Begin
        Url := DlJoin(Url, DlLoc);
        Again := True;
      End;
    End;
  Until Not Again;
  DlClose;
  If R = -2 Then
  Begin
    DlDropTmp;
    DlState := DL_CANCEL;
    Exit;
  End;
  If (R <> 200) And (R <> -1) Then DlErr := DlHttpMsg(R);
  If R <> 200 Then
  Begin
    DlDropTmp;
    DlState := DL_ERROR;
    Exit;
  End;
  If DlAbort <> 0 Then
  Begin
    DlDropTmp;
    DlState := DL_CANCEL;
    Exit;
  End;
  If Not DlRename Then
  Begin
    DlState := DL_ERROR;
    Exit;
  End;
  DlState := DL_DONE;
End;

Function DlBusy : Boolean;
Begin
  DlBusy := (DlState = DL_CONNECT) Or (DlState = DL_GET);
End;

{ lance le telechargement de Url dans le fichier Dest (fil a part) }
Procedure DlStart(Url, Dest : String);
Begin
  If DlBusy Then Exit;
  DlUrl := TrimS(Url); DlDest := TrimS(Dest); DlTmp := DlDest + '.TMP';
  DlErr := ''; DlTotal := -1; DlDone := 0; DlAbort := 0; DlRate := 0; DlHttp := 0;
  DlRtN := 0; DlFh := -1; DlConn := 0; DlTls := 0; DlRPos := 0; DlRLen := 0; DlWLen := 0;
  DlT0 := NowMs;
  DlReadProxy;
  DlState := DL_CONNECT;
  If DosCreateThread(LongInt(@DlTid), LongInt(@DlWorker), 0, 0, 131072) <> 0 Then Dummy := DlWorker(0);
End;

{ essai : telecharge, attend la fin, verifie la taille et la somme CRC-32
  du fichier obtenu ; resultat sur COM1 }
Procedure DlSelfTest(Url, Dest : String);
Var T, Last, H, A, N, Crc, Sz, K, J, C : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    C := K;
    For J := 1 To 8 Do
      If (C And 1) <> 0 Then C := ((C Shr 1) And $7FFFFFFF) Xor LongInt($EDB88320) Else C := (C Shr 1) And $7FFFFFFF;
    DlCrcT[K] := C;
  End;
  Log('DL : ' + Url + ' -> ' + Dest);
  T := NowMs; Last := T;
  DlStart(Url, Dest);
  If DlPxHost <> '' Then Log('DL : proxy ' + DlPxHost + ':' + IStr(DlPxPort));
  While DlBusy Do
  Begin
    Dummy := DosSleep(100);
    If (DlTestCut > 0) And (DlDone >= DlTestCut) Then DlAbort := 1;
    If NowMs - Last >= 5000 Then
    Begin
      Last := NowMs;
      Log('DL : ' + IStr(DlDone) + ' / ' + IStr(DlTotal) + ' octets, ' + IStr(DlRate Div 1024) + ' Ko/s');
    End;
  End;
  T := NowMs - T;
  If DlState = DL_CANCEL Then
  Begin
    Log(Fr('DL : annul`e apr`gs ') + IStr(DlDone) + ' octets ; .TMP ' + IStr(Ord(FExists(DlTmp))) + ' ; destination ' +
        IStr(Ord(FExists(DlDest))));
    Exit;
  End;
  If DlState <> DL_DONE Then
  Begin
    Log('DL : erreur ' + DlErr + ' ; .TMP ' + IStr(Ord(FExists(DlTmp))));
    Exit;
  End;
  { relecture du fichier final }
  H := FOpen(Dest, False);
  If H < 0 Then
  Begin
    Log(Fr('DL : erreur fichier ') + Dest + ' introuvable');
    Exit;
  End;
  Crc := -1; Sz := 0;
  Repeat
    N := 0;
    If DosRead(H, LongInt(@DlWBuf), DlWSz, LongInt(@N)) <> 0 Then N := 0;
    For K := 0 To N - 1 Do
      Crc := DlCrcT[(Crc Xor DlWBuf[K]) And 255] Xor ((Crc Shr 8) And $00FFFFFF);
    Sz := Sz + N;
  Until N <= 0;
  Dummy := DosClose(H);
  Crc := Crc Xor -1;
  If T <= 0 Then T := 1;
  Log('DL : ok ' + IStr(Sz) + ' octets CRC32 ' + Hex(Crc, 8) + ' (' + IStr(T) + ' ms, ' +
      IStr((Sz Div T) * 1000 Div 1024) + ' Ko/s ; annonce ' + IStr(DlTotal) + ' ; .TMP ' + IStr(Ord(FExists(DlTmp))) + ')');
End;

{ ==================================================================== }
{ Machines : fichiers .vbox (XML de VirtualBox) et registre (OS2.INI)  }
{ ==================================================================== }

Var
  Vms : Array[0..MaxVm - 1] Of TVm;
  NVm, CurVm : LongInt;
  XBuf : Array[0..65535] Of Byte;
  XLen : LongInt;
  Seed : LongInt;

Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  Rnd := (Seed Shr 8) Mod N;
End;

Function NewUuid : String;
Var S : String; K : LongInt;
Begin
  S := '{';
  For K := 1 To 32 Do
  Begin
    If (K = 9) Or (K = 13) Or (K = 17) Or (K = 21) Then S := S + '-';
    If K = 13 Then S := S + '4'
    Else S := S + Hex(Rnd(16), 1);
  End;
  S := S + '}';
  For K := 1 To Length(S) Do If (S[K] >= 'A') And (S[K] <= 'F') Then S[K] := Chr(Ord(S[K]) + 32);
  NewUuid := S;
End;

{ ---- lecture du XML : recherche de balises et d'attributs ---- }

Function XRead(Path : String) : Boolean;
Var H, N : LongInt;
Begin
  XRead := False; XLen := 0;
  H := FOpen(Path, False);
  If H < 0 Then Exit;
  N := FSize(H);
  If N > 65000 Then N := 65000;
  If N > 0 Then
    If FRead(H, 0, LongInt(@XBuf), N) Then XLen := N;
  Dummy := DosClose(H);
  XBuf[XLen] := 0;
  XRead := XLen > 0;
End;

{ position de la balise <Tag (a partir de From), -1 sinon }
Function XFind(Tag : String; From : LongInt) : LongInt;
Var I, K : LongInt; Ok : Boolean;
Begin
  XFind := -1;
  Tag := '<' + Tag;
  I := From;
  While I <= XLen - Length(Tag) Do
  Begin
    Ok := True;
    K := 1;
    While Ok And (K <= Length(Tag)) Do
    Begin
      If XBuf[I + K - 1] <> Ord(Tag[K]) Then Ok := False;
      Inc(K);
    End;
    If Ok Then
      If (XBuf[I + Length(Tag)] <= 32) Or (XBuf[I + Length(Tag)] = Ord('>')) Or
         (XBuf[I + Length(Tag)] = Ord('/')) Then
      Begin
        XFind := I;
        Exit;
      End;
    Inc(I);
  End;
End;

{ fin de la balise ouvrante en P (position du '>') }
Function XTagEnd(P : LongInt) : LongInt;
Begin
  While (P < XLen) And (XBuf[P] <> Ord('>')) Do Inc(P);
  XTagEnd := P;
End;

{ valeur de l'attribut Name de la balise en P }
Function XAttr(P : LongInt; Name : String) : String;
Var E, I, K : LongInt; Ok : Boolean; S : String; Q : Byte;
Begin
  XAttr := '';
  If P < 0 Then Exit;
  E := XTagEnd(P);
  Name := ' ' + Name + '=';
  I := P;
  While I < E Do
  Begin
    Ok := True;
    K := 1;
    While Ok And (K <= Length(Name)) Do
    Begin
      If (K = 1) Then
      Begin
        If XBuf[I] > 32 Then Ok := False;
      End
      Else If XBuf[I + K - 1] <> Ord(Name[K]) Then Ok := False;
      Inc(K);
    End;
    If Ok Then
    Begin
      I := I + Length(Name);
      Q := XBuf[I];
      Inc(I);
      S := '';
      While (I < E) And (XBuf[I] <> Q) And (Length(S) < 250) Do
      Begin
        S := S + Chr(XBuf[I]);
        Inc(I);
      End;
      { entites courantes }
      K := Pos('&amp;', S);
      While K > 0 Do
      Begin
        Delete(S, K + 1, 4);
        K := Pos('&amp;', S);
      End;
      XAttr := S;
      Exit;
    End;
    Inc(I);
  End;
End;

{ chemin d'un disque relatif au dossier du fichier .vbox ; un chemin
  d'un autre systeme (Linux, Mac) se ramene au nom du fichier }
Function VmPath(Vbox, Loc : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(Loc) Do If Loc[K] = '/' Then Loc[K] := '\';
  If Loc = '' Then VmPath := ''
  Else If (Length(Loc) > 2) And (Loc[2] = ':') Then
  Begin
    If FExists(Loc) Then VmPath := Loc Else VmPath := DirOf(Vbox) + NameOf(Loc);
  End
  Else If Loc[1] = '\' Then VmPath := DirOf(Vbox) + NameOf(Loc)
  Else VmPath := DirOf(Vbox) + Loc;
End;

{ emplacement du disque d'identifiant U (MediaRegistry) }
Function XMedia(Vbox, U : String) : String;
Var P : LongInt;
Begin
  XMedia := '';
  P := XFind('HardDisk', 0);
  While P >= 0 Do
  Begin
    If UpS(XAttr(P, 'uuid')) = UpS(U) Then
    Begin
      XMedia := VmPath(Vbox, XAttr(P, 'location'));
      Exit;
    End;
    P := XFind('HardDisk', P + 5);
  End;
  P := XFind('Image', 0);
  While P >= 0 Do
  Begin
    If (UpS(XAttr(P, 'uuid')) = UpS(U)) And (XAttr(P, 'location') <> '') Then
    Begin
      XMedia := VmPath(Vbox, XAttr(P, 'location'));
      Exit;
    End;
    P := XFind('Image', P + 5);
  End;
End;

{ machine decrite par un fichier .vbox (VirtualBox 1.x) }
Function VmLoad(Path : String; Var V : TVm) : Boolean;
Var P, Q, E, NHd : LongInt; T, U : String;
Begin
  VmLoad := False;
  If Not XRead(Path) Then Exit;
  P := XFind('Machine', 0);
  If P < 0 Then Exit;
  V.Used := True;
  V.Vbox := Path;
  V.Name := XAttr(P, 'name');
  If V.Name = '' Then V.Name := BaseOf(Path);
  V.OsType := XAttr(P, 'OSType');
  V.Uuid := XAttr(P, 'uuid');
  V.MemMb := 32;
  Q := XFind('Memory', 0);
  If Q >= 0 Then V.MemMb := SVal(XAttr(Q, 'RAMSize'));
  If V.MemMb < 2 Then V.MemMb := 2;
  If V.MemMb > 128 Then V.MemMb := 128;
  V.Hd0 := ''; V.Hd1 := ''; V.Fd := ''; V.Hd0Uuid := ''; V.Hd1Uuid := ''; V.BootFd := 0;
  V.Cd := ''; V.CdUuid := ''; V.BootCd := 0; V.Distro := '';
  { ordre d'amorcage : la disquette ou le CD-ROM (DVD) avant le disque dur ? }
  Q := XFind('Order', 0);
  If Q >= 0 Then
  Begin
    If (XAttr(Q, 'position') = '1') And (XAttr(Q, 'device') = 'Floppy') Then V.BootFd := 1;
    If (XAttr(Q, 'position') = '1') And (XAttr(Q, 'device') = 'DVD') Then V.BootCd := 1;
  End;
  { distribution telechargee (attribut de Virtualisation, ignore par VirtualBox) }
  Q := XFind('Description', 0);
  If Q >= 0 Then V.Distro := XAttr(Q, 'distribution');
  { processeur emule (attribut de l'Emulateur PC, ignore par VirtualBox
    et par Virtualisation) : 80386 sans attribut, sauf pour une machine
    de Virtualisation qui installe OS2-Zero ou Pasdows95 (Pentium Pro,
    leur noyau demande les pages de 4 Mo) }
  V.Cpu := CPU_80386;
  If (V.Distro = 'OS2-Zero') Or (V.Distro = 'Pasdows95') Then V.Cpu := CPU_P6;
  If Q >= 0 Then
  Begin
    If XAttr(Q, 'emulateur') = '8086' Then V.Cpu := CPU_8086;
    If XAttr(Q, 'emulateur') = 'PentiumPro' Then V.Cpu := CPU_P6;
  End;
  NHd := 0;
  Q := XFind('AttachedDevice', 0);
  While Q >= 0 Do
  Begin
    T := XAttr(Q, 'type');
    E := XFind('Image', Q);
    U := '';
    If (E > Q) And ((XFind('AttachedDevice', Q + 5) < 0) Or (E < XFind('AttachedDevice', Q + 5))) Then
      U := XAttr(E, 'uuid');
    If (T = 'HardDisk') And (U <> '') Then
    Begin
      If NHd = 0 Then Begin V.Hd0 := XMedia(Path, U); V.Hd0Uuid := U; End
      Else If NHd = 1 Then Begin V.Hd1 := XMedia(Path, U); V.Hd1Uuid := U; End;
      Inc(NHd);
    End;
    If (T = 'Floppy') And (U <> '') Then V.Fd := XMedia(Path, U);
    If (T = 'DVD') And (U <> '') Then Begin V.Cd := XMedia(Path, U); V.CdUuid := U; End;
    Q := XFind('AttachedDevice', Q + 5);
  End;
  { sans controleur : premier disque du registre des supports }
  If V.Hd0 = '' Then
  Begin
    Q := XFind('HardDisk', 0);
    If Q >= 0 Then
    Begin
      V.Hd0 := VmPath(Path, XAttr(Q, 'location'));
      V.Hd0Uuid := XAttr(Q, 'uuid');
    End;
  End;
  VmLoad := True;
End;

{ ---- ecriture du .vbox ---- }
Var
  WH, WPos : LongInt;

Procedure WOut(S : String);
Var B : Array[0..259] Of Byte; K : LongInt;
Begin
  S := S + Chr(13) + Chr(10);
  For K := 1 To Length(S) Do B[K - 1] := Ord(S[K]);
  If FWrite(WH, WPos, LongInt(@B), Length(S)) Then WPos := WPos + Length(S);
End;

{ emplacement d'un disque dans le .vbox : relatif s'il est dans le dossier
  de la machine, sinon chemin complet }
Function LocOf(Vbox, Disk : String) : String;
Begin
  If UpS(DirOf(Vbox)) = UpS(DirOf(Disk)) Then LocOf := NameOf(Disk) Else LocOf := Disk;
End;

Function DiskFmt(P : String) : String;
Var E : String;
Begin
  E := ExtOf(P);
  If E = 'VHD' Then DiskFmt := 'VHD'
  Else If E = 'VDI' Then DiskFmt := 'VDI'
  Else If E = 'VMDK' Then DiskFmt := 'VMDK'
  Else DiskFmt := 'RAW';
End;

Function VmSave(Var V : TVm) : Boolean;
Var T : String;
Begin
  VmSave := False;
  If V.Uuid = '' Then V.Uuid := NewUuid;
  If (V.Hd0 <> '') And (V.Hd0Uuid = '') Then V.Hd0Uuid := NewUuid;
  If (V.Hd1 <> '') And (V.Hd1Uuid = '') Then V.Hd1Uuid := NewUuid;
  If (V.Cd <> '') And (V.CdUuid = '') Then V.CdUuid := NewUuid;
  If V.OsType = '' Then V.OsType := 'DOS';
  Dummy := DosDelete(Z(V.Vbox));
  WH := FCreate(V.Vbox);
  If WH < 0 Then Exit;
  WPos := 0;
  WOut('<?xml version="1.0"?>');
  WOut('<!-- Emulateur PC d''OS2-Zero (format de VirtualBox) -->');
  WOut('<VirtualBox xmlns="http://www.virtualbox.org/" version="1.16-windows">');
  WOut('  <Machine uuid="' + V.Uuid + '" name="' + V.Name + '" OSType="' + V.OsType + '" snapshotFolder="Snapshots">');
  WOut('    <MediaRegistry>');
  WOut('      <HardDisks>');
  If V.Hd0 <> '' Then
    WOut('        <HardDisk uuid="' + V.Hd0Uuid + '" location="' + LocOf(V.Vbox, V.Hd0) + '" format="' + DiskFmt(V.Hd0) +
         '" type="Normal"/>');
  If V.Hd1 <> '' Then
    WOut('        <HardDisk uuid="' + V.Hd1Uuid + '" location="' + LocOf(V.Vbox, V.Hd1) + '" format="' + DiskFmt(V.Hd1) +
         '" type="Normal"/>');
  WOut('      </HardDisks>');
  If V.Cd <> '' Then
  Begin
    WOut('      <DVDImages>');
    WOut('        <Image uuid="' + V.CdUuid + '" location="' + LocOf(V.Vbox, V.Cd) + '"/>');
    WOut('      </DVDImages>');
  End;
  If V.Fd <> '' Then
  Begin
    WOut('      <FloppyImages>');
    WOut('        <Image uuid="{0f0f0f0f-0000-4000-8000-000000000001}" location="' + V.Fd + '"/>');
    WOut('      </FloppyImages>');
  End;
  WOut('    </MediaRegistry>');
  If V.Cpu = CPU_8086 Then T := '8086' Else If V.Cpu = CPU_P6 Then T := 'PentiumPro' Else T := '80386';
  If V.Distro <> '' Then WOut('    <Description distribution="' + V.Distro + '" emulateur="' + T + '"/>')
  Else WOut('    <Description emulateur="' + T + '"/>');
  WOut('    <Hardware>');
  WOut('      <CPU>');
  WOut('        <HardwareVirtExLargePages enabled="false"/>');
  WOut('      </CPU>');
  WOut('      <Memory RAMSize="' + IStr(V.MemMb) + '"/>');
  WOut('      <Boot>');
  If V.BootCd <> 0 Then
  Begin
    WOut('        <Order position="1" device="DVD"/>');
    WOut('        <Order position="2" device="HardDisk"/>');
    WOut('        <Order position="3" device="Floppy"/>');
  End
  Else If V.BootFd <> 0 Then
  Begin
    WOut('        <Order position="1" device="Floppy"/>');
    WOut('        <Order position="2" device="HardDisk"/>');
  End
  Else
  Begin
    WOut('        <Order position="1" device="HardDisk"/>');
    WOut('        <Order position="2" device="Floppy"/>');
  End;
  WOut('      </Boot>');
  WOut('      <Display VRAMSize="8"/>');
  WOut('    </Hardware>');
  WOut('    <StorageControllers>');
  WOut('      <StorageController name="IDE" type="PIIX4" PortCount="2" useHostIOCache="true" Bootable="true">');
  If V.Hd0 <> '' Then
  Begin
    WOut('        <AttachedDevice type="HardDisk" hotpluggable="false" port="0" device="0">');
    WOut('          <Image uuid="' + V.Hd0Uuid + '"/>');
    WOut('        </AttachedDevice>');
  End;
  If V.Hd1 <> '' Then
  Begin
    WOut('        <AttachedDevice type="HardDisk" hotpluggable="false" port="0" device="1">');
    WOut('          <Image uuid="' + V.Hd1Uuid + '"/>');
    WOut('        </AttachedDevice>');
  End;
  If V.Cd <> '' Then
  Begin
    WOut('        <AttachedDevice passthrough="false" type="DVD" hotpluggable="false" port="1" device="0">');
    WOut('          <Image uuid="' + V.CdUuid + '"/>');
    WOut('        </AttachedDevice>');
  End;
  WOut('      </StorageController>');
  WOut('      <StorageController name="Floppy" type="I82078" PortCount="1" useHostIOCache="true" Bootable="true">');
  WOut('        <AttachedDevice type="Floppy" hotpluggable="false" port="0" device="0">');
  If V.Fd <> '' Then WOut('          <Image uuid="{0f0f0f0f-0000-4000-8000-000000000001}"/>');
  WOut('        </AttachedDevice>');
  WOut('      </StorageController>');
  WOut('    </StorageControllers>');
  WOut('  </Machine>');
  WOut('</VirtualBox>');
  Dummy := DosClose(WH);
  VmSave := True;
End;

{ ---- registre : liste des fichiers .vbox dans OS2.INI ---- }

Procedure RegSave;
Var K : LongInt;
Begin
  IniWrite('Machines', IStr(NVm));
  For K := 0 To NVm - 1 Do IniWrite('Machine' + IStr(K), Vms[K].Vbox);
End;

Function VmAddFile(Path : String) : LongInt;
Var K : LongInt; V : TVm;
Begin
  VmAddFile := -1;
  For K := 0 To NVm - 1 Do
    If UpS(Vms[K].Vbox) = UpS(Path) Then
    Begin
      VmAddFile := K;
      Exit;
    End;
  If NVm >= MaxVm Then Exit;
  If Not VmLoad(Path, V) Then Exit;
  Vms[NVm] := V;
  VmAddFile := NVm;
  Inc(NVm);
End;

{ dossier des machines de l'Emulateur PC : C:\EMULPC, ou D:\EMULPC si C:
  est en lecture seule (OS2-Zero amorce depuis son CD-ROM) ; celles de
  Virtualisation sont dans C:\VMS }
Var
  VmsRootS : String;

Function VmsDir : String;
Var H : LongInt; D : String; K : LongInt;
Begin
  If VmsRootS = '' Then
  Begin
    VmsRootS := 'C:\EMULPC\';
    For K := 0 To 1 Do
    Begin
      D := Chr(Ord('C') + K) + ':\EMULPC';
      Dummy := DosCreateDir(Z(D), 0);
      H := FCreate(D + '\EMULPC.TMP');
      If H >= 0 Then
      Begin
        Dummy := DosClose(H);
        Dummy := DosDelete(Z(D + '\EMULPC.TMP'));
        VmsRootS := D + '\';
        Break;
      End;
    End;
  End;
  VmsDir := VmsRootS;
End;

{ machine creee pour un disque seul (.vhd, .vdi, .img) : son .vbox est
  ecrit a cote du disque }
Function VmFromDisk(Disk : String) : LongInt;
Var V : TVm; K : LongInt;
Begin
  VmFromDisk := -1;
  For K := 0 To NVm - 1 Do
    If UpS(Vms[K].Hd0) = UpS(Disk) Then
    Begin
      VmFromDisk := K;
      Exit;
    End;
  If NVm >= MaxVm Then Exit;
  V.Used := True;
  V.Name := BaseOf(Disk);
  For K := 1 To Length(V.Name) Do If V.Name[K] = '_' Then V.Name[K] := ' ';
  V.OsType := 'DOS'; V.MemMb := 32; V.Hd0 := Disk; V.Hd1 := ''; V.Fd := ''; V.BootFd := 0;
  V.Cd := ''; V.CdUuid := ''; V.BootCd := 0; V.Distro := ''; V.Cpu := CPU_80386;
  V.Uuid := ''; V.Hd0Uuid := ''; V.Hd1Uuid := '';
  V.Vbox := DirOf(Disk) + BaseOf(Disk) + '.VBOX';
  If ExtOf(Disk) = 'ISO' Then
  Begin
    { CD-ROM seul : machine amorcee par le CD-ROM, sans disque dur }
    V.Hd0 := ''; V.Cd := Disk; V.BootCd := 1;
  End;
  If FExists(V.Vbox) Then
  Begin
    VmFromDisk := VmAddFile(V.Vbox);
    Exit;
  End;
  If Not VmSave(V) Then
  Begin
    { dossier en lecture seule (CD-ROM) : .vbox dans C:\EMULPC }
    V.Vbox := VmsDir + BaseOf(Disk) + '.VBOX';
    If Not VmSave(V) Then Exit;
  End;
  Vms[NVm] := V;
  VmFromDisk := NVm;
  Inc(NVm);
End;

Function FindName(A : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To RdB(A + 28) - 1 Do S := S + Chr(RdB(A + 29 + K));
  FindName := S;
End;

{ dossier C:\EMULPC : machines (.vbox) et disques sans machine }
Procedure ScanDir(Dir : String; Depth : LongInt);
Var Buf : Array[0..299] Of Byte; HD, Cnt, R : LongInt; N, E : String; Attr : LongInt;
Begin
  HD := -1; Cnt := 1;
  R := DosFindFirst(Z(Dir + '*.*'), LongInt(@HD), $37, LongInt(@Buf), SizeOf(Buf), LongInt(@Cnt), 1);
  While (R = 0) And (Cnt > 0) Do
  Begin
    N := FindName(LongInt(@Buf));
    Attr := RdL(LongInt(@Buf) + 24);
    If (N <> '.') And (N <> '..') Then
    Begin
      E := ExtOf(N);
      If (Attr And $10) <> 0 Then
      Begin
        If Depth < 1 Then ScanDir(Dir + N + '\', Depth + 1);
      End
      Else If E = 'VBOX' Then Dummy := VmAddFile(Dir + N);
    End;
    Cnt := 1;
    R := DosFindNext(HD, LongInt(@Buf), SizeOf(Buf), LongInt(@Cnt));
  End;
  If HD <> -1 Then Dummy := DosFindClose(HD);
  { disques sans .vbox }
  HD := -1; Cnt := 1;
  R := DosFindFirst(Z(Dir + '*.*'), LongInt(@HD), $27, LongInt(@Buf), SizeOf(Buf), LongInt(@Cnt), 1);
  While (R = 0) And (Cnt > 0) Do
  Begin
    N := FindName(LongInt(@Buf));
    E := ExtOf(N);
    If (E = 'VHD') Or (E = 'VDI') Then
      If Not FExists(Dir + BaseOf(N) + '.VBOX') Then Dummy := VmFromDisk(Dir + N);
    Cnt := 1;
    R := DosFindNext(HD, LongInt(@Buf), SizeOf(Buf), LongInt(@Cnt));
  End;
  If HD <> -1 Then Dummy := DosFindClose(HD);
End;

Procedure RegLoad;
Var N, K : LongInt; P : String;
Begin
  NVm := 0;
  N := SVal(IniRead('Machines'));
  For K := 0 To N - 1 Do
  Begin
    P := IniRead('Machine' + IStr(K));
    If (P <> '') And FExists(P) Then Dummy := VmAddFile(P);
  End;
  ScanDir(VmsDir, 0);
  RegSave;
End;

{ ==================================================================== }
{ Disques : VHD (fixe, dynamique), VDI (fixe, dynamique), brut, VMDK   }
{ plat ; disque 0 et 1 (80h, 81h), disquette (00h), CD-ROM ISO 9660    }
{ (unite 3, E0h) et image El Torito emulee (unite 4 : disquette ou     }
{ disque dur dans l'image du CD-ROM, meme fichier)                     }
{ ==================================================================== }

Const
  MaxBat = 16384;
  NDk = 5;
  DkCd = 3; DkEmu = 4;

Var
  DkH, DkKind, DkSect, DkCyl, DkHeads, DkSpt, DkRO, DkBlkSec, DkBmp, DkTbl, DkEnd, DkNBlk : Array[0..NDk - 1] Of LongInt;
  DkData, DkExtra, DkAlloc, DkReads, DkWrites : Array[0..NDk - 1] Of LongInt;
  DkPath, DkFmt : Array[0..NDk - 1] Of String;
  DkFoot : Array[0..NDk * 512 - 1] Of Byte;
  Bat : Array[0..NDk * MaxBat - 1] Of LongInt;
  SecBuf : Array[0..4095] Of Byte;
  ZBuf : Array[0..32767] Of Byte;
  DkErr : String;
  { El Torito : CdEmu = type de l'entree d'amorce (0 sans emulation,
    1 a 3 disquette de 1,2, 1,44 ou 2,88 Mo, 4 disque dur), CdOn = vrai
    si le CD-ROM est amorcable ; CdEmuOn : emulation active (amorce par
    le CD-ROM, jusqu'a INT 13h AX=4B00h) }
  CdOn, CdEmuOn : Boolean;
  { changement de support demande par la fenetre, fait par la tache de la
    machine : 1 CD-ROM insere (MedPath), 2 CD-ROM ejecte, 3 disquette
    inseree, 4 disquette ejectee }
  MedReq : LongInt;
  MedPath : String;
  FdChanged, MedMsgUntil : LongInt;  { MedMsgUntil : fin du message du changement }
  CdEmu, CdBootLba, CdBootCnt, CdLoadSeg : LongInt;

{ somme de controle des en-tetes VHD : complement a un de la somme des
  octets (champ de la somme a zero) }
Function VhdSum(A, N, SumOff : LongInt) : LongInt;
Var K, S : LongInt;
Begin
  S := 0;
  For K := 0 To N - 1 Do
    If (K < SumOff) Or (K >= SumOff + 4) Then S := S + RdB(A + K);
  VhdSum := Not S;
End;

{ geometrie CHS d'un disque VHD (annexe de la specification) }
Procedure VhdGeom(Secs : LongInt; Var C, H, S : LongInt);
Var Cth : LongInt;
Begin
  If Secs > 65535 * 16 * 255 Then Secs := 65535 * 16 * 255;
  If Secs >= 65535 * 16 * 63 Then
  Begin
    S := 255; H := 16; Cth := Secs Div S;
  End
  Else
  Begin
    S := 17; Cth := Secs Div S;
    H := (Cth + 1023) Div 1024;
    If H < 4 Then H := 4;
    If (Cth >= H * 1024) Or (H > 16) Then
    Begin
      S := 31; H := 16; Cth := Secs Div S;
    End;
    If Cth >= H * 1024 Then
    Begin
      S := 63; H := 16; Cth := Secs Div S;
    End;
  End;
  C := Cth Div H;
End;

{ creer un VHD dynamique de Mb Mo (blocs de 2 Mo) }
Function VhdCreate(Path : String; Mb : LongInt) : Boolean;
Var H, Secs, NB, TblSz, C, Hd, S, K, Pos : LongInt; F, D : Array[0..1023] Of Byte;
Begin
  VhdCreate := False;
  If (Mb < 1) Or (Mb > 32000) Then Exit;
  Dummy := DosDelete(Z(Path));
  H := FCreate(Path);
  If H < 0 Then Exit;
  Secs := Mb * 2048;
  NB := (Mb + 1) Div 2;
  TblSz := ((NB * 4) + 511) And Not 511;
  { pied de page }
  ZeroB(LongInt(@F), 512);
  PutZ(LongInt(@F), 'conectix');
  WrBE(LongInt(@F) + 8, 2); WrBE(LongInt(@F) + 12, $00010000);
  WrBE(LongInt(@F) + 16, 0); WrBE(LongInt(@F) + 20, 512);
  WrBE(LongInt(@F) + 24, 838000000 + Rnd(100000));
  WrB(LongInt(@F) + 28, Ord('o')); WrB(LongInt(@F) + 29, Ord('s')); WrB(LongInt(@F) + 30, Ord('2'));
  WrB(LongInt(@F) + 31, Ord('z'));
  WrBE(LongInt(@F) + 32, $00010000); WrBE(LongInt(@F) + 36, $5769326B);
  WrBE(LongInt(@F) + 40, Mb Shr 12); WrBE(LongInt(@F) + 44, Mb Shl 20);
  WrBE(LongInt(@F) + 48, Mb Shr 12); WrBE(LongInt(@F) + 52, Mb Shl 20);
  VhdGeom(Secs, C, Hd, S);
  WrB(LongInt(@F) + 56, C Shr 8); WrB(LongInt(@F) + 57, C And 255);
  WrB(LongInt(@F) + 58, Hd); WrB(LongInt(@F) + 59, S);
  WrBE(LongInt(@F) + 60, 3);
  For K := 0 To 15 Do WrB(LongInt(@F) + 68 + K, Rnd(256));
  WrB(LongInt(@F) + 74, (RdB(LongInt(@F) + 74) And $0F) Or $40);
  WrBE(LongInt(@F) + 64, VhdSum(LongInt(@F), 512, 64));
  { en-tete dynamique }
  ZeroB(LongInt(@D), 1024);
  PutZ(LongInt(@D), 'cxsparse');
  WrBE(LongInt(@D) + 8, -1); WrBE(LongInt(@D) + 12, -1);
  WrBE(LongInt(@D) + 16, 0); WrBE(LongInt(@D) + 20, 1536);
  WrBE(LongInt(@D) + 24, $00010000);
  WrBE(LongInt(@D) + 28, NB);
  WrBE(LongInt(@D) + 32, $200000);
  WrBE(LongInt(@D) + 36, VhdSum(LongInt(@D), 1024, 36));
  Pos := 0;
  If Not FWrite(H, 0, LongInt(@F), 512) Then Begin Dummy := DosClose(H); Exit; End;
  If FWrite(H, 512, LongInt(@D), 1024) Then ;
  { table des blocs : FFFFFFFFh (non alloues) }
  For K := 0 To 511 Do WrB(LongInt(@ZBuf) + K, $FF);
  Pos := 1536;
  While Pos < 1536 + TblSz Do
  Begin
    If FWrite(H, Pos, LongInt(@ZBuf), 512) Then ;
    Pos := Pos + 512;
  End;
  For K := 0 To 511 Do WrB(LongInt(@ZBuf) + K, 0);
  If FWrite(H, Pos, LongInt(@F), 512) Then ;
  Dummy := DosClose(H);
  VhdCreate := True;
End;

Procedure DkClose(D : LongInt);
Begin
  { l'unite emulee partage le fichier du CD-ROM }
  If (D <> DkEmu) And (DkH[D] >= 0) Then Dummy := DosClose(DkH[D]);
  DkH[D] := -1; DkKind[D] := 0; DkSect[D] := 0; DkData[D] := 0;
  If D = DkCd Then
  Begin
    DkH[DkEmu] := -1; DkKind[DkEmu] := 0; DkSect[DkEmu] := 0;
    CdOn := False; CdEmuOn := False;
  End;
End;

{ geometrie BIOS : celle de la table des partitions (fin de la premiere
  partition), sinon traduction LBA (16 a 255 tetes, 63 secteurs) }
Procedure DkGeom(D : LongInt);
Var A, K, H, S, T : LongInt;
Begin
  T := DkSect[D];
  If (D = 2) Or ((D = DkEmu) And (CdEmu < 4)) Then
  Begin
    DkHeads[D] := 2;
    Case T Of
      720 : Begin DkCyl[D] := 40; DkSpt[D] := 9; End;
      1440 : Begin DkCyl[D] := 80; DkSpt[D] := 9; End;
      2400 : Begin DkCyl[D] := 80; DkSpt[D] := 15; End;
      5760 : Begin DkCyl[D] := 80; DkSpt[D] := 36; End;
    Else
      DkCyl[D] := 80; DkSpt[D] := 18;
    End;
    Exit;
  End;
  H := 0; S := 0;
  A := LongInt(@SecBuf);
  If (RdB(A + 510) = $55) And (RdB(A + 511) = $AA) Then
    For K := 0 To 3 Do
      If (H = 0) And (RdB(A + 446 + K * 16 + 4) <> 0) And ((RdB(A + 446 + K * 16 + 6) And 63) <> 0) Then
      Begin
        H := RdB(A + 446 + K * 16 + 5) + 1;
        S := RdB(A + 446 + K * 16 + 6) And 63;
      End;
  { geometrie improbable (moins de 2 tetes ou de 9 secteurs, disque de
    plus de 8 Mo) : traduction LBA }
  If (H < 2) Or (S < 9) Then If T > 16384 Then H := 0;
  If (H < 1) Or (S < 1) Then
  Begin
    S := 63;
    If T <= 1024 * 16 * 63 Then H := 16
    Else If T <= 1024 * 32 * 63 Then H := 32
    Else If T <= 1024 * 64 * 63 Then H := 64
    Else If T <= 1024 * 128 * 63 Then H := 128
    Else H := 255;
  End;
  DkHeads[D] := H; DkSpt[D] := S;
  DkCyl[D] := MinI(1024, T Div (H * S));
  If DkCyl[D] < 1 Then DkCyl[D] := 1;
End;

Function DkReadSec(D, Lba, Buf : LongInt) : Boolean; Forward;

Function DkOpen(D : LongInt; Path : String) : Boolean;
Var H, Sz, A, K, N, P, Fo, E : LongInt; S, L : String; Ok : Boolean;
Begin
  DkOpen := False;
  DkClose(D);
  DkPath[D] := Path; DkErr := ''; DkFmt[D] := ''; DkData[D] := 0;
  DkReads[D] := 0; DkWrites[D] := 0;
  If Path = '' Then Exit;
  DkRO[D] := 0;
  H := FOpen(Path, True);
  If H < 0 Then
  Begin
    H := FOpen(Path, False);
    DkRO[D] := 1;
  End;
  If H < 0 Then
  Begin
    DkErr := Fr('Fichier introuvable : ') + Path;
    Exit;
  End;
  DkH[D] := H;
  Sz := FSize(H);
  A := LongInt(@DkFoot) + D * 512;
  ZeroB(LongInt(@SecBuf), 1024);
  If FRead(H, 0, LongInt(@SecBuf), 512) Then ;
  Ok := False;
  { VDI de VirtualBox }
  If RdL(LongInt(@SecBuf) + $40) = LongInt($BEDA107F) Then
  Begin
    DkFmt[D] := 'VDI';
    DkNBlk[D] := RdL(LongInt(@SecBuf) + $180);
    DkTbl[D] := RdL(LongInt(@SecBuf) + $154);
    DkData[D] := RdL(LongInt(@SecBuf) + $158);
    DkBlkSec[D] := RdL(LongInt(@SecBuf) + $178) Div 512;
    DkExtra[D] := RdL(LongInt(@SecBuf) + $17C);
    DkAlloc[D] := RdL(LongInt(@SecBuf) + $184);
    DkSect[D] := (RdL(LongInt(@SecBuf) + $170) Shr 9) Or (RdL(LongInt(@SecBuf) + $174) Shl 23);
    If RdL(LongInt(@SecBuf) + $4C) = 2 Then DkKind[D] := DK_VDIFIX Else DkKind[D] := DK_VDIDYN;
    If (DkNBlk[D] > MaxBat) Or (DkBlkSec[D] < 1) Then
    Begin
      DkErr := 'VDI : trop de blocs';
      DkClose(D);
      Exit;
    End;
    For K := 0 To DkNBlk[D] - 1 Do
    Begin
      If K Mod 128 = 0 Then If FRead(H, DkTbl[D] + K * 4, LongInt(@SecBuf), 512) Then ;
      Bat[D * MaxBat + K] := RdL(LongInt(@SecBuf) + (K Mod 128) * 4);
    End;
    Ok := True;
  End;
  { VHD : pied de page a la fin (ou sa copie au debut, image tronquee) }
  If Not Ok Then
  Begin
    Fo := -1;
    If Sz >= 512 Then
    Begin
      If FRead(H, ((Sz - 512) Div 512) * 512, A, 512) Then ;
      If (RdL(A) = $656E6F63) And (RdL(A + 4) = $78697463) Then Fo := ((Sz - 512) Div 512) * 512;
      If Fo < 0 Then
      Begin
        If FRead(H, Sz - 512, A, 512) Then ;
        If (RdL(A) = $656E6F63) And (RdL(A + 4) = $78697463) Then Fo := Sz - 512;
      End;
    End;
    If Fo < 0 Then
    Begin
      If FRead(H, 0, A, 512) Then ;
      If (RdL(A) = $656E6F63) And (RdL(A + 4) = $78697463) Then Fo := -2;
    End;
    If Fo <> -1 Then
    Begin
      DkFmt[D] := 'VHD';
      DkSect[D] := (RdBE(A + 52) Shr 9) Or (RdBE(A + 48) Shl 23);
      If RdBE(A + 60) = 2 Then
      Begin
        DkKind[D] := DK_VHDFIX;
        If Fo < 0 Then Fo := Sz;
        If DkSect[D] * 512 > Fo Then DkSect[D] := Fo Div 512;
      End
      Else
      Begin
        DkKind[D] := DK_VHDDYN;
        P := RdBE(A + 20);
        If FRead(H, P, LongInt(@SecBuf), 1024) Then ;
        If (RdL(LongInt(@SecBuf)) <> $70737863) Then
        Begin
          DkErr := 'VHD : en-tete dynamique invalide';
          DkClose(D);
          Exit;
        End;
        DkTbl[D] := RdBE(LongInt(@SecBuf) + 20);
        DkNBlk[D] := RdBE(LongInt(@SecBuf) + 28);
        DkBlkSec[D] := RdBE(LongInt(@SecBuf) + 32) Div 512;
        If (DkNBlk[D] > MaxBat) Or (DkBlkSec[D] < 8) Then
        Begin
          DkErr := 'VHD : trop de blocs';
          DkClose(D);
          Exit;
        End;
        DkBmp[D] := ((DkBlkSec[D] Div 8) + 511) And Not 511;
        E := DkTbl[D] + ((DkNBlk[D] * 4 + 511) And Not 511);
        For K := 0 To DkNBlk[D] - 1 Do
        Begin
          If K Mod 128 = 0 Then If FRead(H, DkTbl[D] + K * 4, LongInt(@SecBuf), 512) Then ;
          N := RdBE(LongInt(@SecBuf) + (K Mod 128) * 4);
          Bat[D * MaxBat + K] := N;
          If N <> -1 Then
            If N * 512 + DkBmp[D] + DkBlkSec[D] * 512 > E Then E := N * 512 + DkBmp[D] + DkBlkSec[D] * 512;
        End;
        DkEnd[D] := E;
      End;
      Ok := True;
    End;
  End;
  { VMDK : descripteur texte d'une image plate }
  If Not Ok And (ExtOf(Path) = 'VMDK') Then
  Begin
    If (RdB(LongInt(@SecBuf)) = Ord('K')) And (RdB(LongInt(@SecBuf) + 1) = Ord('D')) Then
    Begin
      DkErr := 'VMDK clairseme : non pris en charge (convertir en VDI ou VHD)';
      DkClose(D);
      Exit;
    End;
    L := '';
    For K := 0 To 511 Do
    Begin
      N := RdB(LongInt(@SecBuf) + K);
      If (N = 10) Or (N = 0) Then
      Begin
        If (Pos('FLAT', L) > 0) And (Pos('"', L) > 0) Then
        Begin
          S := Copy(L, Pos('"', L) + 1, 255);
          If Pos('"', S) > 0 Then S := Copy(S, 1, Pos('"', S) - 1);
          Dummy := DosClose(H);
          DkH[D] := -1;
          DkOpen := DkOpen(D, DirOf(Path) + S);
          DkFmt[D] := 'VMDK';
          Exit;
        End;
        L := '';
        If N = 0 Then Break;
      End
      Else L := L + Chr(N);
    End;
  End;
  If Not Ok Then
  Begin
    DkFmt[D] := 'brut';
    DkKind[D] := DK_RAW;
    DkSect[D] := Sz Div 512;
  End;
  If DkSect[D] <= 0 Then
  Begin
    DkErr := 'Disque vide';
    DkClose(D);
    Exit;
  End;
  ZeroB(LongInt(@SecBuf), 512);
  If DkReadSec(D, 0, LongInt(@SecBuf)) Then ;
  DkGeom(D);
  DkOpen := True;
End;

{ position du secteur Lba dans le fichier, -1 : bloc non alloue }
Function DkPos(D, Lba : LongInt) : LongInt;
Var B, E : LongInt;
Begin
  DkPos := -1;
  Case DkKind[D] Of
    DK_RAW, DK_VHDFIX : DkPos := DkData[D] + Lba * 512;
    DK_VHDDYN :
      Begin
        B := Lba Div DkBlkSec[D];
        If B >= DkNBlk[D] Then Exit;
        E := Bat[D * MaxBat + B];
        If E <> -1 Then DkPos := E * 512 + DkBmp[D] + (Lba Mod DkBlkSec[D]) * 512;
      End;
    DK_VDIFIX, DK_VDIDYN :
      Begin
        B := Lba Div DkBlkSec[D];
        If B >= DkNBlk[D] Then Exit;
        E := Bat[D * MaxBat + B];
        If (E <> -1) And (E <> -2) Then
          DkPos := DkData[D] + E * (DkBlkSec[D] * 512 + DkExtra[D]) + DkExtra[D] + (Lba Mod DkBlkSec[D]) * 512;
      End;
  End;
End;

Function DkReadSec(D, Lba, Buf : LongInt) : Boolean;
Var P : LongInt;
Begin
  DkReadSec := False;
  If (DkH[D] < 0) Or (Lba < 0) Or (Lba >= DkSect[D]) Then Exit;
  Inc(DkReads[D]);
  P := DkPos(D, Lba);
  If P < 0 Then ZeroB(Buf, 512)
  Else If Not FRead(DkH[D], P, Buf, 512) Then ZeroB(Buf, 512);
  DkReadSec := True;
End;

{ nouveau bloc d'un disque dynamique (rempli de zeros) }
Function DkGrow(D, B : LongInt) : Boolean;
Var P, N, K, A : LongInt; Bm : Array[0..511] Of Byte;
Begin
  DkGrow := False;
  ZeroB(LongInt(@ZBuf), SizeOf(ZBuf));
  If DkKind[D] = DK_VHDDYN Then
  Begin
    P := DkEnd[D];
    For K := 0 To 511 Do Bm[K] := $FF;
    For K := 0 To DkBmp[D] Div 512 - 1 Do
      If Not FWrite(DkH[D], P + K * 512, LongInt(@Bm), 512) Then Exit;
    N := DkBlkSec[D] * 512;
    K := 0;
    While K < N Do
    Begin
      If Not FWrite(DkH[D], P + DkBmp[D] + K, LongInt(@ZBuf), MinI(SizeOf(ZBuf), N - K)) Then Exit;
      K := K + SizeOf(ZBuf);
    End;
    DkEnd[D] := P + DkBmp[D] + N;
    { pied de page a la nouvelle fin, entree de la table }
    A := LongInt(@DkFoot) + D * 512;
    If FWrite(DkH[D], DkEnd[D], A, 512) Then ;
    Bat[D * MaxBat + B] := P Div 512;
    WrBE(LongInt(@Bm), P Div 512);
    If FWrite(DkH[D], DkTbl[D] + B * 4, LongInt(@Bm), 4) Then ;
    DkGrow := True;
  End
  Else If DkKind[D] = DK_VDIDYN Then
  Begin
    N := DkBlkSec[D] * 512 + DkExtra[D];
    P := DkData[D] + DkAlloc[D] * N;
    K := 0;
    While K < N Do
    Begin
      If Not FWrite(DkH[D], P + K, LongInt(@ZBuf), MinI(SizeOf(ZBuf), N - K)) Then Exit;
      K := K + SizeOf(ZBuf);
    End;
    Bat[D * MaxBat + B] := DkAlloc[D];
    WrL(LongInt(@Bm), DkAlloc[D]);
    If FWrite(DkH[D], DkTbl[D] + B * 4, LongInt(@Bm), 4) Then ;
    Inc(DkAlloc[D]);
    WrL(LongInt(@Bm), DkAlloc[D]);
    If FWrite(DkH[D], $184, LongInt(@Bm), 4) Then ;
    DkGrow := True;
  End;
End;

Function DkWriteSec(D, Lba, Buf : LongInt) : Boolean;
Var P : LongInt;
Begin
  DkWriteSec := False;
  If (DkH[D] < 0) Or (DkRO[D] <> 0) Or (Lba < 0) Or (Lba >= DkSect[D]) Then Exit;
  Inc(DkWrites[D]);
  P := DkPos(D, Lba);
  If P < 0 Then
  Begin
    If Not DkGrow(D, Lba Div DkBlkSec[D]) Then Exit;
    P := DkPos(D, Lba);
    If P < 0 Then Exit;
  End;
  DkWriteSec := FWrite(DkH[D], P, Buf, 512);
End;

Procedure DkCloseAll;
Var D : LongInt;
Begin
  For D := 0 To NDk - 1 Do DkClose(D);
End;

{ CD-ROM : image ISO 9660 (unite 3, secteurs de 2048 octets = 4 secteurs
  de 512 de l'unite) ; lit l'entree d'amorce El Torito (descripteur au
  secteur 17, catalogue, entree initiale) et prepare l'unite 4 pour
  l'emulation d'une disquette ou d'un disque dur }
Function CdOpen(Path : String) : Boolean;
Var A, Cat, M, K, N, S, E : LongInt;
Begin
  CdOpen := False;
  DkClose(DkCd);
  If Not DkOpen(DkCd, Path) Then Exit;
  DkRO[DkCd] := 1;
  DkKind[DkCd] := DK_RAW; DkData[DkCd] := 0; DkFmt[DkCd] := 'ISO';
  CdOpen := True;
  CdOn := False; CdEmuOn := False; CdEmu := 0;
  A := LongInt(@SecBuf);
  If Not DkReadSec(DkCd, 17 * 4, A) Then Exit;
  If (RdB(A) <> 0) Or (RdB(A + 1) <> Ord('C')) Or (RdB(A + 2) <> Ord('D')) Or (RdB(A + 7) <> Ord('E')) Or
     (RdB(A + 8) <> Ord('L')) Or (RdB(A + 10) <> Ord('T')) Then Exit;
  Cat := RdL(A + $47);
  If Not DkReadSec(DkCd, Cat * 4, A) Then Exit;
  If (RdB(A) <> 1) Or (RdB(A + $1E) <> $55) Or (RdB(A + $1F) <> $AA) Then Exit;
  If RdB(A + $20) <> $88 Then Exit;
  M := RdB(A + $21) And 15;
  If M > 4 Then Exit;
  CdEmu := M;
  CdLoadSeg := RdW(A + $22);
  If CdLoadSeg = 0 Then CdLoadSeg := $07C0;
  CdBootCnt := RdW(A + $26);
  If CdBootCnt < 1 Then CdBootCnt := 1;
  CdBootLba := RdL(A + $28);
  CdOn := True;
  If M = 0 Then Exit;
  { unite emulee : meme fichier, a partir de l'image d'amorce }
  DkH[DkEmu] := DkH[DkCd]; DkKind[DkEmu] := DK_RAW; DkRO[DkEmu] := 1;
  DkData[DkEmu] := CdBootLba * 2048; DkPath[DkEmu] := Path; DkFmt[DkEmu] := 'El Torito';
  DkReads[DkEmu] := 0; DkWrites[DkEmu] := 0;
  Case M Of
    1 : DkSect[DkEmu] := 2400;
    2 : DkSect[DkEmu] := 2880;
    3 : DkSect[DkEmu] := 5760;
  Else
    Begin
      { disque dur : jusqu'a la fin de la derniere partition (ou du CD) }
      DkSect[DkEmu] := DkSect[DkCd] - CdBootLba * 4;
      If DkReadSec(DkEmu, 0, A) Then
      Begin
        N := 0;
        For K := 0 To 3 Do
        Begin
          S := RdL(A + 446 + K * 16 + 8); E := RdL(A + 446 + K * 16 + 12);
          If (RdB(A + 446 + K * 16 + 4) <> 0) And (S + E > N) Then N := S + E;
        End;
        If (N > 0) And (N < DkSect[DkEmu]) Then DkSect[DkEmu] := N;
      End;
    End;
  End;
  If DkSect[DkEmu] > DkSect[DkCd] - CdBootLba * 4 Then DkSect[DkEmu] := DkSect[DkCd] - CdBootLba * 4;
  ZeroB(A, 512);
  If DkReadSec(DkEmu, 0, A) Then ;
  DkGeom(DkEmu);
End;

{ ==================================================================== }
{ KrnVirt : le processeur de l'invite, emule en Pascal                  }
{ ==================================================================== }
{ Sous Virtualisation, KrnVirt est un service du noyau (AMD-V, VT-x ou
  mode V86). L'Emulateur PC garde la meme interface, mais l'aiguille
  vers l'emulateur x86 (XRun) :
    0 : information (p1 : tampon de 128 LongInt ou 0) ; rend VXM_EMU
    1 : creer la machine (p1 : taille de la memoire) ; rend son adresse
    2 : executer une tranche (p1 : cadre) ; rend le code de sortie VXE_*
    3 : detruire la machine
    4 : police 8 x 16 (p1 : tampon de 4096 octets) : celle du noyau
    5 : effacer les compteurs
    6 : ligne A20 (p1 : 0 fermee, 1 ouverte)
    7 : fenetre VGA A0000h-AFFFFh servie par les modes planaires (p1) }

Var
  VxMemA, VxMemSz, VxT0, VxRuns : LongInt;
  VxInsD : Double;                       { instructions executees (sans debordement) }

Function KrnVirt(Op, P1, P2 : LongInt) : LongInt;
Var K, A : LongInt;
Begin
  KrnVirt := 0;
  Case Op Of
    VX_INFO :
      Begin
        KrnVirt := VXM_EMU;
        If P1 <> 0 Then
        Begin
          For K := 0 To 127 Do WrL(P1 + K * 4, 0);
          If VxMemA <> 0 Then WrL(P1 + 12 * 4, VXM_EMU);
          WrL(P1 + 13 * 4, VxMemA); WrL(P1 + 14 * 4, VxMemSz);
          WrL(P1 + 17 * 4, VxRuns);
          WrL(P1 + 18 * 4, XCpu);
        End;
      End;
    VX_CREATE :
      Begin
        If VxMemA <> 0 Then Exit;
        A := 0;
        { PAG_READ, PAG_WRITE, PAG_COMMIT }
        If DosAllocMem(LongInt(@A), P1 + 4096, $13) <> 0 Then Exit;
        If A = 0 Then Exit;
        FillChar(PByte(A)^, P1 + 4096, 0);
        VxMemA := A; VxMemSz := P1;
        XInit(VxMemA, P1);
        VxRuns := 0; VxT0 := NowMs;
        KrnVirt := VxMemA;
      End;
    VX_RUN :
      Begin
        Inc(VxRuns);
        A := XInsCnt;
        KrnVirt := XRun(P1);
        VxInsD := VxInsD + (XInsCnt - A);
      End;
    VX_DESTROY :
      Begin
        If VxMemA <> 0 Then Dummy := DosFreeMem(VxMemA);
        VxMemA := 0; VxMemSz := 0;
      End;
    VX_FONT : KrnVirt := KrnVirtK(VX_FONT, P1, 0);
    VX_CLEAR :
      Begin
        XInsCnt := 0; XExcCnt := 0; XIrqCnt := 0; XTlbMiss := 0; XExLogN := 0;
        For K := 0 To 15 Do XCnt[K] := 0;
        VxRuns := 0; VxT0 := NowMs; VxInsD := 0;
      End;
    6 : XSetA20(P1 <> 0);
    7 : XSetVgaTrap(P1 <> 0);
  End;
End;

{ ==================================================================== }
{ Machine : memoire de l'invite, BIOS, peripheriques                    }
{ ==================================================================== }

Var
  Fr_ : Array[0..39] Of LongInt;        { cadre des registres (KrnVirt) }
  GMem, GSize, VmMethod, VmState, VmTid, VmWin, VmFrame : LongInt;
  VmIdle, VmReqReset, VmReqStop, VmReqCad, VmHalted, VmIdleWait, VmPowerOff : LongInt;
  VmMsg : String;
  Info : Array[0..127] Of LongInt;
  { 8259A : 0 maitre, 1 esclave }
  PicImr, PicIrr, PicIsr, PicBase, PicIcw, PicRead : Array[0..1] Of LongInt;
  IrqPend, IrqWant : LongInt;            { vecteur demande au noyau, -1 aucun }
  IrqWantN : LongInt;
  { 8254 : canaux 0 et 2 }
  PitReload, PitMode, PitAcc, PitFlip, PitLatch, PitLatched, PitT0 : Array[0..2] Of LongInt;
  PitTicksDone, PitStartMs, Port61 : LongInt;
  { 8042 et clavier }
  KbData, KbStat, KbCmd, KbCmdByte, KbNextIrq, KbOut, KbDevCmd, A20 : LongInt;
  KbQ : Array[0..255] Of LongInt;        { codes a remettre (application -> invite) }
  KbQH, KbQT : LongInt;
  KbResp : Array[0..15] Of LongInt;      { reponses du clavier (prioritaires) }
  KbRN : LongInt;
  { CMOS }
  CmIdx : LongInt;
  CmRam : Array[0..127] Of Byte;
  { VGA }
  CrIdx, SqIdx, GcIdx, AcIdx, AcFlip, DacW, DacR, DacC, Misc, Stat3DA : LongInt;
  CrReg : Array[0..31] Of Byte;
  SqReg : Array[0..7] Of Byte;
  GcReg : Array[0..15] Of Byte;
  AcReg : Array[0..31] Of Byte;
  Dac : Array[0..767] Of Byte;
  VgaFont : Array[0..8191] Of Byte;      { police du plan 2 (32 octets par caractere) }
  Font16 : Array[0..4095] Of Byte;
  Font8 : Array[0..2047] Of Byte;
  FontLoad : LongInt;
  DbgLine : String;
  DbgOut : String;
  PciAddr, Port92 : LongInt;
  KeyFlags, KeyE0 : LongInt;
  BootDrive : LongInt;

{ ---- memoire de l'invite (adresses physiques) ---- }

Function GB(A : LongInt) : LongInt;
Begin
  If (A >= 0) And (A < GSize) Then GB := RdB(GMem + A) Else GB := $FF;
End;

Function GW(A : LongInt) : LongInt;
Begin
  GW := GB(A) Or (GB(A + 1) Shl 8);
End;

Function GL(A : LongInt) : LongInt;
Begin
  GL := GW(A) Or (GW(A + 2) Shl 16);
End;

Procedure SB(A, V : LongInt);
Begin
  If (A >= 0) And (A < GSize) Then WrB(GMem + A, V);
End;

Procedure SW(A, V : LongInt);
Begin
  SB(A, V And 255); SB(A + 1, (V Shr 8) And 255);
End;

Procedure SL(A, V : LongInt);
Begin
  SW(A, V And $FFFF); SW(A + 2, (V Shr 16) And $FFFF);
End;

{ adresse lineaire de l'invite -> physique (pagination de l'invite :
  EMM386, Windows en mode etendu) ; -1 si la page est absente }
Function GPhys(Lin : LongInt) : LongInt;
Var Pde, Pte : LongInt;
Begin
  If (Fr_[fCR0] And LongInt($80000000)) = 0 Then
  Begin
    GPhys := Lin;
    Exit;
  End;
  GPhys := -1;
  Pde := GL((Fr_[fCR3] And Not 4095) + ((Lin Shr 22) And 1023) * 4);
  If (Pde And 1) = 0 Then Exit;
  If ((Pde And $80) <> 0) And ((Fr_[fCR4] And $10) <> 0) Then
  Begin
    GPhys := (Pde And LongInt($FFC00000)) Or (Lin And $3FFFFF);
    Exit;
  End;
  Pte := GL((Pde And Not 4095) + ((Lin Shr 12) And 1023) * 4);
  If (Pte And 1) = 0 Then Exit;
  GPhys := (Pte And Not 4095) Or (Lin And 4095);
End;

Function LB(Lin : LongInt) : LongInt;
Begin
  LB := GB(GPhys(Lin));
End;

Function LW(Lin : LongInt) : LongInt;
Begin
  LW := LB(Lin) Or (LB(Lin + 1) Shl 8);
End;

Function LL(Lin : LongInt) : LongInt;
Begin
  LL := LW(Lin) Or (LW(Lin + 2) Shl 16);
End;

Procedure LSB(Lin, V : LongInt);
Begin
  SB(GPhys(Lin), V);
End;

Procedure LSW(Lin, V : LongInt);
Begin
  LSB(Lin, V And 255); LSB(Lin + 1, (V Shr 8) And 255);
End;

{ copie entre la memoire de l'invite (lineaire) et un tampon de l'hote }
Procedure ToGuest(Lin, Buf, N : LongInt);
Var K, P, C : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    P := GPhys(Lin + K);
    C := MinI(N - K, 4096 - ((Lin + K) And 4095));
    If (P >= 0) And (P + C <= GSize) Then CopyB(Buf + K, GMem + P, C);
    K := K + C;
  End;
End;

Procedure FromGuest(Lin, Buf, N : LongInt);
Var K, P, C : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    P := GPhys(Lin + K);
    C := MinI(N - K, 4096 - ((Lin + K) And 4095));
    If (P >= 0) And (P + C <= GSize) Then CopyB(GMem + P, Buf + K, C) Else ZeroB(Buf + K, C);
    K := K + C;
  End;
End;

{ ---- registres de l'invite ---- }

Function GAX : LongInt; Begin GAX := Fr_[fAX] And $FFFF; End;
Function GAL : LongInt; Begin GAL := Fr_[fAX] And $FF; End;
Function GAH : LongInt; Begin GAH := (Fr_[fAX] Shr 8) And $FF; End;
Function GBX : LongInt; Begin GBX := Fr_[fBX] And $FFFF; End;
Function GBL : LongInt; Begin GBL := Fr_[fBX] And $FF; End;
Function GBH : LongInt; Begin GBH := (Fr_[fBX] Shr 8) And $FF; End;
Function GCX : LongInt; Begin GCX := Fr_[fCX] And $FFFF; End;
Function GCL : LongInt; Begin GCL := Fr_[fCX] And $FF; End;
Function GCH : LongInt; Begin GCH := (Fr_[fCX] Shr 8) And $FF; End;
Function GDX : LongInt; Begin GDX := Fr_[fDX] And $FFFF; End;
Function GDL : LongInt; Begin GDL := Fr_[fDX] And $FF; End;
Function GDH : LongInt; Begin GDH := (Fr_[fDX] Shr 8) And $FF; End;

Procedure Set16(R, V : LongInt);
Begin
  Fr_[R] := (Fr_[R] And LongInt($FFFF0000)) Or (V And $FFFF);
End;

Procedure SetLo(R, V : LongInt);
Begin
  Fr_[R] := (Fr_[R] And Not $FF) Or (V And $FF);
End;

Procedure SetHi(R, V : LongInt);
Begin
  Fr_[R] := (Fr_[R] And Not $FF00) Or ((V And $FF) Shl 8);
End;

Procedure SetCF(B : Boolean);
Begin
  If B Then Fr_[fFL] := Fr_[fFL] Or 1 Else Fr_[fFL] := Fr_[fFL] And Not 1;
End;

Procedure SetZF(B : Boolean);
Begin
  If B Then Fr_[fFL] := Fr_[fFL] Or $40 Else Fr_[fFL] := Fr_[fFL] And Not $40;
End;

{ adresse lineaire seg:ofs (mode reel ou V86 : base = seg * 16) }
Function SegLin(Base, Ofs : LongInt) : LongInt;
Begin
  SegLin := Base + (Ofs And $FFFF);
End;

{ ---- donnees du BIOS (0040:xxxx) ---- }
Function BdaB(O : LongInt) : LongInt; Begin BdaB := GB($400 + O); End;
Function BdaW(O : LongInt) : LongInt; Begin BdaW := GW($400 + O); End;
Procedure BdaSB(O, V : LongInt); Begin SB($400 + O, V); End;
Procedure BdaSW(O, V : LongInt); Begin SW($400 + O, V); End;

{ ==================================================================== }
{ 8259A                                                                 }
{ ==================================================================== }

Procedure Irq(N : LongInt);
Begin
  If N < 8 Then PicIrr[0] := PicIrr[0] Or (1 Shl N)
  Else
  Begin
    PicIrr[1] := PicIrr[1] Or (1 Shl (N - 8));
    PicIrr[0] := PicIrr[0] Or 4;
  End;
End;

{ interruption la plus prioritaire en attente (vecteur), -1 sinon }
Function PicNext(P : LongInt; Var Line : LongInt) : LongInt;
Var K, M : LongInt;
Begin
  PicNext := -1; Line := -1;
  M := PicIrr[P] And Not PicImr[P];
  For K := 0 To 7 Do
  Begin
    If (PicIsr[P] And (1 Shl K)) <> 0 Then Exit;
    If (M And (1 Shl K)) <> 0 Then
    Begin
      Line := K;
      PicNext := PicBase[P] + K;
      Exit;
    End;
  End;
End;

Function PicVector(Var IrqN : LongInt) : LongInt;
Var V, L, L2 : LongInt;
Begin
  PicVector := -1; IrqN := -1;
  V := PicNext(0, L);
  If V < 0 Then Exit;
  If L = 2 Then
  Begin
    V := PicNext(1, L2);
    If V < 0 Then
    Begin
      PicIrr[0] := PicIrr[0] And Not 4;
      Exit;
    End;
    IrqN := 8 + L2;
  End
  Else IrqN := L;
  PicVector := V;
End;

{ l'invite a pris l'interruption IrqN : IRR -> ISR }
Procedure PicAck(IrqN : LongInt);
Begin
  If IrqN < 0 Then Exit;
  If IrqN >= 8 Then
  Begin
    PicIrr[1] := PicIrr[1] And Not (1 Shl (IrqN - 8));
    PicIsr[1] := PicIsr[1] Or (1 Shl (IrqN - 8));
    If PicIrr[1] = 0 Then PicIrr[0] := PicIrr[0] And Not 4;
    PicIsr[0] := PicIsr[0] Or 4;
  End
  Else
  Begin
    PicIrr[0] := PicIrr[0] And Not (1 Shl IrqN);
    PicIsr[0] := PicIsr[0] Or (1 Shl IrqN);
  End;
End;

Procedure PicOut(P, A, V : LongInt);
Var K : LongInt;
Begin
  If A = 0 Then
  Begin
    If (V And $10) <> 0 Then
    Begin
      PicIcw[P] := 2; PicImr[P] := 0; PicIsr[P] := 0; PicIrr[P] := 0; PicRead[P] := 0;
    End
    Else If (V And $18) = 8 Then
    Begin
      If (V And 3) = 2 Then PicRead[P] := 0;
      If (V And 3) = 3 Then PicRead[P] := 1;
    End
    Else If (V And $E0) = $20 Then
    Begin
      For K := 0 To 7 Do
        If (PicIsr[P] And (1 Shl K)) <> 0 Then
        Begin
          PicIsr[P] := PicIsr[P] And Not (1 Shl K);
          Exit;
        End;
    End
    Else If (V And $E0) = $60 Then PicIsr[P] := PicIsr[P] And Not (1 Shl (V And 7));
  End
  Else
  Begin
    Case PicIcw[P] Of
      2 : Begin PicBase[P] := V And $F8; PicIcw[P] := 3; End;
      3 : PicIcw[P] := 4;
      4 : PicIcw[P] := 0;
    Else
      PicImr[P] := V;
    End;
  End;
End;

Function PicIn(P, A : LongInt) : LongInt;
Begin
  If A = 1 Then PicIn := PicImr[P]
  Else If PicRead[P] <> 0 Then PicIn := PicIsr[P]
  Else PicIn := PicIrr[P];
End;

{ ==================================================================== }
{ 8254 (horloge de 1 193 182 Hz)                                        }
{ ==================================================================== }

Function PitClocks : LongInt;
Begin
  PitClocks := (NowMs - PitStartMs) * 1193;
End;

Function PitCount(C : LongInt) : LongInt;
Var R, E : LongInt;
Begin
  R := PitReload[C];
  If R <= 0 Then R := 65536;
  E := (PitClocks - PitT0[C]) Mod R;
  If E < 0 Then E := 0;
  PitCount := (R - E) And $FFFF;
End;

Procedure PitOut(A, V : LongInt);
Var C : LongInt;
Begin
  If A = 3 Then
  Begin
    C := (V Shr 6) And 3;
    If C = 3 Then Exit;
    If ((V Shr 4) And 3) = 0 Then
    Begin
      PitLatch[C] := PitCount(C);
      PitLatched[C] := 2;
      Exit;
    End;
    PitAcc[C] := (V Shr 4) And 3;
    PitMode[C] := (V Shr 1) And 7;
    PitFlip[C] := 0;
    Exit;
  End;
  C := A;
  Case PitAcc[C] Of
    1 : PitReload[C] := V;
    2 : PitReload[C] := V Shl 8;
  Else
    If PitFlip[C] = 0 Then
    Begin
      PitReload[C] := V;
      PitFlip[C] := 1;
      Exit;
    End;
    PitReload[C] := (PitReload[C] And $FF) Or (V Shl 8);
    PitFlip[C] := 0;
  End;
  If PitReload[C] = 0 Then PitReload[C] := 65536;
  PitT0[C] := PitClocks;
  If C = 0 Then
  Begin
    PitStartMs := NowMs;
    PitT0[0] := 0;
    PitTicksDone := 0;
  End;
End;

Function PitIn(A : LongInt) : LongInt;
Var V, C : LongInt;
Begin
  C := A;
  If PitLatched[C] > 0 Then
  Begin
    If PitLatched[C] = 2 Then V := PitLatch[C] And 255 Else V := (PitLatch[C] Shr 8) And 255;
    Dec(PitLatched[C]);
    PitIn := V;
    Exit;
  End;
  V := PitCount(C);
  Case PitAcc[C] Of
    1 : PitIn := V And 255;
    2 : PitIn := (V Shr 8) And 255;
  Else
    If PitFlip[C] = 0 Then
    Begin
      PitFlip[C] := 1;
      PitIn := V And 255;
    End
    Else
    Begin
      PitFlip[C] := 0;
      PitIn := (V Shr 8) And 255;
    End;
  End;
End;

{ tops du canal 0 dus depuis le dernier passage }
Function PitDue : LongInt;
Var R, N : LongInt;
Begin
  R := PitReload[0];
  If R <= 0 Then R := 65536;
  N := (PitClocks Div R) - PitTicksDone;
  If N > 20 Then
  Begin
    PitTicksDone := PitTicksDone + N - 20;
    N := 20;
  End;
  PitDue := N;
End;

{ ==================================================================== }
{ 8042 (clavier)                                                        }
{ ==================================================================== }

{ ligne A20 : le noyau remappe la zone HMA (100000h-10FFFFh) }
Procedure SetA20(V : LongInt);
Begin
  V := V And 1;
  If V = A20 Then Exit;
  A20 := V;
  Dummy := KrnVirt(6, V, 0);
End;

Procedure KbPushResp(V : LongInt);
Begin
  If KbRN < 16 Then
  Begin
    KbResp[KbRN] := V;
    Inc(KbRN);
  End;
End;

{ code de balayage pose par l'interface (autre tache) }
Procedure KbKey(V : LongInt);
Var N : LongInt;
Begin
  N := (KbQT + 1) And 255;
  If N = KbQH Then Exit;
  KbQ[KbQT] := V;
  KbQT := N;
End;

{ remplir le tampon de sortie du 8042 s'il est vide }
Procedure KbFill;
Var K : LongInt;
Begin
  If (KbStat And 1) <> 0 Then Exit;
  If KbRN > 0 Then
  Begin
    KbData := KbResp[0];
    For K := 0 To KbRN - 2 Do KbResp[K] := KbResp[K + 1];
    Dec(KbRN);
    KbStat := KbStat Or 1;
    If (KbCmdByte And 1) <> 0 Then Irq(1);
    Exit;
  End;
  If (KbQH <> KbQT) And ((KbCmdByte And $10) = 0) Then
  Begin
    KbData := KbQ[KbQH];
    KbQH := (KbQH + 1) And 255;
    KbStat := KbStat Or 1;
    If (KbCmdByte And 1) <> 0 Then Irq(1);
  End;
End;

Function KbIn(A : LongInt) : LongInt;
Begin
  If A = $60 Then
  Begin
    KbIn := KbData;
    KbStat := KbStat And Not 1;
  End
  Else KbIn := KbStat Or $14;
End;

Procedure KbWrite(A, V : LongInt);
Begin
  If A = $64 Then
  Begin
    KbCmd := 0;
    Case V Of
      $20 : KbPushResp(KbCmdByte);
      $60, $D1, $D2, $D4 : KbCmd := V;
      $AA : KbPushResp($55);
      $AB : KbPushResp(0);
      $A9 : KbPushResp($FF);
      $AD : KbCmdByte := KbCmdByte Or $10;
      $AE : KbCmdByte := KbCmdByte And Not $10;
      $D0 : KbPushResp(1 Or (A20 Shl 1));
      $DD : SetA20(0);
      $DF : SetA20(1);
      $FE : VmReqReset := 1;
      $C0 : KbPushResp($BF);
    End;
    Exit;
  End;
  { port 60h : donnee d'une commande du 8042, ou commande du clavier }
  Case KbCmd Of
    $60 : Begin KbCmdByte := V; KbCmd := 0; Exit; End;
    $D1 : Begin SetA20(V Shr 1); KbCmd := 0; If (V And 1) = 0 Then VmReqReset := 1; Exit; End;
    $D2 : Begin KbPushResp(V); KbCmd := 0; Exit; End;
    $D4 : Begin KbCmd := 0; Exit; End;
  End;
  If KbDevCmd <> 0 Then
  Begin
    KbDevCmd := 0;
    KbPushResp($FA);
    Exit;
  End;
  Case V Of
    $ED, $F3, $F0 : Begin KbDevCmd := V; KbPushResp($FA); End;
    $EE : KbPushResp($EE);
    $F2 : Begin KbPushResp($FA); KbPushResp($AB); KbPushResp($41); End;
    $FF : Begin KbPushResp($FA); KbPushResp($AA); End;
  Else
    KbPushResp($FA);
  End;
End;

{ ==================================================================== }
{ CMOS                                                                  }
{ ==================================================================== }

Function CmosIn : LongInt;
Var Dt : Array[0..15] Of Byte; I : LongInt;
Begin
  I := CmIdx And $7F;
  If I <= 9 Then
  Begin
    Dummy := DosGetDateTime(LongInt(@Dt));
    Case I Of
      0 : CmosIn := Bcd(Dt[2]);
      2 : CmosIn := Bcd(Dt[1]);
      4 : CmosIn := Bcd(Dt[0]);
      6 : CmosIn := Dt[10] + 1;
      7 : CmosIn := Bcd(Dt[4]);
      8 : CmosIn := Bcd(Dt[5]);
      9 : CmosIn := Bcd((Dt[6] Or (Dt[7] Shl 8)) Mod 100);
    Else
      CmosIn := 0;
    End;
    Exit;
  End;
  If I = $0A Then
  Begin
    { bit 7 : mise a jour en cours, alterne }
    CmRam[$0A] := CmRam[$0A] Xor $80;
    CmosIn := CmRam[$0A] And $7F;
    Exit;
  End;
  If I = $32 Then
  Begin
    Dummy := DosGetDateTime(LongInt(@Dt));
    CmosIn := Bcd((Dt[6] Or (Dt[7] Shl 8)) Div 100);
    Exit;
  End;
  CmosIn := CmRam[I];
End;

Procedure CmosInit;
Var K, Ext : LongInt;
Begin
  For K := 0 To 127 Do CmRam[K] := 0;
  CmRam[$0A] := $26; CmRam[$0B] := $02; CmRam[$0D] := $80;
  If DkH[2] >= 0 Then CmRam[$10] := $40;
  CmRam[$12] := $F0; CmRam[$19] := 47;
  CmRam[$14] := $06;
  If DkH[2] >= 0 Then CmRam[$14] := $07;
  CmRam[$15] := $80; CmRam[$16] := $02;
  Ext := MinI(GSize Div 1024 - 1024, 65535);
  If (Ext < 0) Or XCpu86 Then Ext := 0;
  CmRam[$17] := Ext And 255; CmRam[$18] := Ext Shr 8;
  CmRam[$30] := Ext And 255; CmRam[$31] := Ext Shr 8;
End;

{ ==================================================================== }
{ VGA                                                                   }
{ ==================================================================== }

{ palette par defaut du VGA (DAC, 6 bits) }
Procedure DacDefault;
Const E : Array[0..15] Of LongInt = ($000000, $00002A, $002A00, $002A2A, $2A0000, $2A002A, $2A1500, $2A2A2A,
                                     $151515, $15153F, $153F15, $153F3F, $3F1515, $3F153F, $3F3F15, $3F3F3F);
Var K, C, V : LongInt;
Begin
  For K := 0 To 767 Do Dac[K] := 0;
  { EGA (0..15), puis tons de gris (16..31) et teintes }
  For K := 0 To 15 Do
  Begin
    Dac[K * 3] := (E[K] Shr 16) And 63; Dac[K * 3 + 1] := (E[K] Shr 8) And 63; Dac[K * 3 + 2] := E[K] And 63;
  End;
  For K := 0 To 15 Do
  Begin
    V := K * 4 + (K Div 4);
    If V > 63 Then V := 63;
    Dac[(16 + K) * 3] := V; Dac[(16 + K) * 3 + 1] := V; Dac[(16 + K) * 3 + 2] := V;
  End;
  For K := 32 To 247 Do
  Begin
    C := (K - 32) Mod 24;
    V := (K - 32) Div 72;
    { cercle des teintes : 24 nuances, 3 intensites }
    Case C Div 4 Of
      0 : Begin Dac[K * 3] := 63; Dac[K * 3 + 1] := 0; Dac[K * 3 + 2] := 63 - (C Mod 4) * 16; End;
      1 : Begin Dac[K * 3] := 63; Dac[K * 3 + 1] := (C Mod 4) * 16; Dac[K * 3 + 2] := 0; End;
      2 : Begin Dac[K * 3] := 63 - (C Mod 4) * 16; Dac[K * 3 + 1] := 63; Dac[K * 3 + 2] := 0; End;
      3 : Begin Dac[K * 3] := 0; Dac[K * 3 + 1] := 63; Dac[K * 3 + 2] := (C Mod 4) * 16; End;
      4 : Begin Dac[K * 3] := 0; Dac[K * 3 + 1] := 63 - (C Mod 4) * 16; Dac[K * 3 + 2] := 63; End;
    Else
      Dac[K * 3] := (C Mod 4) * 16; Dac[K * 3 + 1] := 0; Dac[K * 3 + 2] := 63;
    End;
    If V > 0 Then
    Begin
      Dac[K * 3] := Dac[K * 3] Div (V + 1) + 8 * V; Dac[K * 3 + 1] := Dac[K * 3 + 1] Div (V + 1) + 8 * V;
      Dac[K * 3 + 2] := Dac[K * 3 + 2] Div (V + 1) + 8 * V;
    End;
  End;
End;

Procedure AcDefault;
Const P : Array[0..15] Of Byte = (0, 1, 2, 3, 4, 5, $14, 7, $38, $39, $3A, $3B, $3C, $3D, $3E, $3F);
Var K : LongInt;
Begin
  For K := 0 To 15 Do AcReg[K] := P[K];
  AcReg[$10] := $0C; AcReg[$11] := 0; AcReg[$12] := $0F; AcReg[$13] := 8; AcReg[$14] := 0;
End;

{ police utilisateur : 8 x Hgt -> plan 2 }
Procedure FontPut(Src, First, Count, Hgt : LongInt; Guest : Boolean);
Var C, R, V : LongInt;
Begin
  For C := 0 To Count - 1 Do
    If (First + C >= 0) And (First + C < 256) Then
      For R := 0 To 31 Do
      Begin
        V := 0;
        If R < Hgt Then
        Begin
          If Guest Then V := LB(Src + C * Hgt + R) Else V := RdB(Src + C * Hgt + R);
        End;
        VgaFont[(First + C) * 32 + R] := V;
      End;
End;

Procedure FontRom(Hgt : LongInt);
Var C, R : LongInt;
Begin
  For C := 0 To 255 Do
    For R := 0 To 31 Do
    Begin
      If (Hgt = 16) And (R < 16) Then VgaFont[C * 32 + R] := Font16[C * 16 + R]
      Else If (Hgt = 8) And (R < 8) Then VgaFont[C * 32 + R] := Font8[C * 8 + R]
      Else If (Hgt = 14) And (R < 14) Then VgaFont[C * 32 + R] := GB($FD000 + C * 14 + R)
      Else VgaFont[C * 32 + R] := 0;
    End;
End;

{ ecritures directes de la police (plan 2 en A0000h) : reprise quand la
  carte revient au mode texte }
Procedure FontCheck;
Var C, R : LongInt;
Begin
  If ((SqReg[2] And 4) <> 0) And ((SqReg[2] And 3) = 0) And ((GcReg[6] And $0C) <= 4) Then FontLoad := 1
  Else If (FontLoad <> 0) And ((GcReg[6] And $0C) >= 8) Then
  Begin
    FontLoad := 0;
    For C := 0 To 255 Do
      For R := 0 To 31 Do VgaFont[C * 32 + R] := GB($A0000 + C * 32 + R);
  End;
End;

Function VgaIn(P : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := $FF;
  Case P Of
    $3C0 : V := AcIdx;
    $3C1 : V := AcReg[AcIdx And 31];
    $3C2 : V := $10;
    $3C4 : V := SqIdx;
    $3C5 : V := SqReg[SqIdx And 7];
    $3C6 : V := $FF;
    $3C7 : V := 0;
    $3C8 : V := DacW;
    $3C9 : Begin
             V := Dac[(DacR * 3 + DacC) Mod 768];
             Inc(DacC);
             If DacC = 3 Then Begin DacC := 0; DacR := (DacR + 1) And 255; End;
           End;
    $3CC : V := Misc;
    $3CE : V := GcIdx;
    $3CF : V := GcReg[GcIdx And 15];
    $3D4, $3B4 : V := CrIdx;
    $3D5, $3B5 : V := CrReg[CrIdx And 31];
    $3DA, $3BA : Begin
                   AcFlip := 0;
                   Inc(Stat3DA);
                   V := 0;
                   If (Stat3DA And 3) = 0 Then V := 9 Else If (Stat3DA And 1) = 1 Then V := 1;
                 End;
  End;
  VgaIn := V;
End;

Procedure VgaOut(P, V : LongInt);
Begin
  Case P Of
    $3C0 : Begin
             If AcFlip = 0 Then AcIdx := V And $3F Else AcReg[AcIdx And 31] := V;
             AcFlip := AcFlip Xor 1;
           End;
    $3C2 : Misc := V;
    $3C4 : SqIdx := V;
    $3C5 : Begin SqReg[SqIdx And 7] := V; FontCheck; End;
    $3C7 : Begin DacR := V; DacC := 0; End;
    $3C8 : Begin DacW := V; DacC := 0; End;
    $3C9 : Begin
             Dac[(DacW * 3 + DacC) Mod 768] := V And 63;
             Inc(DacC);
             If DacC = 3 Then Begin DacC := 0; DacW := (DacW + 1) And 255; End;
           End;
    $3CE : GcIdx := V;
    $3CF : Begin GcReg[GcIdx And 15] := V; FontCheck; End;
    $3D4, $3B4 : CrIdx := V;
    $3D5, $3B5 : CrReg[CrIdx And 31] := V;
  End;
End;

{ ==================================================================== }
{ Ports d'E/S de l'invite                                               }
{ ==================================================================== }

{ ==================================================================== }
{ Controleurs IDE (PIO) : canal primaire 1F0h-1F7h/3F6h (disque 0 maitre,
  disque 1 esclave, ATA), canal secondaire 170h-177h/376h (CD-ROM ATAPI
  maitre) ; IRQ 14 et 15 ; commandes ATA usuelles (IDENTIFY, READ/WRITE
  SECTORS et MULTIPLE, LBA 28 bits et CHS) et paquets ATAPI (READ(10),
  READ(12), READ CAPACITY, READ TOC, INQUIRY, REQUEST SENSE, MODE SENSE,
  TEST UNIT READY...) pour les invites en mode protege (OS2-Zero,
  Pasdows 95 installes, Linux...)                                       }
{ ==================================================================== }

Const
  IdeBufSz = 65536;

Var
  IdeFeat, IdeCnt, IdeLbaL, IdeLbaM, IdeLbaH, IdeDev, IdeSt, IdeErr, IdeCtl : Array[0..1] Of LongInt;
  IdePos, IdeLen, IdeLeft, IdeLba, IdeWr, IdeUnit, IdePkt, IdeBlk : Array[0..1] Of LongInt;
  IdeSense, IdeAsc : Array[0..1] Of LongInt;
  IdeMult : Array[0..3] Of LongInt;
  IdeBuf : Array[0..2 * IdeBufSz - 1] Of Byte;
  IdeCmds, IdeUA : LongInt;           { IdeUA : disque change (UNIT ATTENTION) }

Procedure IdeInit;
Var C : LongInt;
Begin
  For C := 0 To 1 Do
  Begin
    IdeFeat[C] := 0; IdeCnt[C] := 1; IdeLbaL[C] := 1; IdeLbaM[C] := 0; IdeLbaH[C] := 0; IdeDev[C] := $A0;
    IdeSt[C] := $50; IdeErr[C] := 1; IdeCtl[C] := 0; IdePos[C] := 0; IdeLen[C] := 0; IdeLeft[C] := 0;
    IdeWr[C] := 0; IdePkt[C] := 0; IdeSense[C] := 0; IdeAsc[C] := 0;
  End;
  For C := 0 To 3 Do IdeMult[C] := 16;
  { signature ATAPI du lecteur de CD-ROM (toujours present, avec ou sans
    disque, comme le lecteur DVD de VirtualBox) }
  IdeLbaM[1] := $14; IdeLbaH[1] := $EB;
  IdeUA := 0;
  IdeCmds := 0;
End;

{ unite de la peripherique selectionnee (-1 : absente) }
Function IdeSel(C : LongInt) : LongInt;
Var D, U : LongInt;
Begin
  D := (IdeDev[C] Shr 4) And 1;
  U := -1;
  If C = 0 Then
  Begin
    If D = 0 Then U := 0 Else U := 1;
  End
  Else If D = 0 Then U := DkCd;
  If (U >= 0) And (U <> DkCd) And (DkH[U] < 0) Then U := -1;
  IdeSel := U;
End;

Procedure IdeIrq(C : LongInt);
Begin
  If (IdeCtl[C] And 2) = 0 Then Irq(14 + C);
End;

Procedure IdePutW(C, Off, V : LongInt);
Begin
  IdeBuf[C * IdeBufSz + Off] := V And 255;
  IdeBuf[C * IdeBufSz + Off + 1] := (V Shr 8) And 255;
End;

{ chaine ATA (octets permutes dans chaque mot) }
Procedure IdePutS(C, Off, N : LongInt; S : String);
Var K, Ch : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    If K < Length(S) Then Ch := Ord(S[K + 1]) Else Ch := 32;
    IdeBuf[C * IdeBufSz + Off + (K Xor 1)] := Ch;
  End;
End;

Procedure IdeError(C, E : LongInt);
Begin
  IdeErr[C] := E; IdeSt[C] := $51; IdeLen[C] := 0; IdePos[C] := 0; IdeLeft[C] := 0;
  IdeIrq(C);
End;

Procedure IdeDone(C : LongInt);
Begin
  IdeErr[C] := 0; IdeSt[C] := $50; IdeLen[C] := 0; IdePos[C] := 0;
  IdeIrq(C);
End;

{ IDENTIFY DEVICE (ECh) / IDENTIFY PACKET DEVICE (A1h) }
Procedure IdeIdentify(C, U : LongInt);
Var K, T : LongInt;
Begin
  For K := 0 To 511 Do IdeBuf[C * IdeBufSz + K] := 0;
  If U = DkCd Then
  Begin
    IdePutW(C, 0, $85C0);                        { ATAPI, CD-ROM, amovible, paquets de 12 octets }
    IdePutS(C, 20, 20, 'VX-CD0001');
    IdePutS(C, 46, 8, '1.0');
    IdePutS(C, 54, 40, 'OS2-Zero Emulateur PC CD-ROM');
    IdePutW(C, 98, $0200);                       { LBA }
    IdePutW(C, 106, 6);
    IdePutW(C, 160, $7E); IdePutW(C, 162, 0);
  End
  Else
  Begin
    T := DkSect[U];
    IdePutW(C, 0, $0040);
    IdePutW(C, 2, DkCyl[U]); IdePutW(C, 6, DkHeads[U]);
    IdePutW(C, 8, 512 * DkSpt[U]); IdePutW(C, 10, 512); IdePutW(C, 12, DkSpt[U]);
    IdePutS(C, 20, 20, 'VX-HD000' + IStr(U));
    IdePutW(C, 42, 512);
    IdePutS(C, 46, 8, '1.0');
    IdePutS(C, 54, 40, 'OS2-Zero Emulateur PC Disque ' + IStr(U));
    IdePutW(C, 94, $8010);                       { READ/WRITE MULTIPLE : 16 }
    IdePutW(C, 98, $0200);                       { LBA }
    IdePutW(C, 106, 7);
    IdePutW(C, 108, DkCyl[U]); IdePutW(C, 110, DkHeads[U]); IdePutW(C, 112, DkSpt[U]);
    IdePutW(C, 114, T And $FFFF); IdePutW(C, 116, T Shr 16);
    IdePutW(C, 118, $0100 Or IdeMult[U]);
    IdePutW(C, 120, T And $FFFF); IdePutW(C, 122, T Shr 16);
    IdePutW(C, 160, $7E); IdePutW(C, 162, 0);
    IdePutW(C, 164, $4000); IdePutW(C, 166, $4000); IdePutW(C, 168, $4000);
  End;
  IdePos[C] := 0; IdeLen[C] := 512; IdeLeft[C] := 0; IdeWr[C] := 0;
  IdeErr[C] := 0; IdeSt[C] := $58;
  IdeIrq(C);
End;

{ adresse de la commande (LBA 28 bits ou CHS) }
Function IdeAddr(C, U : LongInt) : LongInt;
Var Cy, H, S : LongInt;
Begin
  If (IdeDev[C] And $40) <> 0 Then
    IdeAddr := IdeLbaL[C] Or (IdeLbaM[C] Shl 8) Or (IdeLbaH[C] Shl 16) Or ((IdeDev[C] And 15) Shl 24)
  Else
  Begin
    Cy := IdeLbaM[C] Or (IdeLbaH[C] Shl 8); H := IdeDev[C] And 15; S := IdeLbaL[C];
    IdeAddr := (Cy * DkHeads[U] + H) * DkSpt[U] + S - 1;
  End;
End;

{ remplit le tampon avec le bloc suivant d'une lecture de disque }
Procedure IdeReadBlk(C : LongInt);
Var U, N, K : LongInt;
Begin
  U := IdeUnit[C];
  N := MinI(IdeLeft[C], IdeBlk[C]);
  For K := 0 To N - 1 Do
    If Not DkReadSec(U, IdeLba[C] + K, LongInt(@IdeBuf) + C * IdeBufSz + K * 512) Then
    Begin
      IdeError(C, $40);
      Exit;
    End;
  IdeLba[C] := IdeLba[C] + N;
  IdeLeft[C] := IdeLeft[C] - N;
  IdePos[C] := 0; IdeLen[C] := N * 512;
  IdeErr[C] := 0; IdeSt[C] := $58;
  IdeIrq(C);
End;

{ ecrit le bloc recu ; demande le suivant ou termine }
Procedure IdeWriteBlk(C : LongInt);
Var U, N, K : LongInt;
Begin
  U := IdeUnit[C];
  N := IdeLen[C] Div 512;
  For K := 0 To N - 1 Do
    If Not DkWriteSec(U, IdeLba[C] + K, LongInt(@IdeBuf) + C * IdeBufSz + K * 512) Then
    Begin
      IdeError(C, $40);
      Exit;
    End;
  IdeLba[C] := IdeLba[C] + N;
  IdeLeft[C] := IdeLeft[C] - N;
  If IdeLeft[C] <= 0 Then
  Begin
    IdeDone(C);
    Exit;
  End;
  IdePos[C] := 0; IdeLen[C] := MinI(IdeLeft[C], IdeBlk[C]) * 512;
  IdeSt[C] := $58;
  IdeIrq(C);
End;

{ ---- ATAPI ---- }

Procedure AtapiSense(C, Key, Asc : LongInt);
Begin
  IdeSense[C] := Key; IdeAsc[C] := Asc;
  IdeErr[C] := Key Shl 4;
  IdeCnt[C] := 3;
  IdeSt[C] := $51; IdeLen[C] := 0; IdeLeft[C] := 0;
  IdeIrq(C);
End;

{ donnees a rendre a l'hote : N octets deja dans le tampon (ou lecture de
  Left secteurs de 2048 octets a partir de Lba) }
Procedure AtapiData(C, N : LongInt);
Var Lim : LongInt;
Begin
  Lim := IdeLbaM[C] Or (IdeLbaH[C] Shl 8);
  If (Lim = 0) Or (Lim > $FFFE) Then Lim := $FFFE;
  If N > Lim Then N := Lim And Not 1;
  If N <= 0 Then
  Begin
    IdeCnt[C] := 3; IdeErr[C] := 0; IdeSt[C] := $50; IdeLen[C] := 0;
    IdeIrq(C);
    Exit;
  End;
  IdeLen[C] := N; IdePos[C] := 0;
  IdeLbaM[C] := N And 255; IdeLbaH[C] := (N Shr 8) And 255;
  IdeCnt[C] := 2; IdeErr[C] := 0; IdeSt[C] := $58;
  IdeIrq(C);
End;

{ bloc suivant d'un READ : jusqu'a 16 secteurs de 2048 octets, dans la
  limite d'octets de l'hote }
Procedure AtapiReadBlk(C : LongInt);
Var Lim, N, K : LongInt;
Begin
  Lim := IdeLbaM[C] Or (IdeLbaH[C] Shl 8);
  If (Lim = 0) Or (Lim > $FFFE) Then Lim := $FFFE;
  N := MinI(IdeLeft[C], MaxI(1, Lim Div 2048));
  N := MinI(N, 16);
  For K := 0 To N * 4 - 1 Do
    If Not DkReadSec(DkCd, IdeLba[C] * 4 + K, LongInt(@IdeBuf) + C * IdeBufSz + K * 512) Then
    Begin
      AtapiSense(C, 5, $21);
      Exit;
    End;
  IdeLba[C] := IdeLba[C] + N;
  IdeLeft[C] := IdeLeft[C] - N;
  IdeLen[C] := N * 2048; IdePos[C] := 0;
  IdeLbaM[C] := (N * 2048) And 255; IdeLbaH[C] := ((N * 2048) Shr 8) And 255;
  IdeCnt[C] := 2; IdeErr[C] := 0; IdeSt[C] := $58;
  IdeIrq(C);
End;

Function IdeBE(C, Off : LongInt) : LongInt;
Var B : LongInt;
Begin
  B := C * IdeBufSz + Off;
  IdeBE := (IdeBuf[B] Shl 24) Or (IdeBuf[B + 1] Shl 16) Or (IdeBuf[B + 2] Shl 8) Or IdeBuf[B + 3];
End;

Procedure IdeSetBE(C, Off, V : LongInt);
Var B : LongInt;
Begin
  B := C * IdeBufSz + Off;
  IdeBuf[B] := (V Shr 24) And 255; IdeBuf[B + 1] := (V Shr 16) And 255;
  IdeBuf[B + 2] := (V Shr 8) And 255; IdeBuf[B + 3] := V And 255;
End;

{ paquet de 12 octets recu : commande SCSI }
Procedure AtapiCmd(C : LongInt);
Var Op, B, K, N, Last, Al : LongInt;
Begin
  B := C * IdeBufSz;
  Op := IdeBuf[B];
  Inc(IdeCmds);
  IdePkt[C] := 0;
  Last := DkSect[DkCd] Div 4 - 1;
  { disque change : UNIT ATTENTION une fois (sauf INQUIRY, REQUEST SENSE) }
  If (IdeUA <> 0) And (Op <> $03) And (Op <> $12) Then
  Begin
    IdeUA := 0;
    AtapiSense(C, 6, $28);
    Exit;
  End;
  { pas de disque : NOT READY, MEDIUM NOT PRESENT }
  If (DkH[DkCd] < 0) And (Op In [$00, $25, $28, $A8, $43, $51, $BE]) Then
  Begin
    AtapiSense(C, 2, $3A);
    Exit;
  End;
  Case Op Of
    $00, $1B, $1E, $35, $2B, $BB, $A6 : Begin
                         IdeSense[C] := 0; IdeAsc[C] := 0;
                         AtapiData(C, 0);
                       End;
    $03 : Begin
            Al := IdeBuf[B + 4];
            For K := 0 To 17 Do IdeBuf[B + K] := 0;
            IdeBuf[B] := $70; IdeBuf[B + 2] := IdeSense[C]; IdeBuf[B + 7] := 10; IdeBuf[B + 12] := IdeAsc[C];
            IdeSense[C] := 0; IdeAsc[C] := 0;
            AtapiData(C, MinI(18, Al));
          End;
    $12 : Begin
            Al := IdeBuf[B + 4];
            For K := 0 To 35 Do IdeBuf[B + K] := 32;
            IdeBuf[B] := 5; IdeBuf[B + 1] := $80; IdeBuf[B + 2] := 0; IdeBuf[B + 3] := $21;
            IdeBuf[B + 4] := 31; IdeBuf[B + 5] := 0; IdeBuf[B + 6] := 0; IdeBuf[B + 7] := 0;
            For K := 1 To 8 Do IdeBuf[B + 7 + K] := Ord('OS2-0   '[K]);
            For K := 1 To 16 Do IdeBuf[B + 15 + K] := Ord('VIRTUAL CD-ROM  '[K]);
            For K := 1 To 4 Do IdeBuf[B + 31 + K] := Ord('1.0 '[K]);
            AtapiData(C, MinI(36, Al));
          End;
    $25 : Begin
            IdeSetBE(C, 0, Last); IdeSetBE(C, 4, 2048);
            AtapiData(C, 8);
          End;
    $28, $A8 : Begin
                 IdeLba[C] := IdeBE(C, 2);
                 If Op = $28 Then N := (IdeBuf[B + 7] Shl 8) Or IdeBuf[B + 8] Else N := IdeBE(C, 6);
                 If (IdeLba[C] < 0) Or (IdeLba[C] + N - 1 > Last) Then
                 Begin
                   AtapiSense(C, 5, $21);
                   Exit;
                 End;
                 If N = 0 Then Begin AtapiData(C, 0); Exit; End;
                 IdeLeft[C] := N;
                 AtapiReadBlk(C);
               End;
    $43 : Begin
            { READ TOC (format 0, une piste de donnees) }
            Al := (IdeBuf[B + 7] Shl 8) Or IdeBuf[B + 8];
            For K := 0 To 19 Do IdeBuf[B + K] := 0;
            IdeBuf[B + 1] := 18; IdeBuf[B + 2] := 1; IdeBuf[B + 3] := 1;
            IdeBuf[B + 5] := $14; IdeBuf[B + 6] := 1;
            IdeBuf[B + 13] := $14; IdeBuf[B + 14] := $AA;
            IdeSetBE(C, 16, Last + 1);
            AtapiData(C, MinI(20, Al));
          End;
    $1A, $5A : Begin
                 If Op = $1A Then Al := IdeBuf[B + 4] Else Al := (IdeBuf[B + 7] Shl 8) Or IdeBuf[B + 8];
                 For K := 0 To 7 Do IdeBuf[B + K] := 0;
                 If Op = $1A Then IdeBuf[B] := 3 Else IdeBuf[B + 1] := 6;
                 AtapiData(C, MinI(8, Al));
               End;
    $46 : Begin
            Al := (IdeBuf[B + 7] Shl 8) Or IdeBuf[B + 8];
            For K := 0 To 7 Do IdeBuf[B + K] := 0;
            IdeBuf[B + 3] := 4; IdeBuf[B + 7] := 8;     { profil courant : CD-ROM }
            AtapiData(C, MinI(8, Al));
          End;
    $4A : Begin
            Al := (IdeBuf[B + 7] Shl 8) Or IdeBuf[B + 8];
            For K := 0 To 7 Do IdeBuf[B + K] := 0;
            IdeBuf[B + 1] := 6; IdeBuf[B + 2] := 4; IdeBuf[B + 3] := $10;
            AtapiData(C, MinI(8, Al));
          End;
    $51 : Begin
            Al := (IdeBuf[B + 7] Shl 8) Or IdeBuf[B + 8];
            For K := 0 To 33 Do IdeBuf[B + K] := 0;
            IdeBuf[B + 1] := 32; IdeBuf[B + 2] := $0E; IdeBuf[B + 3] := 1; IdeBuf[B + 4] := 1;
            IdeBuf[B + 5] := 1; IdeBuf[B + 6] := 1;
            AtapiData(C, MinI(34, Al));
          End;
    $BD : Begin
            For K := 0 To 7 Do IdeBuf[B + K] := 0;
            AtapiData(C, 8);
          End;
  Else
    AtapiSense(C, 5, $20);
  End;
End;

{ commande ATA ecrite au port 1F7h/177h }
Procedure IdeCommand(C, Cmd : LongInt);
Var U : LongInt;
Begin
  U := IdeSel(C);
  Inc(IdeCmds);
  If U < 0 Then
  Begin
    { peripherique absente : pas de reponse }
    IdeSt[C] := 0;
    Exit;
  End;
  If U = DkCd Then
  Begin
    Case Cmd Of
      $A1 : IdeIdentify(C, U);
      $A0 : Begin
              IdePkt[C] := 1; IdePos[C] := 0; IdeLen[C] := 12; IdeWr[C] := 1;
              IdeCnt[C] := 1; IdeSt[C] := $58; IdeErr[C] := 0;
            End;
      $08 : Begin
              IdeLbaL[C] := 1; IdeCnt[C] := 1; IdeLbaM[C] := $14; IdeLbaH[C] := $EB;
              IdeErr[C] := 1; IdeSt[C] := 0;
            End;
      $EF, $E0..$E3, $E5, $E6, $E7, $91 : IdeDone(C);
    Else
      { ECh et autres : abandon, signature ATAPI }
      IdeLbaM[C] := $14; IdeLbaH[C] := $EB; IdeCnt[C] := 1; IdeLbaL[C] := 1;
      IdeError(C, 4);
    End;
    Exit;
  End;
  Case Cmd Of
    $EC : IdeIdentify(C, U);
    $20, $21, $C4 :
      Begin
        IdeUnit[C] := U; IdeLba[C] := IdeAddr(C, U); IdeWr[C] := 0;
        IdeLeft[C] := IdeCnt[C]; If IdeLeft[C] = 0 Then IdeLeft[C] := 256;
        If Cmd = $C4 Then IdeBlk[C] := IdeMult[U] Else IdeBlk[C] := 1;
        If IdeLba[C] + IdeLeft[C] > DkSect[U] Then IdeError(C, $10) Else IdeReadBlk(C);
      End;
    $30, $31, $C5 :
      Begin
        IdeUnit[C] := U; IdeLba[C] := IdeAddr(C, U); IdeWr[C] := 1;
        IdeLeft[C] := IdeCnt[C]; If IdeLeft[C] = 0 Then IdeLeft[C] := 256;
        If Cmd = $C5 Then IdeBlk[C] := IdeMult[U] Else IdeBlk[C] := 1;
        If (IdeLba[C] + IdeLeft[C] > DkSect[U]) Or (DkRO[U] <> 0) Then IdeError(C, $10)
        Else
        Begin
          IdePos[C] := 0; IdeLen[C] := MinI(IdeLeft[C], IdeBlk[C]) * 512;
          IdeErr[C] := 0; IdeSt[C] := $58;
        End;
      End;
    $C6 : Begin
            If (IdeCnt[C] >= 1) And (IdeCnt[C] <= 128) Then IdeMult[U] := IdeCnt[C];
            IdeDone(C);
          End;
    $40, $41, $10..$1F, $70..$7F, $91, $EF, $E7, $EA, $E0..$E3, $E6 : IdeDone(C);
    $E5 : Begin IdeCnt[C] := $FF; IdeDone(C); End;
    $F8 : Begin
            { READ NATIVE MAX ADDRESS }
            IdeLbaL[C] := (DkSect[U] - 1) And 255; IdeLbaM[C] := ((DkSect[U] - 1) Shr 8) And 255;
            IdeLbaH[C] := ((DkSect[U] - 1) Shr 16) And 255;
            IdeDev[C] := (IdeDev[C] And $F0) Or (((DkSect[U] - 1) Shr 24) And 15);
            IdeDone(C);
          End;
    $A1 : Begin
            IdeLbaM[C] := 0; IdeLbaH[C] := 0;
            IdeError(C, 4);
          End;
  Else
    IdeError(C, 4);
  End;
End;

{ lecture du port de donnees (Size = 2 ou 4 octets) }
Function IdeDataIn(C, Size : LongInt) : LongInt;
Var V, K, B : LongInt;
Begin
  V := 0;
  If (IdeWr[C] = 0) And (IdeLen[C] > 0) Then
  Begin
    B := C * IdeBufSz + IdePos[C];
    For K := Size - 1 DownTo 0 Do V := (V Shl 8) Or IdeBuf[B + K];
    IdePos[C] := IdePos[C] + Size;
    If IdePos[C] >= IdeLen[C] Then
    Begin
      IdeLen[C] := 0; IdePos[C] := 0;
      If IdeSel(C) = DkCd Then
      Begin
        If IdeLeft[C] > 0 Then AtapiReadBlk(C)
        Else
        Begin
          IdeCnt[C] := 3; IdeErr[C] := 0; IdeSt[C] := $50;
          IdeIrq(C);
        End;
      End
      Else If IdeLeft[C] > 0 Then IdeReadBlk(C)
      Else IdeSt[C] := $50;
    End;
  End;
  IdeDataIn := V;
End;

Procedure IdeDataOut(C, Size, V : LongInt);
Var K, B : LongInt;
Begin
  If (IdeWr[C] = 0) Or (IdeLen[C] <= 0) Then Exit;
  B := C * IdeBufSz + IdePos[C];
  For K := 0 To Size - 1 Do IdeBuf[B + K] := (V Shr (K * 8)) And 255;
  IdePos[C] := IdePos[C] + Size;
  If IdePos[C] >= IdeLen[C] Then
  Begin
    If IdePkt[C] <> 0 Then
    Begin
      IdeWr[C] := 0; IdeLen[C] := 0;
      AtapiCmd(C);
    End
    Else IdeWriteBlk(C);
  End;
End;

Function IdeIn(P, Size : LongInt) : LongInt;
Var C, R, U : LongInt;
Begin
  If (P >= $170) And (P <= $177) Or (P = $376) Then C := 1 Else C := 0;
  U := IdeSel(C);
  R := 0;
  Case P And 7 Of
    0 : If P And $200 = 0 Then
        Begin
          IdeIn := IdeDataIn(C, Size);
          Exit;
        End;
  End;
  If (P = $3F6) Or (P = $376) Then
  Begin
    If U < 0 Then R := 0 Else R := IdeSt[C];
  End
  Else
    Case P And 7 Of
      1 : R := IdeErr[C];
      2 : R := IdeCnt[C];
      3 : R := IdeLbaL[C];
      4 : R := IdeLbaM[C];
      5 : R := IdeLbaH[C];
      6 : R := IdeDev[C] Or $A0;
      7 : If U < 0 Then R := 0 Else R := IdeSt[C];
    End;
  IdeIn := R;
End;

Procedure IdeOut(P, Size, V : LongInt);
Var C : LongInt;
Begin
  If (P >= $170) And (P <= $177) Or (P = $376) Then C := 1 Else C := 0;
  If (P = $3F6) Or (P = $376) Then
  Begin
    { registre de controle : bit 2 = remise a zero, bit 1 = nIEN }
    If ((V And 4) <> 0) And ((IdeCtl[C] And 4) = 0) Then
    Begin
      IdeLen[C] := 0; IdeLeft[C] := 0; IdePkt[C] := 0;
      IdeErr[C] := 1; IdeCnt[C] := 1; IdeLbaL[C] := 1; IdeDev[C] := $A0;
      If C = 1 Then Begin IdeLbaM[C] := $14; IdeLbaH[C] := $EB; End
      Else Begin IdeLbaM[C] := 0; IdeLbaH[C] := 0; End;
      IdeSt[C] := $50;
    End;
    IdeCtl[C] := V And 255;
    Exit;
  End;
  Case P And 7 Of
    0 : IdeDataOut(C, Size, V);
    1 : IdeFeat[C] := V And 255;
    2 : IdeCnt[C] := V And 255;
    3 : IdeLbaL[C] := V And 255;
    4 : IdeLbaM[C] := V And 255;
    5 : IdeLbaH[C] := V And 255;
    6 : IdeDev[C] := V And 255;
    7 : IdeCommand(C, V And 255);
  End;
End;

Function IoIn(P, Size : LongInt) : LongInt;
Var V : LongInt;
Begin
  { IDE : le port de donnees rend 16 ou 32 bits }
  If ((P >= $1F0) And (P <= $1F7)) Or ((P >= $170) And (P <= $177)) Or (P = $3F6) Or (P = $376) Then
  Begin
    V := IdeIn(P, Size);
    If ((P And 7) <> 0) Or (P = $3F6) Or (P = $376) Then
    Begin
      If Size = 2 Then V := V Or $FF00 Else If Size = 4 Then V := V Or LongInt($FFFFFF00);
    End;
    IoIn := V;
    Exit;
  End;
  V := $FF;
  Case P Of
    $20, $21 : V := PicIn(0, P - $20);
    $A0, $A1 : V := PicIn(1, P - $A0);
    $40, $41, $42 : V := PitIn(P - $40);
    $60, $64 : V := KbIn(P);
    $61 : Begin
            Port61 := Port61 Xor $10;
            V := Port61 And $1F;
            If (PitCount(2) And $8000) <> 0 Then V := V Or $20;
          End;
    $70 : V := CmIdx;
    $71 : V := CmosIn;
    $92 : V := Port92 Or (A20 Shl 1);
    $3B0..$3DF : V := VgaIn(P);
    $CF8 : V := PciAddr;
    $CFC..$CFF : V := $FF;
  End;
  If Size = 2 Then V := V Or $FF00
  Else If Size = 4 Then
  Begin
    If P = $CFC Then V := -1 Else V := V Or LongInt($FFFFFF00);
  End;
  IoIn := V;
End;

Procedure IoOut(P, Size, V : LongInt);
Begin
  Case P Of
    $20, $21 : PicOut(0, P - $20, V And 255);
    $A0, $A1 : PicOut(1, P - $A0, V And 255);
    $40, $41, $42, $43 : PitOut(P - $40, V And 255);
    $60, $64 : KbWrite(P, V And 255);
    $61 : Port61 := (Port61 And $F0) Or (V And $0F);
    $70 : CmIdx := V And 255;
    $71 : CmRam[CmIdx And $7F] := V And 255;
    $92 : Begin
            Port92 := V And $FC;
            SetA20(V Shr 1);
            If (V And 1) <> 0 Then VmReqReset := 1;
          End;
    $E9 : Begin
            If (V And 255) = 10 Then
            Begin
              DbgOut := DbgOut + Chr(10);
            End
            Else If (V And 255) >= 32 Then DbgLine := DbgLine + Chr(V And 255);
            If Length(DbgLine) > 200 Then DbgLine := Copy(DbgLine, 101, 200);
          End;
    $3B0..$3DF : Begin
                   VgaOut(P, V And 255);
                   If Size >= 2 Then VgaOut(P + 1, (V Shr 8) And 255);
                 End;
    $CF8 : PciAddr := V;
    $1F0..$1F7, $170..$177, $3F6, $376 : IdeOut(P, Size, V);
  End;
End;
{ ==================================================================== }
{ VGA : modes graphiques planaires 16 couleurs (0Dh, 0Eh, 10h, 12h)     }
{ ==================================================================== }

{ La memoire A0000h-AFFFFh n'est pas de la RAM dans ces modes : quatre
  plans de 64 Ko (PlMem, plan p a p * 65536), quatre verrous (PlLatch)
  charges a chaque lecture, et le chemin d'ecriture du controleur
  graphique (modes d'ecriture 0 a 3, rotation, fonction logique,
  set/reset, masque de bits GcReg[8], masque de plans SqReg[2]).
  L'invite n'y accede jamais directement : chaque acces provoque une
  sortie (page absente des tables imbriquees, ou defaut de page en mode
  V86) et MmioEmu emule l'instruction fautive. }

Type
  PlFbArr = Array[0..SW_ * SH_ - 1] Of Byte;
  PlFbPtr = ^PlFbArr;

Var
  PlMem : Array[0..262143] Of Byte;
  PlLatch : Array[0..3] Of Byte;
  PlPal : Array[0..15] Of LongInt;      { index du DAC des 16 couleurs }
  PlLine : Array[0..2047] Of Byte;      { une ligne de points }
  PlFb : LongInt;                       { adresse de Fb (p7) : PlFb := LongInt(@Fb) }
  PlGen : LongInt;                      { compteur d'ecritures (signature) }
  MmioDef32 : Boolean;                  { segment de code de 32 bits }
  MmioCnt : LongInt;                    { instructions emulees }
  { decodage de l'instruction courante }
  MmioIp, MmioSeg, MmioRep, MmioMod, MmioReg, MmioRmN, MmioLin : LongInt;
  MmioOp32, MmioAd32, MmioIsReg : Boolean;

{ ---- registres ---- }

{ mode planaire : chaine-4 et pair/impair inactifs, mode graphique,
  memoire en A0000h }
Function PlActive : Boolean;
Begin
  PlActive := ((SqReg[4] And 8) = 0) And ((GcReg[5] And $10) = 0) And ((GcReg[6] And 1) <> 0) And
              ((GcReg[6] And 8) = 0);
End;

Function PlModeOk(M : LongInt) : Boolean;
Begin
  M := M And $7F;
  PlModeOk := (M = $0D) Or (M = $0E) Or (M = $10) Or (M = $12);
End;

{ octets par ligne et lignes du mode du BIOS }
Function PlBpl : LongInt;
Begin
  If (BdaB($49) And $7F) = $0D Then PlBpl := 40 Else PlBpl := 80;
End;

Function PlRows : LongInt;
Var M : LongInt;
Begin
  M := BdaB($49) And $7F;
  If M = $10 Then PlRows := 350 Else If M = $12 Then PlRows := 480 Else PlRows := 200;
End;

{ hauteur des caracteres du BIOS }
Function PlChH : LongInt;
Var M : LongInt;
Begin
  M := BdaB($49) And $7F;
  If M = $10 Then PlChH := 14 Else If M = $12 Then PlChH := 16 Else PlChH := 8;
End;

{ ---- acces de l'unite centrale ---- }

Function PlRead(Off : LongInt) : LongInt;
Var P, R, C : LongInt;
Begin
  Off := Off And $FFFF;
  PlLatch[0] := PlMem[Off]; PlLatch[1] := PlMem[Off + 65536];
  PlLatch[2] := PlMem[Off + 131072]; PlLatch[3] := PlMem[Off + 196608];
  If (GcReg[5] And 8) = 0 Then R := PlLatch[GcReg[4] And 3]
  Else
  Begin
    { mode de lecture 1 : bit a 1 si la couleur du point est celle de
      GcReg[2] (plans retenus par GcReg[7]) }
    R := 0;
    For P := 0 To 3 Do
      If (GcReg[7] And (1 Shl P)) <> 0 Then
      Begin
        If (GcReg[2] And (1 Shl P)) <> 0 Then C := $FF Else C := 0;
        R := R Or (PlLatch[P] Xor C);
      End;
    R := (Not R) And $FF;
  End;
  PlRead := R;
End;

Procedure PlWrite(Off, V : LongInt);
Var P, Md, Fn, Msk, Mm, D, L, Vr, K : LongInt;
Begin
  Off := Off And $FFFF;
  V := V And $FF;
  Md := GcReg[5] And 3; Fn := (GcReg[3] Shr 3) And 3;
  Msk := GcReg[8]; Mm := SqReg[2] And 15;
  Vr := V;
  If (Md = 0) Or (Md = 3) Then
  Begin
    K := GcReg[3] And 7;
    If K <> 0 Then Vr := ((V Shr K) Or (V Shl (8 - K))) And $FF;
  End;
  If Md = 3 Then Msk := Msk And Vr;
  For P := 0 To 3 Do
    If (Mm And (1 Shl P)) <> 0 Then
    Begin
      L := PlLatch[P];
      If Md = 1 Then D := L
      Else
      Begin
        If Md = 0 Then
        Begin
          If (GcReg[1] And (1 Shl P)) <> 0 Then D := ((GcReg[0] Shr P) And 1) * $FF Else D := Vr;
        End
        Else If Md = 2 Then D := ((V Shr P) And 1) * $FF
        Else D := ((GcReg[0] Shr P) And 1) * $FF;
        If Fn = 1 Then D := D And L
        Else If Fn = 2 Then D := D Or L
        Else If Fn = 3 Then D := D Xor L;
        D := (D And Msk) Or (L And (Not Msk) And $FF);
      End;
      PlMem[P * 65536 + Off] := D And $FF;
    End;
  Inc(PlGen);
End;

{ ---- mode video (tables de la VGA d'IBM) ---- }

Function PlHx(S : String; I : LongInt) : LongInt;
Begin
  PlHx := (Pos(S[I * 2 + 1], '0123456789ABCDEF') - 1) * 16 + Pos(S[I * 2 + 2], '0123456789ABCDEF') - 1;
End;

{ M : 0Dh, 0Eh, 10h, 12h (ou 13h : registres seuls) ; bit 7 : ne pas
  effacer. A appeler a la fin de SetMode (apres DacDefault). }
Procedure PlSetMode(M : LongInt);
Var Clr : Boolean; Mi, Sq, Cr, Ac, Gc : String; K, R, G, B : LongInt;
Begin
  Clr := (M And $80) = 0;
  M := M And $7F;
  Sq := '03010F0006';
  Gc := '000000000000050FFF';
  Ac := '000102030405140738393A3B3C3D3E3F01000F0000';
  Case M Of
    $0D : Begin
            Mi := '63'; Sq := '03090F0006';
            Cr := '2D2728902B80BF1F00C0' + '000000000000' + '9C8E8F140096B9E3FF';
            Ac := '0001020304050607101112131415161701000F0000';
          End;
    $0E : Begin
            Mi := '63';
            Cr := '5F4F50825480BF1F00C0' + '000000000000' + '9C8E8F280096B9E3FF';
            Ac := '0001020304050607101112131415161701000F0000';
          End;
    $10 : Begin
            Mi := 'A3';
            Cr := '5F4F50825480BF1F0040' + '000000000000' + '83855D280F63BAE3FF';
          End;
    $12 : Begin
            Mi := 'E3';
            Cr := '5F4F508254800B3E0040' + '000000000000' + 'EA8CDF2800E704E3FF';
          End;
    $13 : Begin
            Mi := '63'; Sq := '03010F000E';
            Cr := '5F4F50825480BF1F0041' + '000000000000' + '9C8E8F284096B9A3FF';
            Ac := '000102030405060708090A0B0C0D0E0F41000F0000';
            Gc := '000000000040050FFF';
          End;
  Else
    Exit;
  End;
  Misc := PlHx(Mi, 0);
  For K := 0 To 4 Do SqReg[K] := PlHx(Sq, K);
  For K := 0 To 24 Do CrReg[K] := PlHx(Cr, K);
  For K := 0 To 20 Do AcReg[K] := PlHx(Ac, K);
  For K := 0 To 8 Do GcReg[K] := PlHx(Gc, K);
  AcFlip := 0;
  If M = $13 Then Exit;
  { DAC 0-63 : palette de l'EGA (rgbRGB) en 350 et 480 lignes, de la CGA
    (bit 4 : intensite) en 200 lignes }
  For K := 0 To 63 Do
  Begin
    If (M = $0D) Or (M = $0E) Then
    Begin
      R := ((K Shr 2) And 1) * $2A + ((K Shr 4) And 1) * $15;
      G := ((K Shr 1) And 1) * $2A + ((K Shr 4) And 1) * $15;
      B := (K And 1) * $2A + ((K Shr 4) And 1) * $15;
      If (K And $17) = 6 Then G := $15;
    End
    Else
    Begin
      R := ((K Shr 2) And 1) * $2A + ((K Shr 5) And 1) * $15;
      G := ((K Shr 1) And 1) * $2A + ((K Shr 4) And 1) * $15;
      B := (K And 1) * $2A + ((K Shr 3) And 1) * $15;
    End;
    Dac[K * 3] := R; Dac[K * 3 + 1] := G; Dac[K * 3 + 2] := B;
  End;
  { donnees du BIOS : hauteur des caracteres, taille de la page }
  If M = $10 Then BdaSB($85, 14) Else If M = $12 Then BdaSB($85, 16) Else BdaSB($85, 8);
  Case M Of
    $0D : BdaSW($4C, $2000);
    $0E : BdaSW($4C, $4000);
    $10 : BdaSW($4C, $8000);
  Else
    BdaSW($4C, $9600);
  End;
  If Clr Then FillChar(PlMem, SizeOf(PlMem), 0);
  For K := 0 To 3 Do PlLatch[K] := 0;
  Inc(PlGen);
End;

{ ---- services du BIOS (INT 10h) ---- }

{ AH=0Ch : point (bit 7 de C : ou exclusif), page 0 }
Procedure PlPutPix(X, Y, C : LongInt);
Var Off, Msk, P, K, Bpl : LongInt;
Begin
  Bpl := PlBpl;
  If (X < 0) Or (Y < 0) Or (X >= Bpl * 8) Or (Y >= PlRows) Then Exit;
  Off := Y * Bpl + (X Shr 3);
  Msk := $80 Shr (X And 7);
  For P := 0 To 3 Do
  Begin
    K := P * 65536 + Off;
    If (C And $80) <> 0 Then
    Begin
      If (C And (1 Shl P)) <> 0 Then PlMem[K] := PlMem[K] Xor Msk;
    End
    Else If (C And (1 Shl P)) <> 0 Then PlMem[K] := PlMem[K] Or Msk
    Else PlMem[K] := PlMem[K] And ($FF Xor Msk);
  End;
  Inc(PlGen);
End;

{ AH=0Dh }
Function PlGetPix(X, Y : LongInt) : LongInt;
Var Off, P, R, Sh, Bpl : LongInt;
Begin
  R := 0;
  Bpl := PlBpl;
  If (X >= 0) And (Y >= 0) And (X < Bpl * 8) And (Y < PlRows) Then
  Begin
    Off := Y * Bpl + (X Shr 3);
    Sh := 7 - (X And 7);
    For P := 0 To 3 Do R := R Or (((PlMem[P * 65536 + Off] Shr Sh) And 1) Shl P);
  End;
  PlGetPix := R;
End;

{ ligne R de la police du caractere Ch (8 x H) }
Function PlFont(Ch, R, H : LongInt) : LongInt;
Var V : LongInt;
Begin
  Ch := Ch And 255;
  If H = 8 Then V := Font8[Ch * 8 + R]
  Else If H = 14 Then V := GB($F0000 + RomF14 + Ch * 14 + R)
  Else V := Font16[Ch * 16 + R];
  PlFont := V;
End;

{ caractere du BIOS (AH=09h/0Ah/0Eh) : couleur Attr (bit 7 : ou exclusif),
  fond noir }
Procedure PlGfxChar(Col, Row, Ch, Attr : LongInt);
Var H, Bpl, Off, R, B, P, K : LongInt;
Begin
  H := PlChH; Bpl := PlBpl;
  If (Col < 0) Or (Col >= Bpl) Or (Row < 0) Or ((Row + 1) * H > PlRows) Then Exit;
  Off := Row * H * Bpl + Col;
  For R := 0 To H - 1 Do
  Begin
    B := PlFont(Ch, R, H);
    For P := 0 To 3 Do
    Begin
      K := P * 65536 + Off + R * Bpl;
      If (Attr And $80) <> 0 Then
      Begin
        If (Attr And (1 Shl P)) <> 0 Then PlMem[K] := PlMem[K] Xor B;
      End
      Else If (Attr And (1 Shl P)) <> 0 Then PlMem[K] := B
      Else PlMem[K] := 0;
    End;
  End;
  Inc(PlGen);
End;

{ AH=06h/07h : defilement d'une fenetre de caracteres ; lignes vides de
  la couleur Attr }
Procedure PlScroll(Up : Boolean; N, Attr, R1, C1, R2, C2 : LongInt);
Var H, Bpl, Rows, R, L, P, C, Src, Dst, F : LongInt;
Begin
  H := PlChH; Bpl := PlBpl; Rows := PlRows Div H;
  If R2 >= Rows Then R2 := Rows - 1;
  If C2 >= Bpl Then C2 := Bpl - 1;
  If (R1 > R2) Or (C1 > C2) Or (R1 < 0) Or (C1 < 0) Then Exit;
  If (N = 0) Or (N > R2 - R1 + 1) Then N := R2 - R1 + 1;
  For L := 0 To (R2 - R1 + 1) * H - 1 Do
  Begin
    If Up Then R := R1 * H + L Else R := R2 * H + H - 1 - L;
    If Up Then Src := R + N * H Else Src := R - N * H;
    For P := 0 To 3 Do
    Begin
      If (Attr And (1 Shl P)) <> 0 Then F := $FF Else F := 0;
      For C := C1 To C2 Do
      Begin
        Dst := P * 65536 + R * Bpl + C;
        If (Src >= R1 * H) And (Src < (R2 + 1) * H) Then PlMem[Dst] := PlMem[P * 65536 + Src * Bpl + C]
        Else PlMem[Dst] := F;
      End;
    End;
  End;
  Inc(PlGen);
End;

{ ---- image (Fb de p7, adresse dans PlFb) ---- }

{ index du DAC de la couleur V (0-15) par le controleur d'attributs }
Function PlDacIdx(V : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := AcReg[(V And AcReg[$12]) And 15] And $3F;
  If (AcReg[$10] And $80) <> 0 Then P := (P And $0F) Or ((AcReg[$14] And 3) Shl 4);
  P := P Or ((AcReg[$14] And $0C) Shl 4);
  PlDacIdx := P;
End;

Procedure PlRender;
Var Hd, Vd, Ms, Lw, St, Lc, Dots, Sc, Px, Y, Row, Base, Prev, A, X, I, J, K, Sh, V, Fo, M : LongInt;
    B0, B1, B2, B3 : LongInt; D2, H256 : Boolean; F : PlFbPtr;
Begin
  If PlFb = 0 Then Exit;
  F := Pointer(PlFb);
  For K := 0 To 15 Do PlPal[K] := PlDacIdx(K);
  { geometrie d'apres le CRTC }
  Hd := CrReg[1] + 1;
  Vd := CrReg[$12] + ((CrReg[7] And 2) Shl 7) + ((CrReg[7] And $40) Shl 3) + 1;
  Ms := (CrReg[9] And $1F) + 1;
  If (CrReg[9] And $80) <> 0 Then Ms := Ms * 2;
  If (CrReg[$14] And $40) <> 0 Then Lw := CrReg[$13] * 8
  Else If (CrReg[$17] And $40) = 0 Then Lw := CrReg[$13] * 4
  Else Lw := CrReg[$13] * 2;
  D2 := (SqReg[1] And 8) <> 0;
  If (Hd < 20) Or (Vd < 100) Or (Lw = 0) Then
  Begin
    { registres non programmes : valeurs du mode du BIOS }
    M := BdaB($49) And $7F;
    Hd := 80; Vd := 400; Ms := 2; Lw := 80; D2 := False;
    If M = $0D Then Begin Hd := 40; Lw := 40; D2 := True; End
    Else If M = $10 Then Begin Vd := 350; Ms := 1; End
    Else If M = $12 Then Begin Vd := 480; Ms := 1; End;
  End;
  St := (CrReg[$0C] Shl 8) Or CrReg[$0D];
  Lc := CrReg[$18] + ((CrReg[7] And $10) Shl 4) + ((CrReg[9] And $40) Shl 3);
  H256 := (AcReg[$10] And $40) <> 0;
  Dots := Hd * 8; Sc := 0;
  If D2 Then Begin Dots := Dots * 2; Sc := 1; End;
  If H256 Then Sc := Sc + 1;
  If Dots > SW_ Then Dots := SW_;
  Px := (Dots + (1 Shl Sc) - 1) Shr Sc;
  If Px > 2040 Then Px := 2040;
  Prev := -1;
  For Y := 0 To SH_ - 1 Do
  Begin
    Fo := (SH_ - 1 - Y) * SW_;
    If Y >= Vd Then
    Begin
      For X := 0 To SW_ - 1 Do F^[Fo + X] := 0;
    End
    Else
    Begin
      If Y > Lc Then
      Begin
        Base := 0; Row := (Y - Lc - 1) Div Ms;
      End
      Else
      Begin
        Base := St; Row := Y Div Ms;
      End;
      A := Base + Row * Lw;
      If A <> Prev Then
      Begin
        Prev := A;
        If H256 Then
          For X := 0 To Px - 1 Do PlLine[X] := PlMem[(X And 3) * 65536 + ((A + (X Shr 2)) And $FFFF)]
        Else
          For I := 0 To (Px + 7) Div 8 - 1 Do
          Begin
            K := (A + I) And $FFFF;
            B0 := PlMem[K]; B1 := PlMem[K + 65536]; B2 := PlMem[K + 131072]; B3 := PlMem[K + 196608];
            For J := 0 To 7 Do
            Begin
              Sh := 7 - J;
              V := ((B0 Shr Sh) And 1) Or (((B1 Shr Sh) And 1) Shl 1) Or (((B2 Shr Sh) And 1) Shl 2) Or
                   (((B3 Shr Sh) And 1) Shl 3);
              PlLine[I * 8 + J] := PlPal[V];
            End;
          End;
      End;
      If Sc = 0 Then
        For X := 0 To Dots - 1 Do F^[Fo + X] := PlLine[X]
      Else
        For X := 0 To Dots - 1 Do F^[Fo + X] := PlLine[X Shr Sc];
      For X := Dots To SW_ - 1 Do F^[Fo + X] := 0;
    End;
  End;
End;

{ signature de l'image (ne recopier que si elle change) }
Function PlSum : LongInt;
Var S, K : LongInt;
Begin
  S := (PlGen * 7 + BdaB($49)) And $7FFFFFFF;
  For K := 0 To 24 Do S := (S * 31 + CrReg[K]) And $7FFFFFFF;
  For K := 0 To 20 Do S := (S * 31 + AcReg[K]) And $7FFFFFFF;
  For K := 0 To 767 Do S := (S * 7 + Dac[K]) And $7FFFFFFF;
  S := (S * 31 + SqReg[1] + SqReg[4] * 256 + GcReg[5] * 65536) And $7FFFFFFF;
  PlSum := S;
End;

{ ==================================================================== }
{ Emulation d'une instruction qui touche A0000h-AFFFFh                  }
{ ==================================================================== }

{ octet de l'adresse lineaire Lin : plans du VGA ou memoire de l'invite }
Function MmioRdB(Lin : LongInt) : LongInt;
Var P, R : LongInt;
Begin
  P := GPhys(Lin);
  If (P >= $A0000) And (P < $B0000) And PlActive Then R := PlRead(P - $A0000) Else R := GB(P);
  MmioRdB := R;
End;

Procedure MmioWrB(Lin, V : LongInt);
Var P : LongInt;
Begin
  P := GPhys(Lin);
  If (P >= $A0000) And (P < $B0000) And PlActive Then PlWrite(P - $A0000, V) Else SB(P, V And $FF);
End;

Function MmioRd(Lin, Sz : LongInt) : LongInt;
Var K, V : LongInt;
Begin
  V := 0;
  For K := 0 To Sz - 1 Do V := V Or (MmioRdB(Lin + K) Shl (K * 8));
  MmioRd := V;
End;

Procedure MmioWr(Lin, Sz, V : LongInt);
Var K : LongInt;
Begin
  For K := 0 To Sz - 1 Do MmioWrB(Lin + K, (V Shr (K * 8)) And $FF);
End;

Function MmioFetch : LongInt;
Var R : LongInt;
Begin
  R := LB(Fr_[fCSB] + MmioIp);
  MmioIp := MmioIp + 1;
  If Not MmioDef32 Then MmioIp := MmioIp And $FFFF;
  MmioFetch := R;
End;

Function MmioFetchW : LongInt;
Var R : LongInt;
Begin
  R := MmioFetch;
  R := R Or (MmioFetch Shl 8);
  MmioFetchW := R;
End;

Function MmioFetchL : LongInt;
Var R : LongInt;
Begin
  R := MmioFetchW;
  R := R Or (MmioFetchW Shl 16);
  MmioFetchL := R;
End;

Function MmioSx8(V : LongInt) : LongInt;
Begin
  V := V And $FF;
  If V >= $80 Then V := V Or LongInt($FFFFFF00);
  MmioSx8 := V;
End;

Function MmioSx16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V Or LongInt($FFFF0000);
  MmioSx16 := V;
End;

{ valeur immediate de Sz octets }
Function MmioImm(Sz : LongInt) : LongInt;
Var R : LongInt;
Begin
  If Sz = 1 Then R := MmioFetch Else If Sz = 2 Then R := MmioFetchW Else R := MmioFetchL;
  MmioImm := R;
End;

Function MmioMask(Sz : LongInt) : LongInt;
Begin
  If Sz = 1 Then MmioMask := $FF Else If Sz = 2 Then MmioMask := $FFFF Else MmioMask := -1;
End;

Function MmioSign(Sz : LongInt) : LongInt;
Begin
  If Sz = 1 Then MmioSign := $80 Else If Sz = 2 Then MmioSign := $8000 Else MmioSign := LongInt($80000000);
End;

{ registre n (codage x86 : AX CX DX BX SP BP SI DI) -> indice du cadre }
Function MmioRi(R : LongInt) : LongInt;
Var I : LongInt;
Begin
  Case R And 7 Of
    0 : I := fAX;
    1 : I := fCX;
    2 : I := fDX;
    3 : I := fBX;
    4 : I := fSP;
    5 : I := fBP;
    6 : I := fSI;
  Else
    I := fDI;
  End;
  MmioRi := I;
End;

Function MmioGetR(R, Sz : LongInt) : LongInt;
Var V : LongInt;
Begin
  If Sz = 1 Then
  Begin
    If R < 4 Then V := Fr_[MmioRi(R)] And $FF Else V := (Fr_[MmioRi(R - 4)] Shr 8) And $FF;
  End
  Else If Sz = 2 Then V := Fr_[MmioRi(R)] And $FFFF
  Else V := Fr_[MmioRi(R)];
  MmioGetR := V;
End;

Procedure MmioSetR(R, Sz, V : LongInt);
Begin
  If Sz = 1 Then
  Begin
    If R < 4 Then SetLo(MmioRi(R), V) Else SetHi(MmioRi(R - 4), V);
  End
  Else If Sz = 2 Then Set16(MmioRi(R), V)
  Else Fr_[MmioRi(R)] := V;
End;

{ octet modR/M (et SIB, deplacement) : MmioIsReg/MmioRmN ou MmioLin }
Procedure MmioModRm;
Var M, Rm, Ofs, Sib, Idx, Bs, DSeg : LongInt;
Begin
  M := MmioFetch;
  MmioMod := (M Shr 6) And 3; MmioReg := (M Shr 3) And 7; Rm := M And 7;
  MmioIsReg := MmioMod = 3; MmioRmN := Rm;
  MmioLin := 0;
  If MmioIsReg Then Exit;
  DSeg := fDSB; Ofs := 0;
  If Not MmioAd32 Then
  Begin
    Case Rm Of
      0 : Ofs := Fr_[fBX] + Fr_[fSI];
      1 : Ofs := Fr_[fBX] + Fr_[fDI];
      2 : Begin Ofs := Fr_[fBP] + Fr_[fSI]; DSeg := fSSB; End;
      3 : Begin Ofs := Fr_[fBP] + Fr_[fDI]; DSeg := fSSB; End;
      4 : Ofs := Fr_[fSI];
      5 : Ofs := Fr_[fDI];
      6 : If MmioMod = 0 Then Ofs := MmioFetchW Else Begin Ofs := Fr_[fBP]; DSeg := fSSB; End;
    Else
      Ofs := Fr_[fBX];
    End;
    If MmioMod = 1 Then Ofs := Ofs + MmioSx8(MmioFetch)
    Else If MmioMod = 2 Then Ofs := Ofs + MmioFetchW;
    Ofs := Ofs And $FFFF;
  End
  Else
  Begin
    If Rm = 4 Then
    Begin
      Sib := MmioFetch;
      Idx := (Sib Shr 3) And 7; Bs := Sib And 7;
      If (Bs = 5) And (MmioMod = 0) Then Ofs := MmioFetchL
      Else
      Begin
        Ofs := Fr_[MmioRi(Bs)];
        If (Bs = 4) Or (Bs = 5) Then DSeg := fSSB;
      End;
      If Idx <> 4 Then Ofs := Ofs + (Fr_[MmioRi(Idx)] Shl ((Sib Shr 6) And 3));
    End
    Else If (Rm = 5) And (MmioMod = 0) Then Ofs := MmioFetchL
    Else
    Begin
      Ofs := Fr_[MmioRi(Rm)];
      If Rm = 5 Then DSeg := fSSB;
    End;
    If MmioMod = 1 Then Ofs := Ofs + MmioSx8(MmioFetch)
    Else If MmioMod = 2 Then Ofs := Ofs + MmioFetchL;
  End;
  If MmioSeg >= 0 Then DSeg := MmioSeg;
  MmioLin := Fr_[DSeg] + Ofs;
End;

Function MmioRdOp(Sz : LongInt) : LongInt;
Var V : LongInt;
Begin
  If MmioIsReg Then V := MmioGetR(MmioRmN, Sz) Else V := MmioRd(MmioLin, Sz);
  MmioRdOp := V;
End;

Procedure MmioWrOp(Sz, V : LongInt);
Begin
  If MmioIsReg Then MmioSetR(MmioRmN, Sz, V) Else MmioWr(MmioLin, Sz, V);
End;

{ ---- drapeaux : CF 1, PF 4, AF 10h, ZF 40h, SF 80h, OF 800h ---- }

Function MmioSZP(R, Sz : LongInt) : LongInt;
Var F, K, N : LongInt;
Begin
  F := 0;
  R := R And MmioMask(Sz);
  If R = 0 Then F := F Or $40;
  If (R And MmioSign(Sz)) <> 0 Then F := F Or $80;
  N := 0;
  For K := 0 To 7 Do If (R And (1 Shl K)) <> 0 Then Inc(N);
  If (N And 1) = 0 Then F := F Or 4;
  MmioSZP := F;
End;

{ A + B + C sur Sz octets ; Cy : retenue sortante (0/1) }
Function MmioAddC(A, B, C, Sz : LongInt; Var Cy : LongInt) : LongInt;
Var Lo, Hi, R : LongInt;
Begin
  Lo := (A And $FFFF) + (B And $FFFF) + C;
  Hi := ((A Shr 16) And $FFFF) + ((B Shr 16) And $FFFF) + ((Lo Shr 16) And 3);
  R := ((Hi And $FFFF) Shl 16) Or (Lo And $FFFF);
  If Sz = 1 Then Cy := (R Shr 8) And 1
  Else If Sz = 2 Then Cy := (Lo Shr 16) And 1
  Else Cy := (Hi Shr 16) And 1;
  MmioAddC := R And MmioMask(Sz);
End;

{ operation Op (0 ADD 1 OR 2 ADC 3 SBB 4 AND 5 SUB 6 XOR 7 CMP), drapeaux
  dans Fr_[fFL] }
Function MmioAlu(Op, A, B, Sz : LongInt) : LongInt;
Var R, F, Ci, Cy, Msk, Sg : LongInt;
Begin
  Msk := MmioMask(Sz); Sg := MmioSign(Sz);
  A := A And Msk; B := B And Msk;
  F := 0; Ci := 0; Cy := 0;
  If Op = 1 Then R := A Or B
  Else If Op = 4 Then R := A And B
  Else If Op = 6 Then R := A Xor B
  Else
  Begin
    If (Op = 2) Or (Op = 3) Then Ci := Fr_[fFL] And 1;
    If (Op = 0) Or (Op = 2) Then
    Begin
      R := MmioAddC(A, B, Ci, Sz, Cy);
      If Cy <> 0 Then F := F Or 1;
      If ((A Xor R) And (B Xor R) And Sg) <> 0 Then F := F Or $800;
    End
    Else
    Begin
      R := MmioAddC(A, (Not B) And Msk, 1 - Ci, Sz, Cy);
      If Cy = 0 Then F := F Or 1;
      If ((A Xor B) And (A Xor R) And Sg) <> 0 Then F := F Or $800;
    End;
    If ((A Xor B Xor R) And $10) <> 0 Then F := F Or $10;
  End;
  R := R And Msk;
  F := F Or MmioSZP(R, Sz);
  Fr_[fFL] := (Fr_[fFL] And Not $8D5) Or F;
  MmioAlu := R;
End;

{ decalages et rotations (0 ROL 1 ROR 2 RCL 3 RCR 4 SHL 5 SHR 6 SAL 7 SAR) }
Function MmioShift(Op, A, N, Sz : LongInt) : LongInt;
Var Bits, Msk, Sg, Cf, T, K, F, A0 : LongInt;
Begin
  Msk := MmioMask(Sz); Sg := MmioSign(Sz); Bits := Sz * 8;
  A := A And Msk; A0 := A;
  N := N And $1F;
  If N = 0 Then
  Begin
    MmioShift := A;
    Exit;
  End;
  Cf := Fr_[fFL] And 1;
  For K := 1 To N Do
    Case Op Of
      0 : Begin Cf := (A Shr (Bits - 1)) And 1; A := ((A Shl 1) Or Cf) And Msk; End;
      1 : Begin Cf := A And 1; A := ((A Shr 1) Or (Cf Shl (Bits - 1))) And Msk; End;
      2 : Begin T := (A Shr (Bits - 1)) And 1; A := ((A Shl 1) Or Cf) And Msk; Cf := T; End;
      3 : Begin T := A And 1; A := ((A Shr 1) Or (Cf Shl (Bits - 1))) And Msk; Cf := T; End;
      5 : Begin Cf := A And 1; A := (A Shr 1) And Msk; End;
      7 : Begin Cf := A And 1; A := ((A Shr 1) Or (A And Sg)) And Msk; End;
    Else
      Begin Cf := (A Shr (Bits - 1)) And 1; A := (A Shl 1) And Msk; End;
    End;
  F := Fr_[fFL];
  F := (F And Not 1) Or Cf;
  F := F And Not $800;
  If (Op = 0) Or (Op = 2) Or (Op = 4) Or (Op = 6) Then
  Begin
    If (((A Shr (Bits - 1)) And 1) Xor Cf) <> 0 Then F := F Or $800;
  End
  Else If (Op = 1) Or (Op = 3) Then
  Begin
    If (((A Shr (Bits - 1)) Xor (A Shr (Bits - 2))) And 1) <> 0 Then F := F Or $800;
  End
  Else If Op = 5 Then
  Begin
    If (A0 And Sg) <> 0 Then F := F Or $800;
  End;
  If Op >= 4 Then F := (F And Not $D4) Or MmioSZP(A, Sz);
  Fr_[fFL] := F;
  MmioShift := A;
End;

{ ---- instructions de chaine ---- }

Function MmioAm(V : LongInt) : LongInt;
Begin
  If MmioAd32 Then MmioAm := V Else MmioAm := V And $FFFF;
End;

Procedure MmioStepR(R, D : LongInt);
Begin
  If MmioAd32 Then Fr_[R] := Fr_[R] + D Else Set16(R, Fr_[R] + D);
End;

{ Op : A4 MOVS, A6 CMPS, AA STOS, AC LODS, AE SCAS }
Procedure MmioStr(Op, Sz : LongInt);
Var N, Step, SrcB, K, A, B, S, D : LongInt;
Begin
  If MmioRep <> 0 Then N := MmioAm(Fr_[fCX]) Else N := 1;
  If (Fr_[fFL] And $400) <> 0 Then Step := -Sz Else Step := Sz;
  SrcB := fDSB;
  If MmioSeg >= 0 Then SrcB := MmioSeg;
  While N <> 0 Do
  Begin
    S := MmioAm(Fr_[fSI]); D := MmioAm(Fr_[fDI]);
    If Op = $A4 Then
    Begin
      { octet par octet : lecture (verrous) puis ecriture }
      For K := 0 To Sz - 1 Do
        MmioWrB(Fr_[fESB] + MmioAm(D + K), MmioRdB(Fr_[SrcB] + MmioAm(S + K)));
    End
    Else If Op = $AA Then
    Begin
      For K := 0 To Sz - 1 Do MmioWrB(Fr_[fESB] + MmioAm(D + K), (Fr_[fAX] Shr (K * 8)) And $FF);
    End
    Else If Op = $AC Then
    Begin
      A := 0;
      For K := 0 To Sz - 1 Do A := A Or (MmioRdB(Fr_[SrcB] + MmioAm(S + K)) Shl (K * 8));
      MmioSetR(0, Sz, A);
    End
    Else
    Begin
      B := 0;
      For K := 0 To Sz - 1 Do B := B Or (MmioRdB(Fr_[fESB] + MmioAm(D + K)) Shl (K * 8));
      If Op = $A6 Then
      Begin
        A := 0;
        For K := 0 To Sz - 1 Do A := A Or (MmioRdB(Fr_[SrcB] + MmioAm(S + K)) Shl (K * 8));
      End
      Else A := MmioGetR(0, Sz);
      A := MmioAlu(7, A, B, Sz);
    End;
    If (Op = $A4) Or (Op = $A6) Or (Op = $AC) Then MmioStepR(fSI, Step);
    If Op <> $AC Then MmioStepR(fDI, Step);
    If MmioRep = 0 Then N := 0
    Else
    Begin
      N := MmioAm(N - 1);
      If MmioAd32 Then Fr_[fCX] := N Else Set16(fCX, N);
      If (Op = $A6) Or (Op = $AE) Then
      Begin
        If (MmioRep = $F3) And ((Fr_[fFL] And $40) = 0) Then N := 0;
        If (MmioRep = $F2) And ((Fr_[fFL] And $40) <> 0) Then N := 0;
      End;
    End;
  End;
End;

{ ---- instruction a CS:IP ---- }

Function MmioEmu : Boolean;
Var Op, Sz, W, A, B, R, Cnt, Cf : LongInt; Done, Ok : Boolean;
Begin
  MmioEmu := False;
  MmioIp := Fr_[fIP];
  If Not MmioDef32 Then MmioIp := MmioIp And $FFFF;
  MmioSeg := -1; MmioRep := 0; MmioOp32 := MmioDef32; MmioAd32 := MmioDef32;
  MmioIsReg := False; MmioLin := 0;
  Cnt := 0; Op := 0;
  Repeat
    Op := MmioFetch;
    Inc(Cnt);
    Done := False;
    Case Op Of
      $26 : MmioSeg := fESB;
      $2E : MmioSeg := fCSB;
      $36 : MmioSeg := fSSB;
      $3E : MmioSeg := fDSB;
      $64 : MmioSeg := fFSB;
      $65 : MmioSeg := fGSB;
      $66 : MmioOp32 := Not MmioDef32;
      $67 : MmioAd32 := Not MmioDef32;
      $F2, $F3 : MmioRep := Op;
      $F0 : ;
    Else
      Done := True;
    End;
  Until Done Or (Cnt >= 15);
  If Not Done Then Exit;
  If MmioOp32 Then Sz := 4 Else Sz := 2;
  If (Op And 1) = 0 Then W := 1 Else W := Sz;
  Ok := True;
  If (Op < $40) And ((Op And 7) <= 3) Then
  Begin
    { ADD OR ADC SBB AND SUB XOR CMP, formes r/m }
    MmioModRm;
    If (Op And 2) = 0 Then
    Begin
      A := MmioRdOp(W); B := MmioGetR(MmioReg, W);
    End
    Else
    Begin
      A := MmioGetR(MmioReg, W); B := MmioRdOp(W);
    End;
    R := MmioAlu((Op Shr 3) And 7, A, B, W);
    If ((Op Shr 3) And 7) <> 7 Then
    Begin
      If (Op And 2) = 0 Then MmioWrOp(W, R) Else MmioSetR(MmioReg, W, R);
    End;
  End
  Else If (Op >= $80) And (Op <= $83) Then
  Begin
    If (Op = $80) Or (Op = $82) Then W := 1 Else W := Sz;
    MmioModRm;
    If Op = $83 Then B := MmioSx8(MmioFetch) And MmioMask(W) Else B := MmioImm(W);
    A := MmioRdOp(W);
    R := MmioAlu(MmioReg, A, B, W);
    If MmioReg <> 7 Then MmioWrOp(W, R);
  End
  Else If (Op = $84) Or (Op = $85) Then
  Begin
    MmioModRm;
    A := MmioRdOp(W);
    R := MmioAlu(4, A, MmioGetR(MmioReg, W), W);
  End
  Else If (Op = $86) Or (Op = $87) Then
  Begin
    MmioModRm;
    A := MmioRdOp(W);
    MmioWrOp(W, MmioGetR(MmioReg, W));
    MmioSetR(MmioReg, W, A);
  End
  Else If (Op = $88) Or (Op = $89) Then
  Begin
    MmioModRm;
    MmioWrOp(W, MmioGetR(MmioReg, W));
  End
  Else If (Op = $8A) Or (Op = $8B) Then
  Begin
    MmioModRm;
    MmioSetR(MmioReg, W, MmioRdOp(W));
  End
  Else If (Op = $C6) Or (Op = $C7) Then
  Begin
    MmioModRm;
    If MmioReg <> 0 Then Exit;
    MmioWrOp(W, MmioImm(W));
  End
  Else If (Op >= $A0) And (Op <= $A3) Then
  Begin
    If MmioAd32 Then A := MmioFetchL Else A := MmioFetchW;
    If MmioSeg >= 0 Then A := Fr_[MmioSeg] + A Else A := Fr_[fDSB] + A;
    If Op <= $A1 Then MmioSetR(0, W, MmioRd(A, W)) Else MmioWr(A, W, MmioGetR(0, W));
  End
  Else If (Op >= $A4) And (Op <= $A7) Then MmioStr(Op And $FE, W)
  Else If (Op >= $AA) And (Op <= $AF) Then MmioStr(Op And $FE, W)
  Else If (Op = $C0) Or (Op = $C1) Or ((Op >= $D0) And (Op <= $D3)) Then
  Begin
    MmioModRm;
    If (Op = $C0) Or (Op = $C1) Then B := MmioFetch
    Else If Op >= $D2 Then B := Fr_[fCX] And $FF
    Else B := 1;
    A := MmioRdOp(W);
    If (B And $1F) <> 0 Then MmioWrOp(W, MmioShift(MmioReg, A, B, W));
  End
  Else If (Op = $F6) Or (Op = $F7) Then
  Begin
    MmioModRm;
    If MmioReg >= 4 Then Exit;
    If MmioReg <= 1 Then
    Begin
      B := MmioImm(W);
      A := MmioRdOp(W);
      R := MmioAlu(4, A, B, W);
    End
    Else If MmioReg = 2 Then MmioWrOp(W, Not MmioRdOp(W))
    Else
    Begin
      A := MmioRdOp(W);
      MmioWrOp(W, MmioAlu(5, 0, A, W));
    End;
  End
  Else If (Op = $FE) Or (Op = $FF) Then
  Begin
    MmioModRm;
    If MmioReg >= 2 Then Exit;
    A := MmioRdOp(W);
    Cf := Fr_[fFL] And 1;
    If MmioReg = 0 Then R := MmioAlu(0, A, 1, W) Else R := MmioAlu(5, A, 1, W);
    Fr_[fFL] := (Fr_[fFL] And Not 1) Or Cf;
    MmioWrOp(W, R);
  End
  Else If Op = $0F Then
  Begin
    Op := MmioFetch;
    If (Op <> $B6) And (Op <> $B7) And (Op <> $BE) And (Op <> $BF) Then Exit;
    MmioModRm;
    If (Op And 1) = 0 Then
    Begin
      A := MmioRdOp(1);
      If Op = $BE Then A := MmioSx8(A);
    End
    Else
    Begin
      A := MmioRdOp(2);
      If Op = $BF Then A := MmioSx16(A);
    End;
    MmioSetR(MmioReg, Sz, A);
  End
  Else Ok := False;
  If Not Ok Then Exit;
  If MmioDef32 Then Fr_[fIP] := MmioIp Else Fr_[fIP] := MmioIp And $FFFF;
  Inc(MmioCnt);
  MmioEmu := True;
End;

{ ==================================================================== }
{ BIOS : POST et services                                               }
{ ==================================================================== }

Procedure RomHex(At : LongInt; H : String);
Var I, V : LongInt;
Begin
  I := 1;
  While I < Length(H) Do
  Begin
    V := (Pos(H[I], '0123456789ABCDEF') - 1) * 16 + Pos(H[I + 1], '0123456789ABCDEF') - 1;
    SB(At, V);
    Inc(At);
    I := I + 2;
  End;
End;

Procedure SetVec(N, Seg, Ofs : LongInt);
Begin
  SW(N * 4, Ofs); SW(N * 4 + 2, Seg);
End;

{ curseur materiel (CRTC 0Eh/0Fh) d'apres la page active }
Procedure CrtCursor;
Var P, X, Y : LongInt;
Begin
  P := BdaB($62);
  X := BdaB($50 + P * 2); Y := BdaB($51 + P * 2);
  P := (BdaW($4E) Div 2) + Y * BdaW($4A) + X;
  CrReg[$0E] := (P Shr 8) And 255; CrReg[$0F] := P And 255;
End;

Function TextMode : Boolean;
Var M : LongInt;
Begin
  M := BdaB($49);
  TextMode := (M <= 3) Or (M = 7);
End;

{ mode video (INT 10h AH=00h) }
Procedure SetMode(M : LongInt);
Var Clr : Boolean; K, Cols : LongInt;
Begin
  Clr := (M And $80) = 0;
  M := M And $7F;
  If M = 7 Then M := 3;
  If Not (M In [0, 1, 2, 3, 4, 5, 6, $0D, $0E, $10, $12, $13]) Then M := 3;
  BdaSB($49, M);
  If M <= 1 Then Cols := 40 Else If (M <= 3) Or (M = 6) Then Cols := 80 Else Cols := 40;
  If (M = $12) Or (M = $0E) Or (M = $10) Then Cols := 80;
  BdaSW($4A, Cols);
  BdaSW($4E, 0); BdaSB($62, 0);
  For K := 0 To 15 Do BdaSB($50 + K, 0);
  BdaSB($84, 24);
  If M = $12 Then BdaSB($84, 29);
  If M <= 3 Then
  Begin
    BdaSB($85, 16);
    If Cols = 40 Then BdaSW($4C, 2048) Else BdaSW($4C, 4096);
    FontRom(16);
    If Clr Then For K := 0 To 16383 Do SW($B8000 + K * 2, $0720);
  End
  Else
  Begin
    BdaSB($85, 8);
    If M = $13 Then BdaSW($4C, 64000) Else BdaSW($4C, 16384);
    If Clr Then
    Begin
      If M >= $0D Then For K := 0 To 65535 Do SB($A0000 + K, 0)
      Else For K := 0 To 16383 Do SB($B8000 + K, 0);
    End;
  End;
  BdaSW($60, $0607);
  For K := 0 To 31 Do CrReg[K] := 0;
  CrReg[$0A] := 14; CrReg[$0B] := 15;
  AcDefault;
  If M = $13 Then AcReg[$10] := $41 Else If M > 3 Then AcReg[$10] := 1;
  DacDefault;
  SqReg[2] := 3; SqReg[4] := 2; GcReg[6] := $0E;
  If M >= $0D Then Begin SqReg[2] := $0F; SqReg[4] := 6; GcReg[6] := 5; End;
  { modes planaires du VGA (et registres du mode 13h) : tables d'IBM }
  If PlModeOk(M) Or (M = $13) Then
  Begin
    If Clr Then PlSetMode(M) Else PlSetMode(M Or $80);
  End;
  CrtCursor;
End;

Procedure ScrollWin(Up : Boolean; N, Attr, R1, C1, R2, C2 : LongInt);
Var Cols, Rows, R, C, Base, Src : LongInt;
Begin
  If PlModeOk(BdaB($49)) Then
  Begin
    PlScroll(Up, N, Attr, R1, C1, R2, C2);
    Exit;
  End;
  Cols := BdaW($4A); Rows := BdaB($84) + 1;
  If R2 >= Rows Then R2 := Rows - 1;
  If C2 >= Cols Then C2 := Cols - 1;
  If (R1 > R2) Or (C1 > C2) Then Exit;
  If (N = 0) Or (N > R2 - R1 + 1) Then N := R2 - R1 + 1;
  If BdaB($49) = $13 Then
  Begin
    { 320 x 200 : cases de 8 x 8 }
    If Up Then
      For R := R1 To R2 Do
        For C := 0 To 7 Do
        Begin
          If R + N <= R2 Then CopyB(GMem + $A0000 + ((R + N) * 8 + C) * 320 + C1 * 8,
                                    GMem + $A0000 + (R * 8 + C) * 320 + C1 * 8, (C2 - C1 + 1) * 8)
          Else For Src := C1 * 8 To C2 * 8 + 7 Do SB($A0000 + (R * 8 + C) * 320 + Src, Attr);
        End
    Else
      For R := R2 DownTo R1 Do
        For C := 0 To 7 Do
        Begin
          If R - N >= R1 Then CopyB(GMem + $A0000 + ((R - N) * 8 + C) * 320 + C1 * 8,
                                    GMem + $A0000 + (R * 8 + C) * 320 + C1 * 8, (C2 - C1 + 1) * 8)
          Else For Src := C1 * 8 To C2 * 8 + 7 Do SB($A0000 + (R * 8 + C) * 320 + Src, Attr);
        End;
    Exit;
  End;
  If Not TextMode Then Exit;
  Base := $B8000 + BdaW($4E);
  If Up Then
    For R := R1 To R2 Do
    Begin
      If R + N <= R2 Then CopyB(GMem + Base + ((R + N) * Cols + C1) * 2, GMem + Base + (R * Cols + C1) * 2,
                                (C2 - C1 + 1) * 2)
      Else For C := C1 To C2 Do SW(Base + (R * Cols + C) * 2, (Attr Shl 8) Or 32);
    End
  Else
    For R := R2 DownTo R1 Do
    Begin
      If R - N >= R1 Then CopyB(GMem + Base + ((R - N) * Cols + C1) * 2, GMem + Base + (R * Cols + C1) * 2,
                                (C2 - C1 + 1) * 2)
      Else For C := C1 To C2 Do SW(Base + (R * Cols + C) * 2, (Attr Shl 8) Or 32);
    End;
End;

{ caractere en mode graphique (polices 8 x 8) }
Procedure GfxChar(X, Y, Ch, Color : LongInt);
Var R, C, B, M, A : LongInt;
Begin
  If PlModeOk(BdaB($49)) Then
  Begin
    PlGfxChar(X, Y, Ch, Color);
    Exit;
  End;
  M := BdaB($49);
  For R := 0 To 7 Do
  Begin
    B := Font8[Ch * 8 + R];
    For C := 0 To 7 Do
      If M = $13 Then
      Begin
        If (B And ($80 Shr C)) <> 0 Then SB($A0000 + (Y * 8 + R) * 320 + X * 8 + C, Color)
        Else SB($A0000 + (Y * 8 + R) * 320 + X * 8 + C, 0);
      End
      Else If (M = 4) Or (M = 5) Then
      Begin
        A := $B8000 + ((Y * 8 + R) And 1) * $2000 + ((Y * 8 + R) Div 2) * 80 + (X * 8 + C) Div 4;
        If (B And ($80 Shr C)) <> 0 Then
          SB(A, (GB(A) And Not (3 Shl (6 - ((X * 8 + C) Mod 4) * 2))) Or ((Color And 3) Shl (6 - ((X * 8 + C) Mod 4) * 2)))
        Else SB(A, GB(A) And Not (3 Shl (6 - ((X * 8 + C) Mod 4) * 2)));
      End
      Else If M = 6 Then
      Begin
        A := $B8000 + ((Y * 8 + R) And 1) * $2000 + ((Y * 8 + R) Div 2) * 80 + X;
        SB(A, B);
      End;
  End;
End;

Procedure PutCh(Ch, Attr, Count : LongInt; UseAttr : Boolean);
Var P, X, Y, Cols, A, K : LongInt;
Begin
  P := GBH And 7;
  X := BdaB($50 + P * 2); Y := BdaB($51 + P * 2);
  Cols := BdaW($4A);
  If TextMode Then
  Begin
    A := $B8000 + P * BdaW($4C) + (Y * Cols + X) * 2;
    For K := 0 To Count - 1 Do
    Begin
      SB(A + K * 2, Ch);
      If UseAttr Then SB(A + K * 2 + 1, Attr);
    End;
  End
  Else
    For K := 0 To Count - 1 Do
      If X + K < Cols Then GfxChar(X + K, Y, Ch, Attr);
End;

{ teletype (INT 10h AH=0Eh) }
Procedure Tty(Ch, Color : LongInt);
Var P, X, Y, Cols, Rows, A : LongInt;
Begin
  P := BdaB($62);
  X := BdaB($50 + P * 2); Y := BdaB($51 + P * 2);
  Cols := BdaW($4A); Rows := BdaB($84) + 1;
  Case Ch Of
    7 : ;
    8 : If X > 0 Then Dec(X);
    10 : Inc(Y);
    13 : X := 0;
  Else
    If TextMode Then
    Begin
      A := $B8000 + P * BdaW($4C) + (Y * Cols + X) * 2;
      SB(A, Ch);
    End
    Else GfxChar(X, Y, Ch, Color);
    Inc(X);
    If X >= Cols Then
    Begin
      X := 0;
      Inc(Y);
    End;
  End;
  If Y >= Rows Then
  Begin
    If TextMode Then
    Begin
      A := GB($B8000 + P * BdaW($4C) + ((Rows - 1) * Cols + X) * 2 + 1);
      If A = 0 Then A := 7;
      ScrollWin(True, 1, A, 0, 0, Rows - 1, Cols - 1);
    End
    Else ScrollWin(True, 1, 0, 0, 0, Rows - 1, Cols - 1);
    Y := Rows - 1;
  End;
  BdaSB($50 + P * 2, X); BdaSB($51 + P * 2, Y);
  CrtCursor;
End;

Procedure PutPix(X, Y, C : LongInt);
Var M, A, Sh : LongInt;
Begin
  M := BdaB($49);
  If M = $13 Then
  Begin
    If (X < 320) And (Y < 200) Then
      If (C And $80) <> 0 Then SB($A0000 + Y * 320 + X, GB($A0000 + Y * 320 + X) Xor (C And $7F))
      Else SB($A0000 + Y * 320 + X, C);
  End
  Else If (M = 4) Or (M = 5) Then
  Begin
    A := $B8000 + (Y And 1) * $2000 + (Y Div 2) * 80 + X Div 4;
    Sh := 6 - (X Mod 4) * 2;
    If (C And $80) <> 0 Then SB(A, GB(A) Xor ((C And 3) Shl Sh))
    Else SB(A, (GB(A) And Not (3 Shl Sh)) Or ((C And 3) Shl Sh));
  End
  Else If M = 6 Then
  Begin
    A := $B8000 + (Y And 1) * $2000 + (Y Div 2) * 80 + X Div 8;
    If (C And 1) <> 0 Then SB(A, GB(A) Or ($80 Shr (X Mod 8))) Else SB(A, GB(A) And Not ($80 Shr (X Mod 8)));
  End;
End;

Function GetPix(X, Y : LongInt) : LongInt;
Var M : LongInt;
Begin
  M := BdaB($49);
  GetPix := 0;
  If M = $13 Then GetPix := GB($A0000 + Y * 320 + X)
  Else If (M = 4) Or (M = 5) Then
    GetPix := (GB($B8000 + (Y And 1) * $2000 + (Y Div 2) * 80 + X Div 4) Shr (6 - (X Mod 4) * 2)) And 3
  Else If M = 6 Then
    GetPix := (GB($B8000 + (Y And 1) * $2000 + (Y Div 2) * 80 + X Div 8) Shr (7 - X Mod 8)) And 1;
End;

Procedure Int10;
Var Ah, P, K, N, A, Hgt : LongInt;
Begin
  Ah := GAH;
  Case Ah Of
    $00 : SetMode(GAL);
    $01 : Begin BdaSW($60, GCX); CrReg[$0A] := GCH; CrReg[$0B] := GCL; End;
    $02 : Begin
            P := GBH And 7;
            BdaSB($50 + P * 2, GDL); BdaSB($51 + P * 2, GDH);
            CrtCursor;
          End;
    $03 : Begin
            P := GBH And 7;
            Set16(fDX, BdaW($50 + P * 2));
            Set16(fCX, BdaW($60));
          End;
    $05 : Begin
            BdaSB($62, GAL And 7);
            BdaSW($4E, (GAL And 7) * BdaW($4C));
            CrReg[$0C] := (BdaW($4E) Div 2) Shr 8; CrReg[$0D] := (BdaW($4E) Div 2) And 255;
            CrtCursor;
          End;
    $06, $07 : ScrollWin(Ah = 6, GAL, GBH, GCH, GCL, GDH, GDL);
    $08 : Begin
            P := GBH And 7;
            If TextMode Then
              Set16(fAX, GW($B8000 + P * BdaW($4C) + (BdaB($51 + P * 2) * BdaW($4A) + BdaB($50 + P * 2)) * 2))
            Else Set16(fAX, 0);
          End;
    $09 : PutCh(GAL, GBL, GCX, True);
    $0A : PutCh(GAL, GBL, GCX, False);
    $0B : ;
    $0C : If PlModeOk(BdaB($49)) Then PlPutPix(GCX, GDX, GAL) Else PutPix(GCX, GDX, GAL);
    $0D : If PlModeOk(BdaB($49)) Then SetLo(fAX, PlGetPix(GCX, GDX)) Else SetLo(fAX, GetPix(GCX, GDX));
    $0E : Tty(GAL, GBL);
    $0F : Begin
            SetLo(fAX, BdaB($49));
            SetHi(fAX, BdaW($4A));
            SetHi(fBX, BdaB($62));
          End;
    $10 : Case GAL Of
            $00 : AcReg[GBL And 15] := GBH;
            $01 : AcReg[$11] := GBH;
            $02 : For K := 0 To 16 Do
                    If K < 16 Then AcReg[K] := LB(SegLin(Fr_[fESB], GDX + K)) Else AcReg[$11] := LB(SegLin(Fr_[fESB], GDX + K));
            $03 : If GBL = 0 Then AcReg[$10] := AcReg[$10] And Not 8 Else AcReg[$10] := AcReg[$10] Or 8;
            $07 : SetHi(fBX, AcReg[GBL And 31]);
            $08 : SetHi(fBX, AcReg[$11]);
            $09 : For K := 0 To 16 Do
                    If K < 16 Then LSB(SegLin(Fr_[fESB], GDX + K), AcReg[K]) Else LSB(SegLin(Fr_[fESB], GDX + K), AcReg[$11]);
            $10 : Begin
                    A := (GBX And 255) * 3;
                    Dac[A] := GDH And 63; Dac[A + 1] := GCH And 63; Dac[A + 2] := GCL And 63;
                  End;
            $12 : For K := 0 To GCX * 3 - 1 Do
                    If (GBX * 3 + K) < 768 Then Dac[GBX * 3 + K] := LB(SegLin(Fr_[fESB], GDX + K)) And 63;
            $15 : Begin
                    A := (GBX And 255) * 3;
                    SetHi(fDX, Dac[A]); SetHi(fCX, Dac[A + 1]); SetLo(fCX, Dac[A + 2]);
                  End;
            $17 : For K := 0 To GCX * 3 - 1 Do
                    If (GBX * 3 + K) < 768 Then LSB(SegLin(Fr_[fESB], GDX + K), Dac[GBX * 3 + K]);
            $1B : ;
          End;
    $11 : Begin
            Case GAL Of
              $00, $10 : Begin
                           Hgt := GBH;
                           If Hgt = 0 Then Hgt := 16;
                           FontPut(SegLin(Fr_[fESB], Fr_[fBP]), GDX, GCX, Hgt, True);
                           If GAL = $10 Then
                           Begin
                             BdaSB($85, Hgt);
                             BdaSB($84, 400 Div Hgt - 1);
                           End;
                         End;
              $01, $11 : Begin FontRom(14); If GAL = $11 Then Begin BdaSB($85, 14); BdaSB($84, 27); End; End;
              $02, $12 : Begin FontRom(8); If GAL = $12 Then Begin BdaSB($85, 8); BdaSB($84, 49); End; End;
              $04, $14 : Begin FontRom(16); If GAL = $14 Then Begin BdaSB($85, 16); BdaSB($84, 24); End; End;
              $03 : ;
              $20, $21, $22, $23, $24 : ;
              $30 : Begin
                      Case GBH Of
                        0 : Begin Fr_[fES] := GW($1F * 4 + 2); Set16(fBP, GW($1F * 4)); End;
                        1 : Begin Fr_[fES] := GW($43 * 4 + 2); Set16(fBP, GW($43 * 4)); End;
                        2, 5 : Begin Fr_[fES] := $F000; Set16(fBP, RomF14); End;
                        3 : Begin Fr_[fES] := $F000; Set16(fBP, RomF8); End;
                        4 : Begin Fr_[fES] := $F000; Set16(fBP, RomF8A + 1024); End;
                      Else
                        Fr_[fES] := $F000; Set16(fBP, RomF16);
                      End;
                      Fr_[fSET] := Fr_[fSET] Or 1;
                      Set16(fCX, BdaB($85));
                      SetLo(fDX, BdaB($84));
                    End;
            End;
          End;
    $12 : Case GBL Of
            $10 : Begin Set16(fBX, $0003); Set16(fCX, $0009); End;
            $30, $31, $32, $33, $34, $36 : SetLo(fAX, $12);
          End;
    $13 : Begin
            { chaine : ES:BP, CX caracteres, DH:DL position, BL attribut }
            P := GBH And 7;
            N := GCX;
            A := SegLin(Fr_[fESB], Fr_[fBP]);
            K := BdaW($50 + P * 2);
            BdaSB($50 + P * 2, GDL); BdaSB($51 + P * 2, GDH);
            For Hgt := 0 To N - 1 Do
            Begin
              If (GAL And 2) <> 0 Then
              Begin
                If (LB(A + Hgt * 2) >= 32) And TextMode Then
                  SB($B8000 + P * BdaW($4C) + (BdaB($51 + P * 2) * BdaW($4A) + BdaB($50 + P * 2)) * 2 + 1,
                     LB(A + Hgt * 2 + 1));
                Tty(LB(A + Hgt * 2), LB(A + Hgt * 2 + 1));
              End
              Else
              Begin
                If (LB(A + Hgt) >= 32) And TextMode Then
                  SB($B8000 + P * BdaW($4C) + (BdaB($51 + P * 2) * BdaW($4A) + BdaB($50 + P * 2)) * 2 + 1, GBL);
                Tty(LB(A + Hgt), GBL);
              End;
            End;
            If (GAL And 1) = 0 Then
            Begin
              BdaSW($50 + P * 2, K);
              CrtCursor;
            End;
          End;
    $1A : Begin
            If GAL = 0 Then Set16(fBX, $0008);
            SetLo(fAX, $1A);
          End;
    $1B : SetLo(fAX, 0);
    $4F : Set16(fAX, $014F);
  End;
End;

{ ---- INT 13h ---- }

{ lecteur du BIOS -> unite ; avec l'emulation El Torito, l'image du
  CD-ROM devient la disquette 00h (la vraie passe en 01h) ou le disque
  80h (les disques passent en 81h et 82h) ; E0h : le CD-ROM lui-meme }
Function DiskOf(Dl : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := -1;
  If CdOn And (Dl = $E0) Then D := DkCd
  Else If CdEmuOn And (CdEmu < 4) Then
  Begin
    If Dl = 0 Then D := DkEmu
    Else If Dl = 1 Then D := 2
    Else If Dl = $80 Then D := 0
    Else If Dl = $81 Then D := 1;
  End
  Else If CdEmuOn Then
  Begin
    If Dl = $80 Then D := DkEmu
    Else If Dl = $81 Then D := 0
    Else If Dl = $82 Then D := 1
    Else If Dl = 0 Then D := 2;
  End
  Else If Dl = $80 Then D := 0
  Else If Dl = $81 Then D := 1
  Else If Dl = 0 Then D := 2;
  If (D >= 0) And (DkH[D] < 0) Then D := -1;
  DiskOf := D;
End;

{ unite de type disquette (2 ou image El Torito de disquette) }
Function IsFd(D : LongInt) : Boolean;
Begin
  IsFd := (D = 2) Or ((D = DkEmu) And (CdEmu < 4));
End;

{ type de disquette pour INT 13h 08h : 2 (1,2 Mo), 4 (1,44), 6 (2,88) }
Function FdType(D : LongInt) : LongInt;
Begin
  If DkSect[D] >= 5760 Then FdType := 6
  Else If DkSect[D] = 2400 Then FdType := 2
  Else If DkSect[D] <= 1440 Then FdType := 3
  Else FdType := 4;
End;

Procedure DiskRet(Dl, St : LongInt);
Begin
  SetHi(fAX, St);
  SetCF(St <> 0);
  If Dl >= $80 Then BdaSB($74, St) Else BdaSB($41, St);
End;

{ N secteurs de Lba <-> memoire de l'invite (lineaire Lin) ; rend le
  nombre traite }
Function DiskXfer(D, Lba, N, Lin : LongInt; Wr : Boolean) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    If Wr Then
    Begin
      FromGuest(Lin + K * 512, LongInt(@SecBuf), 512);
      If Not DkWriteSec(D, Lba + K, LongInt(@SecBuf)) Then Break;
    End
    Else
    Begin
      If Not DkReadSec(D, Lba + K, LongInt(@SecBuf)) Then Break;
      ToGuest(Lin + K * 512, LongInt(@SecBuf), 512);
    End;
    Inc(K);
  End;
  DiskXfer := K;
End;

Procedure Int13;
Var Ah, Dl, D, C, H, S, Lba, N, Done, A, Nh : LongInt;
Begin
  Ah := GAH; Dl := GDL;
  D := DiskOf(Dl);
  Nh := 0;
  If DkH[0] >= 0 Then Inc(Nh);
  If DkH[1] >= 0 Then Inc(Nh);
  If CdEmuOn And (CdEmu = 4) Then Inc(Nh);
  If (D = DkCd) And (Ah >= 2) And (Ah <= $3F) And (Ah <> 8) And (Ah <> $15) Then
  Begin
    DiskRet(Dl, 1);
    Exit;
  End;
  Case Ah Of
    $00, $0D : If (D >= 0) Or (Dl < $80) Then DiskRet(Dl, 0) Else DiskRet(Dl, 1);
    $16 : If (D = 2) And (FdChanged <> 0) Then
          Begin
            { disquette changee (menu Peripheriques de la fenetre) }
            FdChanged := 0;
            DiskRet(Dl, 6);
          End
          Else If D < 0 Then DiskRet(Dl, $80) Else DiskRet(Dl, 0);
    $01 : Begin
            If Dl >= $80 Then SetHi(fAX, BdaB($74)) Else SetHi(fAX, BdaB($41));
            SetCF(GAH <> 0);
          End;
    $02, $03, $04 :
      Begin
        If D < 0 Then Begin DiskRet(Dl, $80); SetLo(fAX, 0); Exit; End;
        C := GCH Or ((GCL And $C0) Shl 2); H := GDH; S := GCL And 63; N := GAL;
        If (S < 1) Or (S > DkSpt[D]) Or (H >= DkHeads[D]) Then Begin DiskRet(Dl, $04); SetLo(fAX, 0); Exit; End;
        Lba := (C * DkHeads[D] + H) * DkSpt[D] + S - 1;
        If Ah = 4 Then Begin DiskRet(Dl, 0); Exit; End;
        Done := DiskXfer(D, Lba, N, SegLin(Fr_[fESB], GBX), Ah = 3);
        SetLo(fAX, Done);
        If Done = N Then DiskRet(Dl, 0)
        Else If (Ah = 3) And (DkRO[D] <> 0) Then DiskRet(Dl, 3)
        Else DiskRet(Dl, 4);
      End;
    $08 : Begin
            If D < 0 Then
            Begin
              If Dl < $80 Then
              Begin
                Set16(fBX, 0); Set16(fCX, 0); Set16(fDX, 0); DiskRet(Dl, 0);
              End
              Else DiskRet(Dl, 7);
              Exit;
            End;
            If D = DkCd Then Begin DiskRet(Dl, 1); Exit; End;
            C := DkCyl[D] - 1;
            Set16(fCX, ((C And 255) Shl 8) Or ((C Shr 2) And $C0) Or DkSpt[D]);
            If IsFd(D) Then
            Begin
              SetHi(fDX, 1); SetLo(fDX, 1); Set16(fBX, FdType(D));
              If CdEmuOn And (CdEmu < 4) And (DkH[2] >= 0) Then SetLo(fDX, 2);
              Fr_[fES] := $F000; Set16(fDI, RomFdpt);
              Fr_[fSET] := Fr_[fSET] Or 1;
            End
            Else
            Begin
              SetHi(fDX, DkHeads[D] - 1); SetLo(fDX, Nh);
            End;
            SetLo(fAX, 0);
            DiskRet(Dl, 0);
          End;
    $10, $11, $0C, $17, $18 :
      Begin
        If D < 0 Then DiskRet(Dl, $80) Else DiskRet(Dl, 0);
        If (Ah = $18) And IsFd(D) Then
        Begin
          Fr_[fES] := $F000; Set16(fDI, RomFdpt);
          Fr_[fSET] := Fr_[fSET] Or 1;
        End;
      End;
    $15 : Begin
            If D < 0 Then
            Begin
              SetHi(fAX, 0); SetCF(Dl >= $80);
              Exit;
            End;
            If IsFd(D) Then SetHi(fAX, 2)
            Else If D = DkCd Then SetHi(fAX, 0)
            Else
            Begin
              SetHi(fAX, 3);
              Set16(fCX, DkSect[D] Shr 16); Set16(fDX, DkSect[D] And $FFFF);
            End;
            SetCF(False);
          End;
    $41 : If (D >= 0) And Not IsFd(D) And (GBX = $55AA) Then
          Begin
            Set16(fBX, $AA55); SetHi(fAX, $21); Set16(fCX, 1); SetCF(False);
          End
          Else DiskRet(Dl, 1);
    $42, $43, $44 :
      Begin
        If D < 0 Then Begin DiskRet(Dl, $80); Exit; End;
        A := SegLin(Fr_[fDSB], Fr_[fSI]);
        N := LW(A + 2);
        Lba := LL(A + 8);
        If Ah = $44 Then Begin DiskRet(Dl, 0); Exit; End;
        If D = DkCd Then
        Begin
          { secteurs de 2048 octets }
          If Ah = $43 Then Begin DiskRet(Dl, 3); Exit; End;
          Done := DiskXfer(D, Lba * 4, N * 4, SegLin(LW(A + 6) Shl 4, LW(A + 4)), False) Div 4;
        End
        Else Done := DiskXfer(D, Lba, N, SegLin(LW(A + 6) Shl 4, LW(A + 4)), Ah = $43);
        LSW(A + 2, Done);
        If Done = N Then DiskRet(Dl, 0) Else DiskRet(Dl, 4);
      End;
    $48 : Begin
            If (D < 0) Or IsFd(D) Then Begin DiskRet(Dl, 1); Exit; End;
            A := SegLin(Fr_[fDSB], Fr_[fSI]);
            If D = DkCd Then
            Begin
              LSW(A, 26); LSW(A + 2, $74);
              For C := 4 To 15 Do LSB(A + C, 0);
              LSW(A + 16, (DkSect[D] Div 4) And $FFFF); LSW(A + 18, (DkSect[D] Div 4) Shr 16);
              LSW(A + 20, 0); LSW(A + 22, 0); LSW(A + 24, 2048);
              DiskRet(Dl, 0);
              Exit;
            End;
            LSW(A, 26); LSW(A + 2, 2);
            LSW(A + 4, DkCyl[D]); LSW(A + 6, 0); LSW(A + 8, DkHeads[D]); LSW(A + 10, 0);
            LSW(A + 12, DkSpt[D]); LSW(A + 14, 0);
            LSW(A + 16, DkSect[D] And $FFFF); LSW(A + 18, DkSect[D] Shr 16); LSW(A + 20, 0); LSW(A + 22, 0);
            LSW(A + 24, 512);
            DiskRet(Dl, 0);
          End;
    $4B : Begin
            { El Torito : AL=00h fin de l'emulation, 01h etat (paquet de
              13h octets en DS:SI) }
            If Not CdOn Or (GAL > 1) Then Begin DiskRet(Dl, 1); Exit; End;
            A := SegLin(Fr_[fDSB], Fr_[fSI]);
            LSB(A, $13); LSB(A + 1, CdEmu);
            If CdEmu = 0 Then LSB(A + 2, $E0) Else If CdEmu < 4 Then LSB(A + 2, 0) Else LSB(A + 2, $80);
            LSB(A + 3, 0); LSW(A + 4, CdBootLba And $FFFF); LSW(A + 6, CdBootLba Shr 16);
            LSW(A + 8, 0); LSW(A + 10, 0); LSW(A + 12, CdLoadSeg); LSW(A + 14, CdBootCnt);
            If CdEmu > 0 Then
            Begin
              C := DkCyl[DkEmu] - 1;
              LSB(A + 16, C And 255); LSB(A + 17, ((C Shr 2) And $C0) Or DkSpt[DkEmu]); LSB(A + 18, DkHeads[DkEmu] - 1);
            End
            Else Begin LSB(A + 16, 0); LSB(A + 17, 0); LSB(A + 18, 0); End;
            If GAL = 0 Then CdEmuOn := False;
            DiskRet(Dl, 0);
          End;
  Else
    DiskRet(Dl, 1);
  End;
End;

{ ---- INT 15h ---- }

Procedure Int15;
Var Ah, A, Src, Dst, N, Ext, K : LongInt;
Begin
  Ah := GAH;
  Ext := GSize Div 1024 - 1024;
  If Ext < 0 Then Ext := 0;
  { 8086 (PC/XT) : ni memoire etendue, ni A20, ni copie en mode protege }
  If XCpu86 And ((Ah = $24) Or (Ah = $87) Or (Ah = $88) Or (Ah = $89) Or (Ah = $E8)) Then
  Begin
    SetHi(fAX, $86); SetCF(True);
    Exit;
  End;
  Case Ah Of
    $4F : Exit;
    $53 : Begin
            { APM 1.2 (gestion de l'alimentation), interface du mode reel :
              POWER ADV:OFF de MSDOS-0 (5301h, 530Eh, 5308h puis 5307h
              BX=0001h CX=0003h) eteint la machine }
            SetCF(False); SetHi(fAX, 0);
            Case GAL Of
              $00 : Begin Set16(fAX, $0102); Set16(fBX, $504D); Set16(fCX, 0); End;
              $01, $04, $06, $08, $09, $0D, $0F : ;
              $02, $03 : Begin SetHi(fAX, $86); SetCF(True); End;
              $05 : If (Fr_[fFL] And $200) <> 0 Then VmIdleWait := 1;
              $07 : Case GCX Of
                      2 : VmIdleWait := 1;
                      3 : If (GBX = 1) Or (GBX = $1FF) Or (GBX = 0) Then
                          Begin
                            VmMsg := Fr('L''invite a `eteint la machine (APM).');
                            VmPowerOff := 1;
                            VmReqStop := 1;
                          End;
                    End;
              $0A : Begin Set16(fBX, $01FF); Set16(fCX, $80FF); Set16(fDX, $FFFF); End;
              $0B : Begin SetHi(fAX, $80); SetCF(True); End;
              $0C : Set16(fCX, 0);
              $0E : Set16(fAX, $0102);
              $10 : Begin SetLo(fBX, 0); Set16(fCX, 0); End;
            Else
              Begin SetHi(fAX, $09); SetCF(True); End;
            End;
          End;
    $24 : Begin
            Case GAL Of
              0 : SetA20(0);
              1 : SetA20(1);
              2 : SetLo(fAX, A20);
              3 : Set16(fBX, 3);
            End;
            SetHi(fAX, 0); SetCF(False);
          End;
    $41, $85, $86, $90, $91 : Begin SetHi(fAX, 0); SetCF(False); End;
    $87 : Begin
            { copie : table de descripteurs en ES:SI }
            A := SegLin(Fr_[fESB], Fr_[fSI]);
            Src := LW(A + $12) Or (LB(A + $14) Shl 16) Or (LB(A + $17) Shl 24);
            Dst := LW(A + $1A) Or (LB(A + $1C) Shl 16) Or (LB(A + $1F) Shl 24);
            N := GCX * 2;
            For K := 0 To N - 1 Do SB(Dst + K, GB(Src + K));
            SetHi(fAX, 0); SetCF(False); SetZF(True);
          End;
    $88 : Begin Set16(fAX, MinI(Ext, $FC00)); SetCF(False); End;
    $C0 : Begin
            Fr_[fES] := $F000; Set16(fBX, RomCfg); Fr_[fSET] := Fr_[fSET] Or 1;
            SetHi(fAX, 0); SetCF(False);
          End;
    $E8 : If GAL = 1 Then
          Begin
            Set16(fAX, MinI(Ext, 15360)); Set16(fCX, MinI(Ext, 15360));
            If Ext > 15360 Then N := (Ext - 15360) Div 64 Else N := 0;
            Set16(fBX, N); Set16(fDX, N);
            SetCF(False);
          End
          Else If (GAL = $20) And (Fr_[fDX] = $534D4150) Then
          Begin
            A := SegLin(Fr_[fESB], Fr_[fDI]);
            K := Fr_[fBX];
            Case K Of
              0 : Begin Src := 0; N := $9FC00; Dst := 1; End;
              1 : Begin Src := $9FC00; N := $400; Dst := 2; End;
              2 : Begin Src := $F0000; N := $10000; Dst := 2; End;
            Else
              Src := $100000; N := GSize - $100000; Dst := 1;
            End;
            LSW(A, Src And $FFFF); LSW(A + 2, Src Shr 16); LSW(A + 4, 0); LSW(A + 6, 0);
            LSW(A + 8, N And $FFFF); LSW(A + 10, N Shr 16); LSW(A + 12, 0); LSW(A + 14, 0);
            LSW(A + 16, Dst); LSW(A + 18, 0);
            If K >= 3 Then Fr_[fBX] := 0 Else Fr_[fBX] := K + 1;
            Fr_[fAX] := $534D4150; Fr_[fCX] := 20;
            SetCF(False);
          End
          Else Begin SetHi(fAX, $86); SetCF(True); End;
  Else
    SetHi(fAX, $86); SetCF(True);
  End;
End;

{ ---- clavier : tampon 0040:001E (tete 1Ah, queue 1Ch) ---- }

Function KbufEmpty : Boolean;
Begin
  KbufEmpty := BdaW($1A) = BdaW($1C);
End;

Procedure KbufPut(W : LongInt);
Var T, N : LongInt;
Begin
  T := BdaW($1C);
  N := T + 2;
  If N >= BdaW($82) Then N := BdaW($80);
  If N = BdaW($1A) Then Exit;
  SW($400 + T, W);
  BdaSW($1C, N);
End;

Function KbufGet(Remove : Boolean) : LongInt;
Var H, N : LongInt;
Begin
  H := BdaW($1A);
  KbufGet := GW($400 + H);
  If Remove Then
  Begin
    N := H + 2;
    If N >= BdaW($82) Then N := BdaW($80);
    BdaSW($1A, N);
  End;
End;

Const
  KNorm : String[58] = #0#27'1234567890-='#8#9'qwertyuiop[]'#13#0'asdfghjkl;''`'#0'\zxcvbnm,./'#0'*'#0' ';
  KShift : String[58] = #0#27'!@#$%^&*()_+'#8#0'QWERTYUIOP{}'#13#0'ASDFGHJKL:"~'#0'|ZXCVBNM<>?'#0'*'#0' ';
  KPadN : String[13] = '789-456+1230.';

{ traduction d'un code de balayage (INT 09h du BIOS) }
Procedure KbdService(Sc : LongInt);
Var F, Brk, Mk, Ch, W, Ext : LongInt;
Begin
  F := BdaB($17);
  Ext := BdaB($96) And 2;
  If Sc = $E0 Then
  Begin
    BdaSB($96, BdaB($96) Or 2);
    Exit;
  End;
  BdaSB($96, BdaB($96) And Not 2);
  Brk := Sc And $80; Mk := Sc And $7F;
  Case Mk Of
    $2A : Begin If Brk = 0 Then F := F Or 2 Else F := F And Not 2; BdaSB($17, F); Exit; End;
    $36 : Begin If Brk = 0 Then F := F Or 1 Else F := F And Not 1; BdaSB($17, F); Exit; End;
    $1D : Begin If Brk = 0 Then F := F Or 4 Else F := F And Not 4; BdaSB($17, F); Exit; End;
    $38 : Begin If Brk = 0 Then F := F Or 8 Else F := F And Not 8; BdaSB($17, F); Exit; End;
    $3A : Begin If Brk = 0 Then F := F Xor $40; BdaSB($17, F); Exit; End;
    $45 : Begin If Brk = 0 Then F := F Xor $20; BdaSB($17, F); Exit; End;
    $46 : Begin If Brk = 0 Then F := F Xor $10; BdaSB($17, F); Exit; End;
  End;
  If Brk <> 0 Then Exit;
  { Ctrl+Alt+Suppr }
  If (Mk = $53) And ((F And $0C) = $0C) Then
  Begin
    SW($472, $1234);
    VmReqReset := 1;
    Exit;
  End;
  If Mk = $52 Then F := F Xor $80;
  BdaSB($17, F);
  Ch := 0;
  If (Mk >= $3B) And (Mk <= $44) Then
  Begin
    { F1..F10 }
    If (F And 8) <> 0 Then W := (Mk + $2D) Shl 8
    Else If (F And 4) <> 0 Then W := (Mk + $23) Shl 8
    Else If (F And 3) <> 0 Then W := (Mk + $19) Shl 8
    Else W := Mk Shl 8;
    KbufPut(W);
    Exit;
  End;
  If (Mk = $57) Or (Mk = $58) Then
  Begin
    If (F And 3) <> 0 Then W := (Mk + $30) Shl 8 Else W := (Mk + $2E) Shl 8;
    KbufPut(W);
    Exit;
  End;
  If (Mk >= $47) And (Mk <= $53) Then
  Begin
    { pave numerique ou touches grises (E0) }
    If (Ext = 0) And ((((F And $20) <> 0) Xor ((F And 3) <> 0))) Then
      KbufPut((Mk Shl 8) Or Ord(KPadN[Mk - $46]))
    Else If (Mk = $4A) Or (Mk = $4E) Then KbufPut((Mk Shl 8) Or Ord(KPadN[Mk - $46]))
    Else If (F And 4) <> 0 Then
    Begin
      Case Mk Of
        $47 : W := $77; $48 : W := $8D; $49 : W := $84; $4B : W := $73; $4D : W := $74;
        $4F : W := $75; $50 : W := $91; $51 : W := $76; $52 : W := $92; $53 : W := $93;
      Else
        W := Mk;
      End;
      KbufPut(W Shl 8);
    End
    Else If Ext <> 0 Then KbufPut((Mk Shl 8) Or $E0)
    Else KbufPut(Mk Shl 8);
    Exit;
  End;
  If (Mk = $1C) And (Ext <> 0) Then Begin KbufPut($E00D); Exit; End;
  If (Mk = $35) And (Ext <> 0) Then Begin KbufPut($E02F); Exit; End;
  If Mk > $39 Then Exit;
  If (F And 3) <> 0 Then Ch := Ord(KShift[Mk + 1]) Else Ch := Ord(KNorm[Mk + 1]);
  If ((F And $40) <> 0) And (UpCase(Chr(Ch)) >= 'A') And (UpCase(Chr(Ch)) <= 'Z') Then
  Begin
    If (Ch >= 97) Then Ch := Ch - 32 Else Ch := Ch + 32;
  End;
  If (F And 8) <> 0 Then
  Begin
    If (Mk >= 2) And (Mk <= $0D) Then KbufPut((Mk + $76) Shl 8)
    Else KbufPut(Mk Shl 8);
    Exit;
  End;
  If (F And 4) <> 0 Then
  Begin
    If (UpCase(Chr(Ch)) >= 'A') And (UpCase(Chr(Ch)) <= 'Z') Then Ch := Ord(UpCase(Chr(Ch))) - 64
    Else
      Case Mk Of
        $1A : Ch := $1B; $1B : Ch := $1D; $2B : Ch := $1C; $0C : Ch := $1F; $0E : Ch := $7F; $1C : Ch := $0A;
        $03 : Ch := 0;
      Else
        Exit;
      End;
  End;
  KbufPut((Mk Shl 8) Or Ch);
End;

{ INT 16h ; rend False si l'invite doit attendre une touche }
Function Int16 : Boolean;
Var Ah, W : LongInt;
Begin
  Int16 := True;
  Ah := GAH;
  Case Ah Of
    $00, $10 : Begin
                 If KbufEmpty Then
                 Begin
                   Int16 := False;
                   Exit;
                 End;
                 W := KbufGet(True);
                 If (Ah = 0) And ((W And 255) = $E0) Then W := W And $FF00;
                 Set16(fAX, W);
               End;
    $01, $11 : Begin
                 If KbufEmpty Then SetZF(True)
                 Else
                 Begin
                   W := KbufGet(False);
                   If (Ah = 1) And ((W And 255) = $E0) Then W := W And $FF00;
                   Set16(fAX, W);
                   SetZF(False);
                 End;
               End;
    $02 : SetLo(fAX, BdaB($17));
    $12 : Set16(fAX, BdaB($17) Or (BdaB($18) Shl 8));
    $05 : Begin KbufPut(GCX); SetLo(fAX, 0); End;
    $03, $04 : ;
    $09 : SetLo(fAX, $20);
    $0A : Set16(fBX, $41AB);
  End;
End;

Procedure Int1A;
Var Dt : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@Dt));
  Case GAH Of
    0 : Begin
          Set16(fCX, BdaW($6E)); Set16(fDX, BdaW($6C));
          SetLo(fAX, BdaB($70)); BdaSB($70, 0);
        End;
    1 : Begin BdaSW($6E, GCX); BdaSW($6C, GDX); End;
    2 : Begin
          SetHi(fCX, Bcd(Dt[0])); SetLo(fCX, Bcd(Dt[1])); SetHi(fDX, Bcd(Dt[2])); SetLo(fDX, 0);
          SetCF(False);
        End;
    4 : Begin
          SetHi(fCX, Bcd((Dt[6] Or (Dt[7] Shl 8)) Div 100)); SetLo(fCX, Bcd((Dt[6] Or (Dt[7] Shl 8)) Mod 100));
          SetHi(fDX, Bcd(Dt[5])); SetLo(fDX, Bcd(Dt[4]));
          SetCF(False);
        End;
    3, 5, 6, 7 : SetCF(False);
  Else
    SetCF(True);
  End;
End;

Procedure Message(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do Tty(Ord(S[K]), 7);
  Tty(13, 7); Tty(10, 7);
End;

{ amorcage : disquette (si demandee) puis disque dur }
{ amorcage par le CD-ROM (El Torito) : sans emulation, CdBootCnt
  secteurs de 512 octets en CdLoadSeg:0000 (DL = E0h) ; avec emulation,
  secteur 0 de l'image en 0000:7C00 (DL = 00h ou 80h) }
Function CdBoot : Boolean;
Var K : LongInt;
Begin
  CdBoot := False;
  If Not CdOn Then Exit;
  If CdEmu = 0 Then
  Begin
    For K := 0 To CdBootCnt - 1 Do
    Begin
      If Not DkReadSec(DkCd, CdBootLba * 4 + K, LongInt(@SecBuf)) Then Exit;
      CopyB(LongInt(@SecBuf), GMem + CdLoadSeg * 16 + K * 512, 512);
    End;
    BootDrive := $E0;
    Fr_[fCS] := CdLoadSeg; Fr_[fIP] := 0;
  End
  Else
  Begin
    If Not DkReadSec(DkEmu, 0, LongInt(@SecBuf)) Then Exit;
    CopyB(LongInt(@SecBuf), GMem + $7C00, 512);
    CdEmuOn := True;
    If CdEmu < 4 Then
    Begin
      BootDrive := 0;
      BdaSW($10, BdaW($10) Or 1);
      If DkH[2] >= 0 Then BdaSW($10, (BdaW($10) And Not $C0) Or $40);
    End
    Else
    Begin
      BootDrive := $80;
      BdaSB($75, BdaB($75) + 1);
    End;
    Fr_[fCS] := 0; Fr_[fIP] := $7C00;
  End;
  Fr_[fDX] := BootDrive;
  Fr_[fSS] := 0; Fr_[fSP] := $7C00;
  Fr_[fDS] := 0; Fr_[fES] := 0; Fr_[fFS] := 0; Fr_[fGS] := 0;
  Fr_[fFL] := $202;
  Fr_[fSET] := Fr_[fSET] Or 1;
  CdBoot := True;
End;

Function Boot : Boolean;
Var D, K : LongInt; Order : Array[0..1] Of LongInt;
Begin
  Boot := False;
  CdEmuOn := False;
  If (CurVm >= 0) And (Vms[CurVm].BootCd <> 0) And CdOn Then
    If CdBoot Then
    Begin
      Boot := True;
      Exit;
    End;
  If (CurVm >= 0) And (Vms[CurVm].BootFd <> 0) Then
  Begin
    Order[0] := 2; Order[1] := 0;
  End
  Else
  Begin
    Order[0] := 0; Order[1] := 2;
  End;
  For K := 0 To 1 Do
  Begin
    D := Order[K];
    If DkH[D] >= 0 Then
      If DkReadSec(D, 0, LongInt(@SecBuf)) Then
        If (SecBuf[510] = $55) And (SecBuf[511] = $AA) Then
        Begin
          CopyB(LongInt(@SecBuf), GMem + $7C00, 512);
          If D = 2 Then BootDrive := 0 Else BootDrive := $80;
          Fr_[fDX] := BootDrive;
          Fr_[fCS] := 0; Fr_[fIP] := $7C00; Fr_[fSS] := 0; Fr_[fSP] := $7C00;
          Fr_[fDS] := 0; Fr_[fES] := 0; Fr_[fFS] := 0; Fr_[fGS] := 0;
          Fr_[fFL] := $202;
          Fr_[fSET] := Fr_[fSET] Or 1;
          Boot := True;
          Exit;
        End;
  End;
  { CD-ROM en dernier recours }
  If CdOn And CdBoot Then Boot := True;
End;

{ POST : vecteurs, donnees du BIOS, ROM, peripheriques, amorcage }
Procedure Post;
Var K, Dt0, Ms : LongInt; Dt : Array[0..15] Of Byte;
Begin
  For K := 0 To $4FF Do SB(K, 0);
  { ROM : talons, code, tables, polices }
  For K := $F0000 To $FFFFF Do SB(K, 0);
  For K := 0 To 255 Do
  Begin
    SB($F0000 + RomStub + K * 8, $FB);
    SB($F0000 + RomStub + K * 8 + 1, $E6); SB($F0000 + RomStub + K * 8 + 2, $EE);
    SB($F0000 + RomStub + K * 8 + 3, $CA); SB($F0000 + RomStub + K * 8 + 4, 2); SB($F0000 + RomStub + K * 8 + 5, 0);
  End;
  RomHex($F0000 + RomInt08, BiosHex);
  SB($F0000 + RomIret, $CF);
  { F000:FFF0 : JMP F000:E05E ; date ; modele (AT) }
  SB($FFFF0, $EA); SW($FFFF1, RomPost); SW($FFFF3, $F000);
  RomHex($FFFF5, '31312F32322F3236');
  SB($FFFFE, $FC);
  If XCpu86 Then SB($FFFFE, $FE);
  { F000:FF00 : HLT du retour force (mode V86 du noyau) }
  SB($FFF00, $F4);
  { configuration (INT 15h C0h) }
  RomHex($F0000 + RomCfg, '0800FC010070000000');
  { 8086 : modele du PC/XT (FEh), sans second PIC ni horloge }
  If XCpu86 Then RomHex($F0000 + RomCfg, '0800FE000000000000');
  { disquette 1,44 Mo (INT 1Eh) }
  RomHex($F0000 + RomFdpt, 'AF02250212221BFF6CF60F08');
  CopyB(LongInt(@Font8), GMem + $F0000 + RomF8, 1024);
  CopyB(LongInt(@Font8), GMem + $F0000 + RomF8A, 2048);
  CopyB(LongInt(@Font16), GMem + $F0000 + RomF16, 4096);
  For K := 0 To 255 * 14 + 13 Do
    SB($F0000 + RomF14 + K, Font16[(K Div 14) * 16 + ((K Mod 14) * 16 + 7) Div 14]);
  { vecteurs }
  For K := 0 To 255 Do SetVec(K, $F000, RomIret);
  For K := $10 To $1A Do SetVec(K, $F000, RomStub + K * 8);
  SetVec($08, $F000, RomInt08);
  SetVec($09, $F000, RomInt09);
  For K := $0A To $0F Do SetVec(K, $F000, RomIrqM);
  For K := $70 To $77 Do SetVec(K, $F000, RomIrqS);
  SetVec($1C, $F000, RomIret);
  SetVec($1D, $F000, RomVpt);
  SetVec($1E, $F000, RomFdpt);
  SetVec($1F, $F000, RomF8A + 1024);
  SetVec($43, $F000, RomF8A);
  SetVec($41, $F000, RomHdpt);
  SetVec($46, $F000, RomHdpt);
  SetVec($40, $F000, RomStub + $13 * 8);
  { table du disque 0 (INT 41h) }
  If DkH[0] >= 0 Then
  Begin
    SW($F0000 + RomHdpt, DkCyl[0]); SB($F0000 + RomHdpt + 2, DkHeads[0]);
    SB($F0000 + RomHdpt + 14, DkSpt[0]);
  End;
  { donnees du BIOS }
  K := $22 Or $20;
  If DkH[2] >= 0 Then K := K Or 1;
  BdaSW($10, K);
  BdaSW($13, 640);
  BdaSW($1A, $1E); BdaSW($1C, $1E); BdaSW($80, $1E); BdaSW($82, $3E);
  BdaSB($17, 0); BdaSB($96, $10);
  K := 0;
  If DkH[0] >= 0 Then Inc(K);
  If DkH[1] >= 0 Then Inc(K);
  BdaSB($75, K);
  BdaSW($63, $3D4); BdaSB($65, $29); BdaSB($66, $30);
  BdaSB($87, $60); BdaSB($88, $09); BdaSB($89, $11); BdaSB($8A, $0B);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Dt0 := Dt[0] * 3600 + Dt[1] * 60 + Dt[2];
  Ms := (Dt0 Div 10) * 182 + ((Dt0 Mod 10) * 182) Div 10;
  BdaSW($6C, Ms And $FFFF); BdaSW($6E, Ms Shr 16);
  { peripheriques }
  PicImr[0] := $B8; PicImr[1] := $8F; PicIrr[0] := 0; PicIrr[1] := 0; PicIsr[0] := 0; PicIsr[1] := 0;
  PicBase[0] := 8; PicBase[1] := $70; PicIcw[0] := 0; PicIcw[1] := 0; PicRead[0] := 0; PicRead[1] := 0;
  For K := 0 To 2 Do
  Begin
    PitReload[K] := 65536; PitAcc[K] := 3; PitMode[K] := 3; PitFlip[K] := 0; PitLatched[K] := 0; PitT0[K] := 0;
  End;
  PitStartMs := NowMs; PitTicksDone := 0; Port61 := 0;
  KbStat := $10; KbCmdByte := $45; KbCmd := 0; KbDevCmd := 0; KbRN := 0; KbQH := 0; KbQT := 0;
  A20 := 0; SetA20(1);
  IdeInit;
  Port92 := 0; FontLoad := 0; CmIdx := 0; AcFlip := 0;
  CmosInit;
  IrqWant := -1; IrqWantN := -1;
  SetMode(3);
  Message(Fr('OS2-Zero `Emulateur PC - BIOS 1.0'));
  If XCpu86 Then Message(Fr('Processeur : Intel 8086 et 8087 (`emul`es en Pascal), 640 Ko'))
  Else If XCpu386 Then Message(Fr('Processeur : Intel 80386 et 80387 (`emul`es en Pascal), ') + IStr(GSize Div 1024) + ' Ko')
  Else Message(Fr('Processeur : Intel Pentium Pro (`emul`e en Pascal), ') + IStr(GSize Div 1024) + ' Ko');
  Message('');
  Fr_[fSET] := Fr_[fSET] Or 5;
  If Not Boot Then
  Begin
    Message(Fr('Aucun disque amor`cable : ins`erez une disquette, un CD-ROM ou ajoutez un disque dur.'));
    Fr_[fCS] := $F000; Fr_[fIP] := $FFF0; Fr_[fFL] := 2; Fr_[fSET] := Fr_[fSET] Or 1;
    VmHalted := 1;
  End;
End;

{ ==================================================================== }
{ Execution de l'invite                                                 }
{ ==================================================================== }

Var
  TraceOn : LongInt;
  SvcCnt : Array[0..255] Of LongInt;
  PortCnt : Array[0..1023] Of LongInt;
  VmExits, VmIoExits, VmHltExits, VmIrqs, VmSvc, VmStart, VmLastErr : LongInt;
  VmFailMsg : String;

Function MethodName(M : LongInt) : String;
Begin
  Case M Of
    VXM_SVM : MethodName := 'AMD-V (SVM)';
    VXM_VMX : MethodName := 'Intel VT-x (VMX)';
    VXM_V86 : MethodName := 'Mode virtuel 8086';
    VXM_EMU : If XCpu86 Then MethodName := 'Emulateur 8086'
              Else If XCpu386 Then MethodName := 'Emulateur 80386'
              Else MethodName := 'Emulateur Pentium Pro';
  Else
    MethodName := 'aucune';
  End;
End;

{ service d'un talon du BIOS (OUT 0EEh) : vecteur d'apres l'adresse }
Procedure Service(Next : LongInt);
Var N : LongInt;
Begin
  Inc(VmSvc);
  N := (Next - 3 - RomStub) Div 8;
  If (N >= 0) And (N < 256) Then Inc(SvcCnt[N]);
  Case N Of
    $10 : Int10;
    $11 : Set16(fAX, BdaW($10));
    $12 : Set16(fAX, BdaW($13));
    $13 : Int13;
    $14 : SetHi(fAX, $80);
    $15 : Int15;
    $16 : If Not Int16 Then
          Begin
            { pas de touche : l'invite reprend au debut du talon (STI)
              et la machine attend la prochaine interruption }
            Fr_[fIP] := Next - 3;
            VmIdleWait := 1;
            Exit;
          End;
    $17 : SetHi(fAX, $30);
    $18 : Begin
            Message(Fr('Aucun syst`eme d''exploitation : la machine est arr`et`ee.'));
            VmHalted := 1;
          End;
    $19 : Begin VmReqReset := 1; Exit; End;
    $1A : Int1A;
  End;
  Fr_[fIP] := Next;
End;

{ sortie d'E/S (EXITINFO1 de SVM : bit 0 lecture, 2 chaine, 3 REP,
  4/5/6 taille, 16-31 port) }
Procedure IoExit;
Var I1, P, Sz, V, N, K, Lin, Step : LongInt; InDir, Str_, Rep, A32 : Boolean;
Begin
  Inc(VmIoExits);
  I1 := Fr_[fINFO1];
  P := (I1 Shr 16) And $FFFF;
  InDir := (I1 And 1) <> 0; Str_ := (I1 And 4) <> 0; Rep := (I1 And 8) <> 0;
  If (I1 And 16) <> 0 Then Sz := 1 Else If (I1 And 32) <> 0 Then Sz := 2 Else Sz := 4;
  Inc(PortCnt[P And 1023]);
  If Str_ Then
  Begin
    { INS / OUTS : adresses de 16 bits (SI, DI, CX) ou de 32 bits (ESI,
      EDI, ECX : bit 8 des informations de la sortie, invite en mode
      protege 32 bits comme le pilote ATAPI d'OS2-Zero) }
    A32 := (I1 And $100) <> 0;
    If Rep Then
    Begin
      If A32 Then N := Fr_[fCX] Else N := GCX;
    End
    Else N := 1;
    If (Fr_[fFL] And $400) <> 0 Then Step := -Sz Else Step := Sz;
    For K := 1 To N Do
    Begin
      If InDir Then
      Begin
        Lin := SegLin(Fr_[fESB], Fr_[fDI]);
        If A32 Then Lin := Fr_[fESB] + Fr_[fDI];
        V := IoIn(P, Sz);
        If Sz = 1 Then LSB(Lin, V) Else If Sz = 2 Then LSW(Lin, V)
        Else Begin LSW(Lin, V); LSW(Lin + 2, V Shr 16); End;
        If A32 Then Fr_[fDI] := Fr_[fDI] + Step Else Set16(fDI, Fr_[fDI] + Step);
      End
      Else
      Begin
        Lin := SegLin(Fr_[fDSB], Fr_[fSI]);
        If A32 Then Lin := Fr_[fDSB] + Fr_[fSI];
        If Sz = 1 Then V := LB(Lin) Else If Sz = 2 Then V := LW(Lin) Else V := LL(Lin);
        IoOut(P, Sz, V);
        If A32 Then Fr_[fSI] := Fr_[fSI] + Step Else Set16(fSI, Fr_[fSI] + Step);
      End;
    End;
    If Rep Then
    Begin
      If A32 Then Fr_[fCX] := 0 Else Set16(fCX, 0);
    End;
    Fr_[fIP] := Fr_[fNEXT];
    Exit;
  End;
  If InDir Then
  Begin
    V := IoIn(P, Sz);
    If Sz = 1 Then SetLo(fAX, V) Else If Sz = 2 Then Set16(fAX, V) Else Fr_[fAX] := V;
    Fr_[fIP] := Fr_[fNEXT];
    Exit;
  End;
  V := Fr_[fAX];
  If Sz = 1 Then V := V And 255 Else If Sz = 2 Then V := V And $FFFF;
  Case P Of
    $EE : Begin Service(Fr_[fNEXT]); Exit; End;
    $EF : Begin KbdService(V And 255); Fr_[fIP] := Fr_[fNEXT]; Exit; End;
    $ED : Begin
            Fr_[fIP] := Fr_[fNEXT];
            Post;
            Exit;
          End;
  End;
  IoOut(P, Sz, V);
  Fr_[fIP] := Fr_[fNEXT];
End;

{ remise a zero (Ctrl+Alt+Suppr, triple faute, 8042 FEh) }
Procedure VmReset;
Var K : LongInt;
Begin
  For K := 0 To 39 Do Fr_[K] := 0;
  Fr_[fIRQ] := -1;
  Fr_[fSET] := 5;
  VmHalted := 0; VmIdleWait := 0; VmReqReset := 0;
  Post;
  PlSync;
End;

{ codes de touche de l'hote -> file du 8042 }
Procedure SendCad;
Begin
  KbKey($1D); KbKey($38); KbKey($E0); KbKey($53);
  KbKey($E0); KbKey($D3); KbKey($B8); KbKey($9D);
End;

Function ScanFromChar(Ch : LongInt; Var Shift : Boolean) : LongInt;
Var K : LongInt;
Begin
  ScanFromChar := 0; Shift := False;
  For K := 2 To 58 Do
  Begin
    If Ord(KNorm[K]) = Ch Then Begin ScanFromChar := K - 1; Exit; End;
    If Ord(KShift[K]) = Ch Then Begin ScanFromChar := K - 1; Shift := True; Exit; End;
  End;
End;

{ texte tape au clavier de l'invite (| : Entree, # : F5) }
Procedure TypeText(S : String);
Var K, Sc : LongInt; Sh : Boolean;
Begin
  For K := 1 To Length(S) Do
  Begin
    If (S[K] = '|') Or (S[K] = '^') Then Begin KbKey($1C); KbKey($9C); End
    Else If S[K] = '#' Then Begin KbKey($3F); KbKey($BF); End
    Else
    Begin
      Sc := ScanFromChar(Ord(S[K]), Sh);
      If Sc <> 0 Then
      Begin
        If Sh Then KbKey($2A);
        KbKey(Sc); KbKey(Sc Or $80);
        If Sh Then KbKey($AA);
      End;
    End;
  End;
End;

{ une tranche : interruptions, execution jusqu'a la sortie suivante }
{ fenetre VGA de l'invite : absente (KrnVirt 7) tant que le mode est
  planaire, chaque acces y sort et l'instruction est emulee (MmioEmu) }
Var
  PlTrap : Boolean;

Procedure PlSync;
Var T : Boolean;
Begin
  T := PlActive;
  If T <> PlTrap Then
  Begin
    PlTrap := T;
    If T Then Dummy := KrnVirt(7, 1, 0) Else Dummy := KrnVirt(7, 0, 0);
  End;
End;

{ ==================================================================== }
{ Crochets de l'emulateur x86 : ports d'E/S et fenetre VGA planaire     }
{ ==================================================================== }
{ (venus de la Virtualisation de Pasdows95) Les ports du BIOS (EDh
  POST, EEh services, EFh clavier) sortent vers VmStep comme sous
  Virtualisation (cadre complet, IoExit) ; les autres sont servis
  directement par IoIn / IoOut, sans quitter l'emulateur. }

Function XHostIn(Port, Sz : LongInt) : LongInt;
Begin
  Inc(PortCnt[Port And 1023]);
  XHostIn := IoIn(Port, Sz);
End;

Procedure XHostOut(Port, Sz, V : LongInt);
Begin
  Inc(PortCnt[Port And 1023]);
  If Sz = 1 Then V := V And $FF Else If Sz = 2 Then V := V And $FFFF;
  IoOut(Port, Sz, V);
  { PIC reprogramme (ICW, masque, fin d'interruption) : l'interruption en
    attente, dont le vecteur a ete calcule avant la tranche, est reprise
    au prochain pas avec l'etat a jour (un 8259A donne le vecteur au cycle
    INTA) ; sinon un noyau qui deplace la base du PIC (08h -> 20h) puis
    fait STI recevrait l'IRQ 0 sur le vecteur 8 (double faute) }
  If ((Port And $FFFE) = $20) Or ((Port And $FFFE) = $A0) Then
    If IrqWant >= 0 Then
    Begin
      IrqWant := -1; IrqWantN := -1;
      XIrqCancel := True;
    End;
  { registres du VGA : mode planaire active ou non (fenetre A0000h) }
  If (Port >= $3C0) And (Port <= $3DF) Then PlSync;
End;

Function XHostIoExit(Port : LongInt) : Boolean;
Begin
  XHostIoExit := (Port = $EE) Or (Port = $EF) Or (Port = $ED);
End;

Function XHostVgaRd(A : LongInt) : LongInt;
Begin
  Inc(MmioCnt);
  If PlActive Then XHostVgaRd := PlRead(A - $A0000)
  Else If (GcReg[4] And 3) = 2 Then XHostVgaRd := VgaFont[(A - $A0000) And 8191]
  Else XHostVgaRd := 0;
End;

Procedure XHostVgaWr(A, V : LongInt);
Begin
  Inc(MmioCnt);
  If PlActive Then PlWrite(A - $A0000, V)
  Else If (SqReg[2] And 4) <> 0 Then VgaFont[(A - $A0000) And 8191] := V And $FF;
End;

{ sortie due a un acces a A0000h-AFFFFh (defaut de page en V86, NPF des
  tables imbriquees) : vrai si traitee }
Function VgaFault(R : LongInt) : Boolean;
Var A, K : LongInt; S : String;
Begin
  VgaFault := False;
  A := -1;
  If R = VXE_NPF Then A := Fr_[fINFO2]
  Else If (R = VXE_EXC) And (VmMethod = VXM_V86) And (Fr_[fINFO1] = 14) Then A := Fr_[fINFO2];
  If (A < $A0000) Or (A >= $B0000) Then Exit;
  VgaFault := True;
  If Not PlActive Then
  Begin
    { fenetre restee absente : la remettre et reprendre l'instruction }
    PlTrap := True;
    PlSync;
    Exit;
  End;
  MmioDef32 := (VmMethod <> VXM_V86) And ((Fr_[fCR0] And 1) <> 0) And ((Fr_[fFL] And $20000) = 0) And
               ((Fr_[fCSA] And 1) <> 0);
  If MmioEmu Then Exit;
  S := '';
  For K := 0 To 7 Do S := S + ' ' + Hex(LB(Fr_[fCSB] + Fr_[fIP] + K), 2);
  VmFailMsg := Fr('Instruction VGA non `emul`ee en ') + Hex(Fr_[fCS], 4) + ':' + Hex(Fr_[fIP], 8) + ' :' + S;
  VmHalted := 1;
  VmMsg := VmFailMsg;
End;

{ support change par le menu Peripheriques (dans la tache de la machine,
  entre deux sorties) }
Procedure MedChange;
Var R : LongInt;
Begin
  R := MedReq;
  MedReq := 0;
  Case R Of
    1 : Begin
          If CdOpen(MedPath) Then VmMsg := Fr('CD-ROM ins`er`e : ') + NameOf(MedPath)
          Else VmMsg := Fr('CD-ROM : ') + DkErr;
          IdeUA := 1;
        End;
    2 : Begin
          DkClose(DkCd);
          IdeUA := 1;
          VmMsg := Fr('CD-ROM `eject`e.');
        End;
    3 : Begin
          If DkOpen(2, MedPath) Then VmMsg := Fr('Disquette ins`er`ee : ') + NameOf(MedPath)
          Else VmMsg := Fr('Disquette : ') + DkErr;
          FdChanged := 1;
          BdaSW($10, BdaW($10) Or 1);
        End;
    4 : Begin
          DkClose(2);
          FdChanged := 1;
          VmMsg := Fr('Disquette `eject`ee.');
        End;
  End;
  MedMsgUntil := NowMs + 5000;
End;

Procedure VmStep;
Var R, N, V, IrqN : LongInt;
Begin
  If MedReq <> 0 Then MedChange;
  If VmReqReset <> 0 Then VmReset;
  If VmReqCad <> 0 Then
  Begin
    VmReqCad := 0;
    SendCad;
  End;
  { minuterie et clavier }
  N := PitDue;
  If N > 0 Then
  Begin
    PitTicksDone := PitTicksDone + 1;
    Irq(0);
  End;
  KbFill;
  { interruption a livrer }
  If IrqWant < 0 Then
  Begin
    V := PicVector(IrqN);
    If V >= 0 Then
    Begin
      IrqWant := V; IrqWantN := IrqN;
      Fr_[fIRQ] := V;
    End;
  End;
  If (VmHalted <> 0) Or ((VmIdleWait <> 0) And (IrqWant < 0)) Then
  Begin
    Dummy := DosSleep(5);
    Exit;
  End;
  VmIdleWait := 0;
  If TraceOn <> 0 Then
    Log('> ' + Hex(Fr_[fCS], 4) + ':' + Hex(Fr_[fIP], 4) + ' ' + Hex(Fr_[fSS], 4) + ':' + Hex(Fr_[fSP], 4) + ' ' +
        Hex(Fr_[fFL], 5) + ' i' + IStr(Fr_[fIRQ]));
  R := KrnVirt(VX_RUN, LongInt(@Fr_), 0);
  Inc(VmExits);
  If TraceOn <> 0 Then
    Log('< ' + IStr(R) + ' ' + Hex(Fr_[fCS], 4) + ':' + Hex(Fr_[fIP], 4) + ' ' + Hex(Fr_[fSS], 4) + ':' +
        Hex(Fr_[fSP], 4) + ' ' + Hex(Fr_[fFL], 5) + ' ' + Hex(Fr_[fINFO1], 8) + ' i' + IStr(Fr_[fIRQ]));
  If (IrqWant >= 0) And (Fr_[fIRQ] < 0) Then
  Begin
    PicAck(IrqWantN);
    Inc(VmIrqs);
    IrqWant := -1; IrqWantN := -1;
  End;
  Case R Of
    VXE_IO : Begin
               IoExit;
               PlSync;
             End;
    VXE_HLT : Begin
                Inc(VmHltExits);
                Fr_[fIP] := Fr_[fNEXT];
                If (Fr_[fFL] And $200) = 0 Then
                Begin
                  VmHalted := 1;
                  VmMsg := Fr('L''invite est arr`et`ee (HLT, interruptions masqu`ees).');
                End
                Else If IrqWant < 0 Then VmIdleWait := 1;
              End;
    VXE_INTR : ;
    VXE_SHUT : Begin
                 VmMsg := Fr('Triple faute de l''invite : remise `a z`ero.');
                 VmReqReset := 1;
               End;
  Else
    If VgaFault(R) Then
    Begin
      PlSync;
      Exit;
    End;
    VmLastErr := R;
    VmFailMsg := Fr('Sortie de l''invite non prise en charge (code ') + IStr(R) + ', ' + Hex(Fr_[fRAW], 8) +
                 ', info ' + Hex(Fr_[fINFO1], 8) + ' ' + Hex(Fr_[fINFO2], 8) + ') ' + Hex(Fr_[fCS], 4) + ':' +
                 Hex(Fr_[fIP], 8);
    VmHalted := 1;
    VmMsg := VmFailMsg;
  End;
End;

{ polices de l'hote : 8 x 16 du VGA, 8 x 8 derivee }
Procedure LoadFonts;
Var P, K, R : LongInt; Inf : Array[0..15] Of Byte;
Begin
  For K := 0 To 4095 Do Font16[K] := 0;
  If KrnVirt(VX_FONT, LongInt(@Font16), 0) = 0 Then
  Begin
    For K := 0 To 15 Do Inf[K] := 0;
    WrW(LongInt(@Inf), 14); WrW(LongInt(@Inf) + 2, 1);
    If VioGetFont(LongInt(@Inf), 0) = 0 Then
    Begin
      P := RdL(LongInt(@Inf) + 8);
      If P <> 0 Then For K := 0 To 4095 Do Font16[K] := RdB(P + K);
    End;
  End;
  For K := 0 To 255 Do
    For R := 0 To 7 Do Font8[K * 8 + R] := Font16[K * 16 + R * 2] Or Font16[K * 16 + R * 2 + 1];
End;

{ ouvrir les disques et creer la machine du noyau }
Function VmOpen(I : LongInt; Var Err : String) : Boolean;
Var K : LongInt;
Begin
  VmOpen := False;
  Err := '';
  DkCloseAll;
  CurVm := I;
  If Vms[I].Hd0 <> '' Then
    If Not DkOpen(0, Vms[I].Hd0) Then
    Begin
      Err := DkErr;
      Exit;
    End;
  If Vms[I].Hd1 <> '' Then If DkOpen(1, Vms[I].Hd1) Then ;
  If Vms[I].Fd <> '' Then If DkOpen(2, Vms[I].Fd) Then ;
  If Vms[I].Cd <> '' Then
    If Not CdOpen(Vms[I].Cd) Then
    Begin
      Err := Fr('CD-ROM : ') + DkErr;
      DkCloseAll;
      Exit;
    End;
  { processeur emule ; le 8086 n'a que 1 Mo (adresses repliees a 1 Mo :
    le bloc de 1 Mo + 64 Ko est garde pour les acces au-dela de FFFFFh
    du BIOS de l'hote) }
  XSetCpu(Vms[I].Cpu);
  GSize := Vms[I].MemMb * 1024 * 1024;
  If XCpu86 Then GSize := $110000;
  If GSize < $110000 Then GSize := $110000;
  GMem := KrnVirt(VX_CREATE, GSize, 0);
  If GMem = 0 Then
  Begin
    Err := Fr('M`emoire insuffisante pour la machine (') + IStr(GSize Div 1048576) + ' Mo).';
    DkCloseAll;
    Exit;
  End;
  Dummy := KrnVirt(VX_INFO, LongInt(@Info), 0);
  VmMethod := Info[12];
  Dummy := KrnVirt(VX_CLEAR, 0, 0);
  VmExits := 0; VmIoExits := 0; VmHltExits := 0; VmIrqs := 0; VmSvc := 0; VmLastErr := 0;
  VmStart := NowMs;
  DbgLine := ''; DbgOut := ''; VmMsg := '';
  PlTrap := False;
  For K := 0 To 39 Do Fr_[K] := 0;
  Fr_[fIRQ] := -1;
  VmReqReset := 0; VmReqStop := 0; VmReqCad := 0; VmHalted := 0; VmIdleWait := 0; VmPowerOff := 0;
  MedReq := 0; FdChanged := 0; MedMsgUntil := 0;
  VmReset;
  VmOpen := True;
End;

Procedure VmClose;
Begin
  Dummy := KrnVirt(VX_DESTROY, 0, 0);
  DkCloseAll;
  GMem := 0;
End;

{ tache de la machine : l'emulateur calcule sans arret ; ce fil d'un
  programme de PM demande a etre preempte comme un programme ordinaire
  (KrnTaskCtl 37), sinon il garderait le processeur et le bureau ne
  repondrait plus (le fil des fenetres, lui, ne l'est pas) }
Function VmThread(P : LongInt) : LongInt;
Begin
  Dummy := KrnTaskCtl(37, 1, 0, 0);
  While VmReqStop = 0 Do
  Begin
    If VmState = VS_PAUSE Then Dummy := DosSleep(20)
    Else VmStep;
  End;
  VmState := VS_OFF;
  VmClose;
  If VmWin <> 0 Then Dummy := WinPostMsg(VmWin, WM_VMEND, 0, 0);
  VmThread := 0;
End;

{ ==================================================================== }
{ Ecran de l'invite                                                     }
{ ==================================================================== }

Var
  Fb : Array[0..SW_ * SH_ - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  ShadowSum, LastSum, BlinkOn, LastBlink, ScrH, DiskX : LongInt;
  Hps, CW, CH, StatH, MgrFrame, MgrClient, VmClient, InfoFrame, CfgFrame, CfgClient : LongInt;
  VmTitle, StatText : String;

Procedure InitBmi;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, SW_);
  WrL(LongInt(@Bmi) + 8, SH_);
  WrW(LongInt(@Bmi) + 12, 1);
  WrW(LongInt(@Bmi) + 14, 8);
End;

Procedure DacToBmi;
Var K, A : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    A := LongInt(@Bmi) + 16 + K * 4;
    WrB(A, (Dac[K * 3 + 2] Shl 2) Or (Dac[K * 3 + 2] Shr 4));
    WrB(A + 1, (Dac[K * 3 + 1] Shl 2) Or (Dac[K * 3 + 1] Shr 4));
    WrB(A + 2, (Dac[K * 3] Shl 2) Or (Dac[K * 3] Shr 4));
  End;
End;

Procedure FbFill(C : LongInt);
Begin
  FillChar(Fb, SizeOf(Fb), C);
End;

{ point (X, Y) de l'ecran de l'invite (origine en haut a gauche) }
Procedure FbPix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < SW_) And (Y >= 0) And (Y < SH_) Then Fb[(SH_ - 1 - Y) * SW_ + X] := C;
End;

{ texte de l'hote dans l'image (police 8 x 16) }
Procedure FbStr(X, Y : LongInt; S : String; C : LongInt);
Var I, R, B, K : LongInt;
Begin
  For I := 1 To Length(S) Do
    For R := 0 To 15 Do
    Begin
      B := Font16[Ord(S[I]) * 16 + R];
      For K := 0 To 7 Do If (B And ($80 Shr K)) <> 0 Then FbPix(X + (I - 1) * 8 + K, Y + R, C);
    End;
End;

Function AcColor(I : LongInt) : LongInt;
Begin
  AcColor := AcReg[I And 15] And $3F;
End;

Procedure RenderText;
Var Cols, Rows, Hgt, Start, R, C, A, Ch, At, Fg, Bg, Y, K, B, W, Line, Cur, CS, CE, X0, Blink, X : LongInt;
Begin
  Cols := BdaW($4A); Rows := BdaB($84) + 1; Hgt := BdaB($85);
  If (Cols <> 40) Then Cols := 80;
  If (Hgt < 8) Or (Hgt > 32) Then Hgt := 16;
  If Rows * Hgt > SH_ Then Rows := SH_ Div Hgt;
  Start := ((CrReg[$0C] Shl 8) Or CrReg[$0D]) * 2;
  Cur := ((CrReg[$0E] Shl 8) Or CrReg[$0F]) * 2 - Start;
  CS := CrReg[$0A] And 31; CE := CrReg[$0B] And 31;
  Blink := AcReg[$10] And 8;
  If Cols = 40 Then W := 2 Else W := 1;
  For R := 0 To Rows - 1 Do
    For C := 0 To Cols - 1 Do
    Begin
      A := $B8000 + Start + (R * Cols + C) * 2;
      Ch := GB(A); At := GB(A + 1);
      Fg := AcColor(At And 15);
      If Blink <> 0 Then
      Begin
        Bg := AcColor((At Shr 4) And 7);
        If ((At And $80) <> 0) And (BlinkOn = 0) Then Fg := Bg;
      End
      Else Bg := AcColor(At Shr 4);
      X0 := C * 8 * W;
      For Line := 0 To Hgt - 1 Do
      Begin
        Y := R * Hgt + Line;
        B := VgaFont[Ch * 32 + Line];
        If (Cur = (R * Cols + C) * 2) And (BlinkOn <> 0) And ((CrReg[$0A] And $20) = 0) Then
          If (Line >= CS) And (Line <= CE) Then B := $FF;
        K := (SH_ - 1 - Y) * SW_ + X0;
        If W = 1 Then
        Begin
          If (B And $80) <> 0 Then Fb[K] := Fg Else Fb[K] := Bg;
          If (B And $40) <> 0 Then Fb[K + 1] := Fg Else Fb[K + 1] := Bg;
          If (B And $20) <> 0 Then Fb[K + 2] := Fg Else Fb[K + 2] := Bg;
          If (B And $10) <> 0 Then Fb[K + 3] := Fg Else Fb[K + 3] := Bg;
          If (B And $08) <> 0 Then Fb[K + 4] := Fg Else Fb[K + 4] := Bg;
          If (B And $04) <> 0 Then Fb[K + 5] := Fg Else Fb[K + 5] := Bg;
          If (B And $02) <> 0 Then Fb[K + 6] := Fg Else Fb[K + 6] := Bg;
          If (B And $01) <> 0 Then Fb[K + 7] := Fg Else Fb[K + 7] := Bg;
        End
        Else
          For X := 0 To 7 Do
            If (B And ($80 Shr X)) <> 0 Then
            Begin
              Fb[K + X * 2] := Fg; Fb[K + X * 2 + 1] := Fg;
            End
            Else
            Begin
              Fb[K + X * 2] := Bg; Fb[K + X * 2 + 1] := Bg;
            End;
      End;
    End;
  { lignes restantes }
  For Y := Rows * Hgt To SH_ - 1 Do
    For K := 0 To SW_ - 1 Do Fb[(SH_ - 1 - Y) * SW_ + K] := 0;
End;

Procedure Render13;
Var X, Y, V, K, A : LongInt;
Begin
  For Y := 0 To 199 Do
  Begin
    A := GMem + $A0000 + Y * 320;
    K := (SH_ - 1 - Y * 2) * SW_;
    For X := 0 To 319 Do
    Begin
      V := RdB(A + X);
      Fb[K + X * 2] := V; Fb[K + X * 2 + 1] := V;
      Fb[K - SW_ + X * 2] := V; Fb[K - SW_ + X * 2 + 1] := V;
    End;
  End;
End;

Procedure RenderCga;
Var X, Y, V, M, C, K : LongInt;
Begin
  M := BdaB($49);
  For Y := 0 To 199 Do
  Begin
    K := (SH_ - 1 - Y * 2) * SW_;
    For X := 0 To 639 Do
    Begin
      If M = 6 Then
      Begin
        V := (GB($B8000 + (Y And 1) * $2000 + (Y Div 2) * 80 + X Div 8) Shr (7 - X Mod 8)) And 1;
        If V <> 0 Then C := AcColor(15) Else C := AcColor(0);
      End
      Else
      Begin
        V := (GB($B8000 + (Y And 1) * $2000 + (Y Div 2) * 80 + (X Div 2) Div 4) Shr (6 - ((X Div 2) Mod 4) * 2)) And 3;
        C := AcColor(V);
      End;
      Fb[K + X] := C;
      Fb[K - SW_ + X] := C;
    End;
  End;
End;

{ signature de l'ecran (pour ne recopier que s'il change) }
Function ScreenSum : LongInt;
Var S, K, M, N, A : LongInt;
Begin
  If PlActive Then
  Begin
    ScreenSum := (PlSum + VmHalted * 3) And $7FFFFFFF;
    Exit;
  End;
  M := BdaB($49);
  S := M * 7 + BlinkOn * 13 + CrReg[$0E] * 31 + CrReg[$0F] * 37 + CrReg[$0C] * 41 + CrReg[$0D] + VmHalted * 3;
  If M = $13 Then Begin A := $A0000; N := 64000; End
  Else If (M >= 4) And (M <= 6) Then Begin A := $B8000; N := 16384; End
  Else Begin A := $B8000 + ((CrReg[$0C] Shl 8) Or CrReg[$0D]) * 2; N := 8000; End;
  K := 0;
  While K < N Do
  Begin
    S := (S * 31 + RdL(GMem + A + K)) And $7FFFFFFF;
    K := K + 4;
  End;
  For K := 0 To 47 Do S := (S * 7 + Dac[K] + AcReg[K And 15]) And $7FFFFFFF;
  For K := 0 To 63 Do S := (S * 3 + VgaFont[65 * 32 + K]) And $7FFFFFFF;
  ScreenSum := S;
End;

Procedure RenderScreen;
Var M : LongInt;
Begin
  If GMem = 0 Then
  Begin
    FbFill(0);
    Exit;
  End;
  DacToBmi;
  M := BdaB($49);
  If PlActive Then
  Begin
    PlFb := LongInt(@Fb);
    PlRender;
  End
  Else If M = $13 Then Render13
  Else If (M >= 4) And (M <= 6) Then RenderCga
  Else If (M <= 3) Or (M = 7) Then RenderText
  Else
  Begin
    FbFill(0);
    WrB(LongInt(@Bmi) + 16 + 15 * 4, $FF); WrB(LongInt(@Bmi) + 16 + 15 * 4 + 1, $FF);
    WrB(LongInt(@Bmi) + 16 + 15 * 4 + 2, $FF);
    FbStr(120, 192, Fr('Mode graphique ') + Hex(M, 2) + Fr('h (plans du VGA) : non affich`e'), 15);
  End;
End;

{ hauteur montree : celle de l'affichage du CRTC en mode planaire (350 ou
  480 lignes), sinon 400 }
Function DispH : LongInt;
Var V : LongInt;
Begin
  DispH := 400;
  If (GMem = 0) Or Not PlActive Then Exit;
  V := CrReg[$12] Or ((CrReg[7] And 2) Shl 7) Or ((CrReg[7] And $40) Shl 3);
  If V >= 440 Then DispH := 480 Else If (V >= 340) And (V < 360) Then DispH := 350;
End;

Procedure BlitScreen(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  { les ScrH lignes du haut de l'image (rangee de bas en haut) }
  P[0] := 0; P[1] := CH - ScrH; P[2] := SW_; P[3] := CH;
  P[4] := 0; P[5] := SH_ - ScrH; P[6] := SW_; P[7] := SH_;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ ---- dessin de PM (couleurs RVB) ---- }

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := CH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure Edge(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  FBar(X1, Y1, X2, Y1, Lt); FBar(X1, Y1, X1, Y2, Lt);
  FBar(X1, Y2, X2, Y2, Dk); FBar(X2, Y1, X2, Y2, Dk);
End;

Procedure OutTxt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Procedure RgbMode;
Begin
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
End;

{ icones des supports a droite de la barre d'etat, comme VirtualBox :
  disque dur, CD-ROM (gris s'il est vide), disquette ; un clic ouvre le
  menu des supports }
Procedure DrawDevs;
Var X, Y : LongInt;
Begin
  Y := ScrH + 3;
  { disque dur : boitier gris fonce, temoin vert }
  X := CW - 88;
  FBar(X, Y + 3, X + 21, Y + 13, $303030); FBar(X + 1, Y + 4, X + 20, Y + 12, $8C8C8C);
  FBar(X + 1, Y + 4, X + 20, Y + 5, $B4B4B4);
  FBar(X + 3, Y + 9, X + 12, Y + 10, $303030);
  If DkReads[0] + DkWrites[0] > 0 Then FBar(X + 16, Y + 9, X + 18, Y + 10, $00E000)
  Else FBar(X + 16, Y + 9, X + 18, Y + 10, $005000);
  { CD-ROM : disque argente cercle de gris fonce (contour seul s'il est vide) }
  X := CW - 60;
  If DkH[DkCd] >= 0 Then
  Begin
    FBar(X + 5, Y, X + 14, Y + 15, $404050); FBar(X + 2, Y + 3, X + 17, Y + 12, $404050);
    FBar(X + 6, Y + 1, X + 13, Y + 14, $B8B8D0); FBar(X + 3, Y + 4, X + 16, Y + 11, $B8B8D0);
    FBar(X + 7, Y + 3, X + 12, Y + 6, $E8E8FF);
    FBar(X + 8, Y + 6, X + 11, Y + 9, $FFFFFF); FBar(X + 9, Y + 7, X + 10, Y + 8, $404050);
  End
  Else
  Begin
    FBar(X + 5, Y, X + 14, Y + 15, $606060); FBar(X + 2, Y + 3, X + 17, Y + 12, $606060);
    FBar(X + 6, Y + 1, X + 13, Y + 14, $CCCCCC); FBar(X + 3, Y + 4, X + 16, Y + 11, $CCCCCC);
    FBar(X + 9, Y + 7, X + 10, Y + 8, $606060);
  End;
  { disquette : bleu fonce, volet metallique, etiquette (contour seul si vide) }
  X := CW - 32;
  If DkH[2] >= 0 Then
  Begin
    FBar(X + 2, Y + 1, X + 17, Y + 15, $283C78); FBar(X + 5, Y + 1, X + 13, Y + 6, $C8C8C8);
    FBar(X + 10, Y + 2, X + 11, Y + 5, $283C78); FBar(X + 4, Y + 9, X + 15, Y + 15, $F4F4F4);
  End
  Else
  Begin
    FBar(X + 2, Y + 1, X + 17, Y + 15, $606060); FBar(X + 3, Y + 2, X + 16, Y + 14, $CCCCCC);
    FBar(X + 5, Y + 2, X + 13, Y + 6, $909090);
  End;
End;

{ barre d'etat de la fenetre de la machine }
{ nombre a une decimale (vitesse de l'emulateur) }
Function Dec1(V : Double) : String;
Var N : LongInt;
Begin
  If (V < 0) Or (V > 2.0E9) Then V := 0;
  N := Trunc(V * 10 + 0.5);
  Dec1 := IStr(N Div 10) + ',' + IStr(N Mod 10);
End;

Procedure DrawStatus;
Var S : String; Dt : LongInt; Mips : Double;
Begin
  FBar(0, ScrH, CW - 1, CH - 1, $CCCCCC);
  Edge(0, ScrH, CW - 1, CH - 1, $FFFFFF, $808080);
  Dt := (NowMs - VmStart) Div 1000;
  { processeur emule et vitesse moyenne (millions d'instructions par
    seconde depuis le demarrage) }
  If XCpu86 Then S := '8086' Else If XCpu386 Then S := '80386' Else S := 'Pentium Pro';
  Mips := 0;
  If NowMs - VxT0 > 0 Then Mips := VxInsD / (NowMs - VxT0) / 1000.0;
  S := ' ' + S + '  |  ' + Dec1(Mips) + ' M instr./s  |  disque ' + IStr(DkReads[0]) + 'L/' + IStr(DkWrites[0]) + 'E';
  If VmState = VS_PAUSE Then S := S + '  |  ' + Fr('En pause');
  If VmMsg <> '' Then S := ' ' + VmMsg;
  { debut de la partie disque (clic : menu des supports) }
  If Pos('disque', S) > 0 Then DiskX := 4 + (Pos('disque', S) - 1) * 8 Else DiskX := CW - 96;
  If DiskX > CW - 96 Then DiskX := CW - 96;
  OutTxt(4, ScrH + 3, Copy(S, 1, (CW - 108) Div 8), $101010, $CCCCCC);
  DrawDevs;
End;

{ ==================================================================== }
{ Menus (gabarits de PM)                                                }
{ ==================================================================== }

Var
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  CurSel, ListBox, BtnNew, BtnSet, BtnDel, BtnStart, BtnInfo : LongInt;
  CfgEdit : LongInt;                  { machine modifiee (-1 : nouvelle) }
  StartKeys : String;
  CName, CType, CMem, CHd, CHd2, CFd, CNew, CSize, CBootFd, CCd, CBootCd : LongInt;
  CCpu : LongInt;                        { liste Processeur (0 : 8086, 1 : 80386, 2 : Pentium Pro) }
  { choix d'une image et menu des supports de la fenetre de la machine }
  PickFrame, PickClient, PickKind, PickN, PickList, PickPath : LongInt;
  PopMenu, PopUntil : LongInt;      { PopUntil : menu ouvert, pas de dessin par-dessus }

Procedure FillList; Forward;

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Function MenuOpen : LongInt;
Begin
  MenuOpen := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose(H, Count : LongInt);
Begin
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, Count);
End;

Procedure MItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  S := Fr(S);
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Function Ask(Text, Cap : String; Fl, Owner : LongInt) : LongInt;
Begin
  Inc(InDlg);
  Ask := WinMessageBox(HWND_DESKTOP, Owner, Z(Fr(Text)), Z2(Fr(Cap)), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

Function LMsgBox(Cap : String; Fl, Owner : LongInt) : LongInt;
Begin
  Inc(InDlg);
  LMsgBox := WinMessageBox(HWND_DESKTOP, Owner, LongInt(@LBuf), Z2(Fr(Cap)), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

Function Ctl(P, Cls : LongInt; T : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  { coordonnees de PM (origine en bas a gauche) : Y depuis le haut }
  Ctl := WinCreateWindow(P, Cls, Z(Fr(T)), WS_VISIBLE Or Style, X, CH - Y - H, W, H, P, HWND_TOP, Id, 0, 0);
End;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := 15;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function CtlText(H : LongInt) : String;
Begin
  ZeroB(LongInt(@TxtBuf), 260);
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := TrimS(GetZ(LongInt(@TxtBuf)));
End;

Procedure SetText(H : LongInt; S : String);
Begin
  Dummy := WinSetWindowText(H, Z(S));
End;

Procedure CenterFrame(F, W, H : LongInt);
Var Rc : Array[0..3] Of LongInt; Fw, Fh, Sw, Sh, X, Y : LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(F, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(F, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

{ ==================================================================== }
{ Information de virtualisation                                         }
{ ==================================================================== }

Var
  InfoL : Array[0..63] Of String[95];
  InfoN : LongInt;

Procedure IAdd(S : String);
Begin
  If InfoN < 64 Then
  Begin
    InfoL[InfoN] := Copy(Fr(S), 1, 95);
    Inc(InfoN);
  End;
End;

Function YesNo(B : Boolean) : String;
Begin
  If B Then YesNo := 'oui' Else YesNo := 'non';
End;

Function Bit(V, N : LongInt) : Boolean;
Begin
  Bit := ((V Shr N) And 1) <> 0;
End;

Function IStrD(V : Double) : String;
Var S : String;
Begin
  If (V < 0) Or (V > 1.0E15) Then V := 0;
  Str(V:0:0, S);
  IStrD := S;
End;

Procedure BuildInfo;
Var M, T, K, V : LongInt; S : String; Mips : Double;
Begin
  FillChar(Info, SizeOf(Info), 0);
  Dummy := KrnVirt(VX_INFO, LongInt(@Info), 0);
  M := Info[12];
  InfoN := 0;
  IAdd('#Processeur `emul`e');
  { machine eteinte : processeur choisi dans la configuration de la
    machine selectionnee }
  If (M = 0) And ((CurSel >= 0) And (CurSel < NVm)) Then
    XSetCpu(Vms[CurSel].Cpu);
  If XCpu86 Then
  Begin
    IAdd('Processeur|Intel 8086 et coprocesseur 8087');
    IAdd('Jeu d''instructions|8086/8088 (codes du 80186 et suivants : 8086)');
    IAdd('Modes|r`eel seulement, adresses repli`ees `a 1 Mo');
    IAdd('Code non d`efini|ignor`e (le 8086 n''a pas d''INT 6)');
  End
  Else If XCpu386 Then
  Begin
    IAdd('Processeur|Intel 80386 et coprocesseur 80387');
    IAdd('Jeu d''instructions|80386 (instructions du 80486 et suivants : INT 6)');
    IAdd('Modes|r`eel, prot`eg`e 16 et 32 bits, V86, pagination');
    IAdd('Coprocesseur|x87 sur les Double de l''h`ote (53 bits de mantisse)');
  End
  Else
  Begin
    IAdd('Processeur|Intel Pentium Pro (moteur complet de Pasdows95)');
    IAdd('Jeu d''instructions|80486 et Pentium Pro (CPUID, CMOV, RDTSC, MSR)');
    IAdd('Modes|r`eel, prot`eg`e, V86, pages de 4 Ko et de 4 Mo');
    IAdd('Coprocesseur|x87 sur les Double de l''h`ote (53 bits de mantisse)');
  End;
  IAdd('Moteur|`emulateur en Pascal, instruction par instruction');
  IAdd('Origine|Virtualisation de Pasdows95 (TOOLS/X86)');
  IAdd('Virtualisation|aucune : ni AMD-V, ni VT-x, ni mode V86');
  IAdd('#Ex`ecution');
  If (M <> 0) And (CurVm >= 0) Then
  Begin
    If XV86 Then S := 'virtuel 8086' Else If XPM Then S := 'prot`eg`e, niveau ' + IStr(XCpl) Else S := 'r`eel';
    If XPM And XCs32 Then S := S + ', code 32 bits' Else If XPM Then S := S + ', code 16 bits';
    If XPG Then S := S + ', pagination';
    IAdd('Mode actuel|' + S);
    IAdd('CS:EIP|' + Hex(XSel[XCS], 4) + ':' + Hex(XIp, 8) + '  SS:ESP ' + Hex(XSel[XSS], 4) + ':' + Hex(XR[XSP], 8));
    If Not XCpu86 Then
      IAdd('Registres de contr`ole|CR0 ' + Hex(XCr0, 8) + ' CR2 ' + Hex(XCr2, 8) + ' CR3 ' + Hex(XCr3, 8));
    T := NowMs - VxT0;
    Mips := 0;
    If T > 0 Then Mips := VxInsD / T / 1000.0;
    IAdd('Instructions|' + IStrD(VxInsD) + ' (' + Dec1(Mips) + ' millions par seconde)');
    IAdd('Tranches|' + IStr(VxRuns) + ' de ' + IStr(XSlice) + ' instructions au plus');
    IAdd('Exceptions|' + IStr(XExcCnt) + ', interruptions ' + IStr(XIrqCnt) + ', TLB ' + IStr(XTlbMiss));
    If XExLogN > 0 Then
    Begin
      K := ((XExLogN - 1) And 15) * 4;
      V := XExLog[K];
      IAdd('Derni`ere exception|INT ' + Hex(V, 2) + 'h en ' + Hex(XExLog[K + 1], 4) + ':' + Hex(XExLog[K + 2], 8) +
           ', code ' + Hex(XExLog[K + 3], 4));
    End;
    IAdd('Sorties vers l''h`ote|BIOS ' + IStr(XCnt[VXE_IO]) + ', HLT ' + IStr(XCnt[VXE_HLT]) + ', fin de tranche ' +
         IStr(XCnt[VXE_INTR]));
    IAdd('Services|' + IStr(VmSvc) + ' appels du BIOS, ' + IStr(VmIrqs) + ' interruptions');
    IAdd('#Machine');
    IAdd('Machine|' + Vms[CurVm].Name);
    If XCpu86 Then IAdd('M`emoire de l''invite|640 Ko (1 Mo d''adresses)')
    Else IAdd('M`emoire de l''invite|' + IStr(Info[14] Div 1048576) + ' Mo (bloc de l''h`ote ' + Hex(Info[13], 8) + 'h)');
    If DkH[0] >= 0 Then
      IAdd('Disque 0|' + DkFmt[0] + ', ' + IStr(DkSect[0] Div 2048) + ' Mo, ' + IStr(DkReads[0]) + ' lectures, ' +
           IStr(DkWrites[0]) + ' `ecritures');
    If DkH[2] >= 0 Then IAdd('Disquette|' + NameOf(DkPath[2]) + ', ' + IStr(DkReads[2]) + ' lectures');
    If DkH[DkCd] >= 0 Then IAdd('CD-ROM|' + NameOf(DkPath[DkCd]) + ', ' + IStr(DkReads[DkCd] + DkReads[DkEmu]) + ' lectures');
  End
  Else
  Begin
    IAdd('Machine|aucune en fonction');
    If (CurSel >= 0) And (CurSel < NVm) Then IAdd('Machine choisie|' + Vms[CurSel].Name);
  End;
End;

Procedure InfoPaint(H : LongInt);
Var Rc : Array[0..3] Of LongInt; K, Y, P : LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  RgbMode;
  FBar(0, 0, CW - 1, CH - 1, $CCCCCC);
  Y := 8;
  For K := 0 To InfoN - 1 Do
  Begin
    S := InfoL[K];
    If (S <> '') And (S[1] = '#') Then
    Begin
      If K > 0 Then Y := Y + 4;
      FBar(8, Y, CW - 9, Y + 17, $000080);
      OutTxt(14, Y + 1, Copy(S, 2, 90), $FFFFFF, $000080);
      Y := Y + 20;
    End
    Else
    Begin
      P := Pos('|', S);
      If P > 0 Then
      Begin
        OutTxt(16, Y, Copy(S, 1, P - 1), $000080, $CCCCCC);
        OutTxt(200, Y, Copy(S, P + 1, (CW - 212) Div 8), $101010, $CCCCCC);
      End
      Else OutTxt(16, Y, S, $101010, $CCCCCC);
      Y := Y + 17;
    End;
  End;
  Dummy := WinEndPaint(Hps);
End;

Function InfoProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Begin
  InfoProc := 0;
  Case Msg0 Of
    WM_PAINT : InfoPaint(H);
    WM_COMMAND : Dummy := WinDestroyWindow(InfoFrame);
    WM_CLOSE : Dummy := WinDestroyWindow(InfoFrame);
    WM_DESTROY : Begin
                   InfoFrame := 0;
                   LastSum := -1;
                   If VmClient <> 0 Then Dummy := WinInvalidateRect(VmClient, 0, 0);
                 End;
  Else
    InfoProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

Procedure ShowInfo;
Var Flg, C, H, K, Y : LongInt;
Begin
  BuildInfo;
  If InfoFrame <> 0 Then Dummy := WinDestroyWindow(InfoFrame);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER Or FCF_TASKLIST;
  C := 0;
  InfoFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('EMPCINFO'),
                                  Z2(Fr('Information de la machine')), 0, 0, 0, LongInt(@C));
  Y := 8;
  For K := 0 To InfoN - 1 Do
    If (InfoL[K] <> '') And (InfoL[K][1] = '#') Then Y := Y + 24 Else Y := Y + 17;
  H := Y + 50;
  CenterFrame(InfoFrame, 632, H);
  CH := H;
  Dummy := Ctl(C, WC_BUTTON, 'OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 632 Div 2 - 45, H - 38, 90, 28, ID_OK);
End;

{ ==================================================================== }
{ Fenetre de la machine                                                 }
{ ==================================================================== }

{ frappe de PM -> codes de balayage de l'invite (enfoncee puis relachee) }
Procedure VmKey(Mp1, Mp2 : LongInt);
Var Fl, Sc, Ch, Vk : LongInt; Ext, Sh : Boolean;
Begin
  Fl := Lo16(Mp1); Sc := (Mp1 Shr 24) And 255; Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then Exit;
  Ext := False; Sh := False;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_LEFT, VK_UP, VK_RIGHT, VK_DOWN, VK_PAGEUP, VK_PAGEDOWN, VK_END, VK_HOME, VK_INSERT, VK_DELETE :
        If (Fl And KC_CHAR) = 0 Then Ext := True;
    End;
  If Sc = 0 Then
  Begin
    Sc := ScanFromChar(Ch, Sh);
    If Sc = 0 Then Exit;
    If Sh Then Fl := Fl Or KC_SHIFT;
  End;
  If (Fl And KC_SHIFT) <> 0 Then KbKey($2A);
  If (Fl And KC_CTRL) <> 0 Then KbKey($1D);
  If (Fl And KC_ALT) <> 0 Then KbKey($38);
  If Ext Then KbKey($E0);
  KbKey(Sc);
  If Ext Then KbKey($E0);
  KbKey(Sc Or $80);
  If (Fl And KC_ALT) <> 0 Then KbKey($B8);
  If (Fl And KC_CTRL) <> 0 Then KbKey($9D);
  If (Fl And KC_SHIFT) <> 0 Then KbKey($AA);
End;

Procedure VmPaint(H : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  RgbMode;
  DrawStatus;
  RenderScreen;
  BlitScreen(Hps);
  StatText := VmMsg;
  Dummy := WinEndPaint(Hps);
End;

Procedure VmTick(H : LongInt);
Var S : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If (NowMs Div 400) And 1 = 1 Then BlinkOn := 1 Else BlinkOn := 0;
  { pas de dessin par-dessus les boites de l'application }
  If (GMem = 0) Or (InfoFrame <> 0) Or (InDlg <> 0) Or (PickFrame <> 0) Or (NowMs < PopUntil) Then Exit;
  If (MedMsgUntil <> 0) And (NowMs > MedMsgUntil) Then
  Begin
    MedMsgUntil := 0;
    VmMsg := '';
  End;
  S := DispH;
  If S <> ScrH Then
  Begin
    { l'invite change de hauteur d'ecran (350, 400, 480) : la fenetre suit }
    ScrH := S;
    CenterFrame(VmFrame, SW_, ScrH + 22);
    LastSum := -1;
  End;
  S := ScreenSum;
  If (S <> LastSum) Or (StatText <> VmMsg) Or ((NowMs Div 1000) <> LastBlink) Then
  Begin
    LastSum := S;
    LastBlink := NowMs Div 1000;
    Hps := WinGetPS(H);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    CW := Rc[2]; CH := Rc[3];
    RgbMode;
    DrawStatus;
    RenderScreen;
    BlitScreen(Hps);
    StatText := VmMsg;
    Dummy := WinReleasePS(Hps);
  End;
End;

{ ---- supports amovibles : menu Peripheriques, menu de la barre d'etat
  (clic sur la partie disque ou sur les icones), choix d'une image,
  informations sur les disques ---- }

Const
  MaxPick = 64;
  ID_PLIST = 40; ID_PPATH = 41;

Var
  PickF : Array[0..MaxPick - 1] Of String;

{ images trouvees (CD-ROM : .ISO ; disquette : .IMG, .IMA, .VFD) dans un
  dossier }
Procedure PickScan(Dir : String; Depth : LongInt);
Var Buf : Array[0..299] Of Byte; HD, Cnt, R, Attr : LongInt; N, E : String; Ok : Boolean;
Begin
  HD := -1; Cnt := 1;
  R := DosFindFirst(Z(Dir + '*.*'), LongInt(@HD), $37, LongInt(@Buf), SizeOf(Buf), LongInt(@Cnt), 1);
  While (R = 0) And (Cnt > 0) And (PickN < MaxPick) Do
  Begin
    N := FindName(LongInt(@Buf));
    Attr := RdL(LongInt(@Buf) + 24);
    If (N <> '.') And (N <> '..') Then
    Begin
      E := ExtOf(N);
      If (Attr And $10) <> 0 Then
      Begin
        If Depth < 1 Then PickScan(Dir + N + '\', Depth + 1);
      End
      Else
      Begin
        If PickKind = 1 Then Ok := E = 'ISO' Else Ok := (E = 'IMG') Or (E = 'IMA') Or (E = 'VFD');
        If Ok Then
        Begin
          PickF[PickN] := Dir + N;
          Inc(PickN);
        End;
      End;
    End;
    Cnt := 1;
    R := DosFindNext(HD, LongInt(@Buf), SizeOf(Buf), LongInt(@Cnt));
  End;
  If HD <> -1 Then Dummy := DosFindClose(HD);
End;

Procedure PickClose;
Begin
  If PickFrame <> 0 Then Dummy := WinDestroyWindow(PickFrame);
  PickFrame := 0;
  If VmFrame <> 0 Then Dummy := WinEnableWindow(VmFrame, 1);
End;

{ image choisie : changee par la tache de la machine, notee dans le .vbox }
Procedure PickOk;
Var P : String;
Begin
  P := CtlText(PickPath);
  If (P = '') Or Not FExists(P) Then
  Begin
    Dummy := Ask('Image introuvable : ' + P, '`Emulateur PC', MB_OK Or MB_ICONWARNING, PickFrame);
    Exit;
  End;
  MedPath := P;
  MedReq := PickKind;
  If (CurVm >= 0) And (CurVm < NVm) Then
  Begin
    If PickKind = 1 Then Vms[CurVm].Cd := P Else Vms[CurVm].Fd := P;
    If Vms[CurVm].Vbox <> '' Then Dummy := VmSave(Vms[CurVm]);
  End;
  PickClose;
End;

Function PickProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; K : LongInt;
Begin
  PickProc := 0;
  Case Msg0 Of
    WM_PAINT : Begin
                 Hps := WinBeginPaint(H, 0, 0);
                 Dummy := WinQueryWindowRect(H, LongInt(@Rc));
                 Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
                 Dummy := WinEndPaint(Hps);
               End;
    WM_CONTROL : If Lo16(Mp1) = ID_PLIST Then
                 Begin
                   K := WinSendMsg(PickList, LM_QUERYSELECTION, -1, 0);
                   If (K >= 0) And (K < PickN) Then
                   Begin
                     SetText(PickPath, PickF[K]);
                     If Hi16(Mp1) = 5 Then PickOk;          { LN_ENTER : double clic }
                   End;
                 End;
    WM_COMMAND : Case Lo16(Mp1) Of
                   ID_OK : PickOk;
                   ID_CANCEL : PickClose;
                 End;
    WM_CLOSE : PickClose;
  Else
    PickProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ choisir une image de CD-ROM (Kind = 1) ou de disquette (Kind = 3) }
Procedure ShowPick(Kind : LongInt);
Var Flg, W, H, K : LongInt; T, Cur : String;
Begin
  If PickFrame <> 0 Then Exit;
  PickKind := Kind;
  If Kind = 1 Then T := Fr('Choisir une image de CD-ROM') Else T := Fr('Choisir une image de disquette');
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  PickClient := 0;
  PickFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('EMPCPICK'), Z2(T), 0, 0, 0, LongInt(@PickClient));
  W := 560; H := 330;
  CenterFrame(PickFrame, W, H);
  CH := H;
  If Kind = 1 Then
    Gray(Ctl(PickClient, WC_STATIC, Fr('Images de CD-ROM (.ISO) trouv`ees :'), SS_TEXT, 12, 10, 400, 20, 0))
  Else
    Gray(Ctl(PickClient, WC_STATIC, Fr('Images de disquette (.IMG, .IMA, .VFD) trouv`ees :'), SS_TEXT, 12, 10, 450, 20, 0));
  PickList := Ctl(PickClient, WC_LISTBOX, '', WS_TABSTOP, 12, 32, W - 24, 190, ID_PLIST);
  PickN := 0;
  PickScan(VmsDir, 0);
  PickScan('C:\', 1);
  If UpS(Copy(VmsDir, 1, 2)) <> 'D:' Then PickScan('D:\', 1);
  For K := 0 To PickN - 1 Do Dummy := WinSendMsg(PickList, LM_INSERTITEM, -1, Z(PickF[K]));
  Gray(Ctl(PickClient, WC_STATIC, 'Fichier :', SS_TEXT, 12, 233, 80, 20, 0));
  Cur := '';
  If (CurVm >= 0) And (CurVm < NVm) Then
  Begin
    If Kind = 1 Then Cur := Vms[CurVm].Cd Else Cur := Vms[CurVm].Fd;
  End;
  PickPath := Ctl(PickClient, WC_ENTRYFIELD, Cur, ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP, 92, 230, W - 104, 24, ID_PPATH);
  Dummy := WinSendMsg(PickPath, EM_SETTEXTLIMIT, 250, 0);
  Dummy := Ctl(PickClient, WC_BUTTON, 'OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, W - 210, H - 38, 90, 28, ID_OK);
  Dummy := Ctl(PickClient, WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, W - 110, H - 38, 90, 28, ID_CANCEL);
  If VmFrame <> 0 Then Dummy := WinEnableWindow(VmFrame, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, PickPath);
End;

Function MoOf(Sect : LongInt) : String;
Begin
  MoOf := IStr(Sect Div 2048) + ',' + IStr(((Sect Mod 2048) * 10) Div 2048) + ' Mo';
End;

{ Informations sur les disques de la machine en fonction }
Procedure DiskInfo;
Var K : LongInt; S : String;
Begin
  LClr;
  For K := 0 To 1 Do
  Begin
    If K = 0 Then S := Fr('Disque dur 0 (IDE primaire, ma`itre) : ') Else S := Fr('Disque dur 1 (IDE primaire, esclave) : ');
    If DkH[K] < 0 Then LLine(S + 'aucun')
    Else
    Begin
      LLine(S + DkPath[K]);
      S := '   ' + DkFmt[K] + ', ' + MoOf(DkSect[K]) + ', ' + IStr(DkSect[K]) + ' secteurs, CHS ' + IStr(DkCyl[K]) + '/' +
           IStr(DkHeads[K]) + '/' + IStr(DkSpt[K]) + ', ' + IStr(DkReads[K]) + ' lectures, ' + IStr(DkWrites[K]) +
           Fr(' `ecritures');
      If DkRO[K] <> 0 Then S := S + Fr(', lecture seule');
      LLine(S);
    End;
  End;
  S := Fr('CD-ROM (IDE secondaire, ma`itre, ATAPI) : ');
  If DkH[DkCd] < 0 Then LLine(S + 'vide')
  Else
  Begin
    LLine(S + DkPath[DkCd]);
    S := '   ISO 9660, ' + MoOf(DkSect[DkCd]) + ', ' + IStr(DkSect[DkCd] Div 4) + ' secteurs de 2048 octets, ' +
         IStr(DkReads[DkCd] + DkReads[DkEmu]) + ' lectures';
    If CdOn Then
    Begin
      Case CdEmu Of
        0 : S := S + Fr(', amor`cable (El Torito sans `emulation)');
        1, 2, 3 : S := S + Fr(', amor`cable (El Torito, disquette `emul`ee)');
      Else
        S := S + Fr(', amor`cable (El Torito, disque dur `emul`e)');
      End;
      If CdEmuOn Then S := S + Fr(', `emulation active');
    End;
    LLine(S);
  End;
  S := 'Disquette (A:) : ';
  If DkH[2] < 0 Then LLine(S + 'vide')
  Else
  Begin
    LLine(S + DkPath[2]);
    LLine('   ' + MoOf(DkSect[2]) + ', CHS ' + IStr(DkCyl[2]) + '/' + IStr(DkHeads[2]) + '/' + IStr(DkSpt[2]) + ', ' +
          IStr(DkReads[2]) + ' lectures, ' + IStr(DkWrites[2]) + Fr(' `ecritures'));
  End;
  Dummy := LMsgBox(Fr('Informations sur les disques'), MB_OK Or MB_INFORMATION, VmFrame);
End;

{ menu des supports (clic sur la partie disque de la barre d'etat) }
Procedure DevMenu(X, Y : LongInt);
Var N, A : LongInt; S : String;
Begin
  MenuLen := 0;
  MW(0); MW(0); MW(0);
  N := 0;
  If DkH[DkCd] >= 0 Then S := 'CD-ROM : ' + NameOf(DkPath[DkCd]) Else S := 'CD-ROM : vide';
  MItem(MIS_TEXT, MIA_DISABLED, 499, S); Inc(N);
  MItem(MIS_TEXT, 0, CM_CDCHOOSE, 'Choisir une image de ~CD-ROM...'); Inc(N);
  If DkH[DkCd] >= 0 Then A := 0 Else A := MIA_DISABLED;
  MItem(MIS_TEXT, A, CM_CDEJECT, '`~Ejecter le CD-ROM'); Inc(N);
  MItem(MIS_SEPARATOR, 0, 0, ''); Inc(N);
  If DkH[2] >= 0 Then S := 'Disquette : ' + NameOf(DkPath[2]) Else S := 'Disquette : vide';
  MItem(MIS_TEXT, MIA_DISABLED, 498, S); Inc(N);
  MItem(MIS_TEXT, 0, CM_FDCHOOSE, 'Choisir une image de ~disquette...'); Inc(N);
  If DkH[2] >= 0 Then A := 0 Else A := MIA_DISABLED;
  MItem(MIS_TEXT, A, CM_FDEJECT, '`Ejecter la dis~quette'); Inc(N);
  MItem(MIS_SEPARATOR, 0, 0, ''); Inc(N);
  MItem(MIS_TEXT, 0, CM_DISKINFO, '~Informations sur les disques...'); Inc(N);
  MenuClose(0, N);
  If PopMenu <> 0 Then Dummy := WinDestroyWindow(PopMenu);
  PopMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
  PopUntil := NowMs + 10000;
  If PopMenu <> 0 Then Dummy := WinPopupMenu(VmClient, VmClient, PopMenu, X, Y, CM_CDCHOOSE, 0);
End;

Procedure VmCommand(Id : LongInt);
Var S : String;
Begin
  PopUntil := 0;
  Case Id Of
    CM_CDCHOOSE : ShowPick(1);
    CM_FDCHOOSE : ShowPick(3);
    CM_CDEJECT : Begin
                   MedReq := 2;
                   If (CurVm >= 0) And (CurVm < NVm) Then
                   Begin
                     Vms[CurVm].Cd := '';
                     If Vms[CurVm].Vbox <> '' Then Dummy := VmSave(Vms[CurVm]);
                   End;
                 End;
    CM_FDEJECT : Begin
                   MedReq := 4;
                   If (CurVm >= 0) And (CurVm < NVm) Then
                   Begin
                     Vms[CurVm].Fd := '';
                     If Vms[CurVm].Vbox <> '' Then Dummy := VmSave(Vms[CurVm]);
                   End;
                 End;
    CM_DISKINFO : DiskInfo;
    CM_PAUSE : If VmState = VS_RUN Then VmState := VS_PAUSE Else If VmState = VS_PAUSE Then VmState := VS_RUN;
    CM_RESET : If Ask('R`einitialiser la machine ? Les donn`ees non enregistr`ees de l''invite seront perdues.',
                      '`Emulateur PC', MB_YESNO Or MB_ICONQUESTION, VmFrame) = MBID_YES Then VmReqReset := 1;
    CM_CAD : VmReqCad := 1;
    CM_POWER : If Ask('`Eteindre la machine (comme couper le courant) ?', '`Emulateur PC',
                      MB_YESNO Or MB_ICONQUESTION, VmFrame) = MBID_YES Then VmReqStop := 1;
    CM_VMINFO : ShowInfo;
    CM_ABOUT : Begin
                 LClr;
                 LLine(Fr('`Emulateur PC pour OS2-Zero'));
                 LLine('');
                 LLine(Fr('Machines au format de VirtualBox dont le processeur est `emul`e en'));
                 LLine(Fr('Pascal, instruction par instruction : Intel 8086 (et 8087), Intel'));
                 LLine(Fr('80386 (et 80387 : modes r`eel, prot`eg`e et V86, pagination) ou'));
                 LLine(Fr('Intel Pentium Pro (pour OS2-Zero et Pasdows95).'));
                 LLine(Fr('Aucune extension de virtualisation n''est n`ecessaire.'));
                 LLine('');
                 LLine(Fr('L''`emulateur du processeur vient de la Virtualisation de Pasdows95.'));
                 LLine('');
                 LLine('(c) 2026 Sylvain Maltais - www.gladir.com');
                 Dummy := LMsgBox(Fr('A propos de l''`Emulateur PC'), MB_OK Or MB_INFORMATION, VmFrame);
               End;
  End;
End;

Function VmProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  VmProc := 0;
  Case Msg0 Of
    WM_PAINT : VmPaint(H);
    WM_TIMER : VmTick(H);
    WM_CHAR : If ((Lo16(Mp1) And KC_ALT) <> 0) And (UpCase(Chr(Lo16(Mp2) And 255)) In ['M', 'P', 'A']) Then
                VmProc := WinDefWindowProc(H, Msg0, Mp1, Mp2)
              Else If InDlg = 0 Then VmKey(Mp1, Mp2);
    WM_BUTTON1DOWN, WM_BUTTON2DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        PopUntil := 0;
        { barre d'etat (en bas, coordonnees de PM) : partie disque ou icones }
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        If (Hi16(Mp1) <= Rc[3] - ScrH) And (Lo16(Mp1) >= DiskX - 8) Then DevMenu(Lo16(Mp1), Hi16(Mp1));
        VmProc := 1;
      End;
    WM_COMMAND : VmCommand(Lo16(Mp1));
    WM_CLOSE : If VmState <> VS_OFF Then
               Begin
                 If Ask('La machine est en fonction. L''`eteindre ?', '`Emulateur PC', MB_YESNO Or MB_ICONQUESTION,
                        VmFrame) = MBID_YES Then VmReqStop := 1;
               End
               Else Dummy := WinDestroyWindow(VmFrame);
    WM_VMEND : Begin
                 Dummy := WinDestroyWindow(VmFrame);
               End;
    WM_DESTROY : Begin
                   VmFrame := 0; VmWin := 0; VmClient := 0;
                   If MgrClient <> 0 Then Dummy := WinInvalidateRect(MgrClient, 0, 0);
                 End;
  Else
    VmProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

Procedure StartVm(I : LongInt);
Var Flg, H0, H1, M, Tid : LongInt; Err : String;
Begin
  If (I < 0) Or (I >= NVm) Then Exit;
  If VmFrame <> 0 Then
  Begin
    Dummy := Ask('Une machine est d`ej`a en fonction.', '`Emulateur PC', MB_OK Or MB_ICONWARNING, MgrFrame);
    Exit;
  End;
  If Not VmOpen(I, Err) Then
  Begin
    Dummy := Ask('Impossible de d`emarrer la machine ' + Vms[I].Name + ' : ' + Err, '`Emulateur PC',
                 MB_OK Or MB_ERROR, MgrFrame);
    Exit;
  End;
  If StartKeys <> '' Then TypeText(StartKeys);
  StartKeys := '';
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  VmClient := 0;
  VmTitle := Vms[I].Name + Fr(' [En fonction] - `Emulateur PC');
  VmFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('EMPCVM'), Z2(VmTitle), 0, 0, 0,
                                LongInt(@VmClient));
  VmWin := VmClient;
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1100, '~Machine');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_PAUSE, '~Pause / reprise');
  MItem(MIS_TEXT, 0, CM_RESET, '~R`einitialiser');
  MItem(MIS_TEXT, 0, CM_CAD, 'Envoyer Ctrl+Alt+~Suppr');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_VMINFO, '~Information de la machine...');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_POWER, '`~Eteindre la machine');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1200, '~P`eriph`eriques');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_CDCHOOSE, 'Choisir une image de ~CD-ROM...');
  MItem(MIS_TEXT, 0, CM_CDEJECT, '`~Ejecter le CD-ROM');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_FDCHOOSE, 'Choisir une image de ~disquette...');
  MItem(MIS_TEXT, 0, CM_FDEJECT, '`Ejecter la dis~quette');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_DISKINFO, '~Informations sur les disques...');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1300, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de l''`Emulateur PC');
  MenuClose(H1, 1);
  MenuClose(H0, 3);
  M := WinCreateMenu(VmFrame, LongInt(@MenuT));
  ScrH := 400;
  CenterFrame(VmFrame, SW_, ScrH + 22);
  InitBmi;
  LastSum := -1;
  VmState := VS_RUN;
  Dummy := WinStartTimer(Hab, VmClient, 1, 50);
  Dummy := WinSetFocus(HWND_DESKTOP, VmClient);
  Tid := 0;
  If DosCreateThread(LongInt(@Tid), LongInt(@VmThread), 0, 0, 262144) <> 0 Then
  Begin
    VmState := VS_OFF;
    VmClose;
    Dummy := WinDestroyWindow(VmFrame);
  End;
  If MgrClient <> 0 Then Dummy := WinInvalidateRect(MgrClient, 0, 0);
End;

{ ==================================================================== }
{ Configuration d'une machine                                           }
{ ==================================================================== }

Procedure CfgClose;
Begin
  If CfgFrame <> 0 Then Dummy := WinDestroyWindow(CfgFrame);
  CfgFrame := 0;
  If MgrFrame <> 0 Then Dummy := WinEnableWindow(MgrFrame, 1);
End;

Function SafeName(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '-', '_'] Then R := R + S[K]
    Else If S[K] = ' ' Then R := R + '_';
  If R = '' Then R := 'MACHINE';
  SafeName := Copy(R, 1, 32);
End;

{ ---- types de systeme : distributions de GitHub (image ISO
  d'installation telechargee) et systemes fournis localement ---- }

Const
  NDist = 8;
  DistGit = 4;                        { 0 a 3 : telecharges de GitHub }

Function DistLabel(I : LongInt) : String;
Begin
  Case I Of
    0 : DistLabel := 'MSDOS-0 (t`el`echarger `a partir de GitHub)';
    1 : DistLabel := 'UNIX-0 (t`el`echarger `a partir de GitHub)';
    2 : DistLabel := 'OS2-Zero (t`el`echarger `a partir de GitHub)';
    3 : DistLabel := 'Pasdows95 (t`el`echarger `a partir de GitHub)';
    4 : DistLabel := 'DOS (fourni par vous localement)';
    5 : DistLabel := 'Windows (fourni par vous localement)';
    6 : DistLabel := 'Linux (fourni par vous localement)';
  Else
    DistLabel := 'Autre (fourni par vous localement)';
  End;
End;

Function DistName(I : LongInt) : String;
Begin
  Case I Of
    0 : DistName := 'MSDOS-0'; 1 : DistName := 'UNIX-0'; 2 : DistName := 'OS2-Zero'; 3 : DistName := 'Pasdows95';
    4 : DistName := 'DOS'; 5 : DistName := 'Windows'; 6 : DistName := 'Linux';
  Else
    DistName := 'Autre';
  End;
End;

{ processeur emule propose pour un type de systeme : le 8086 pour
  MSDOS-0, UNIX-0 (noyau 16 bits du PC 8086) et DOS ; le Pentium Pro
  pour OS2-Zero (pages de 4 Mo : CR4.PSE), Pasdows95 et Linux ; le 80386
  pour Windows et les autres }
Function DistCpu(I : LongInt) : LongInt;
Begin
  Case I Of
    0, 1, 4 : DistCpu := CPU_8086;
    2, 3, 6 : DistCpu := CPU_P6;
  Else
    DistCpu := CPU_80386;
  End;
End;

{ processeurs de la liste Processeur (0 : 8086, 1 : 80386, 2 : Pentium
  Pro) }
Function CpuLabel(C : LongInt) : String;
Begin
  If C = CPU_8086 Then CpuLabel := 'Intel 8086 (16 bits, 1 Mo)'
  Else If C = CPU_P6 Then CpuLabel := 'Intel Pentium Pro (32 bits)'
  Else CpuLabel := 'Intel 80386 (32 bits)';
End;

Function CpuIndex(C : LongInt) : LongInt;
Begin
  If C = CPU_8086 Then CpuIndex := 0 Else If C = CPU_P6 Then CpuIndex := 2 Else CpuIndex := 1;
End;

{ OSType de VirtualBox }
Function DistOs(I : LongInt) : String;
Begin
  Case I Of
    0, 4 : DistOs := 'DOS';
    2 : DistOs := 'OS2Warp3';
    3, 5 : DistOs := 'Windows95';
    6 : DistOs := 'Linux';
  Else
    DistOs := 'Other';
  End;
End;

{ depot de GitHub (gladir/...) et image ISO d'installation (branche main) }
Function DistRepo(I : LongInt) : String;
Begin
  Case I Of
    0 : DistRepo := 'MSDOS-0'; 1 : DistRepo := 'UNIX-0'; 2 : DistRepo := 'OS2-0'; 3 : DistRepo := 'Pasdows95';
  Else
    DistRepo := '';
  End;
End;

Function DistPath(I : LongInt) : String;
Begin
  Case I Of
    0 : DistPath := 'IMAGE/INSTALLCD.ISO';
    1 : DistPath := 'IMAGES/UNIX0-CD.ISO';
    2 : DistPath := 'IMAGE/OS2INST.ISO';
    3 : DistPath := 'IMAGE/INSTALL.ISO';
  Else
    DistPath := '';
  End;
End;

Function DistUrl(I : LongInt) : String;
Begin
  DistUrl := 'https://raw.githubusercontent.com/gladir/' + DistRepo(I) + '/main/' + DistPath(I);
End;

{ memoire (Mo) et disque dur (Mo) proposes }
Function DistMem(I : LongInt) : LongInt;
Begin
  If (I = 2) Or (I = 3) Then DistMem := 64 Else If I = 1 Then DistMem := 16 Else DistMem := 32;
End;

Function DistHd(I : LongInt) : LongInt;
Begin
  If (I = 2) Or (I = 3) Then DistHd := 512 Else DistHd := 64;
End;

{ type d'une machine existante }
Function DistOf(Var V : TVm) : LongInt;
Var K : LongInt; T : String;
Begin
  For K := 0 To DistGit - 1 Do
    If UpS(V.Distro) = UpS(DistName(K)) Then
    Begin
      DistOf := K;
      Exit;
    End;
  T := UpS(V.OsType);
  If Copy(T, 1, 3) = 'DOS' Then DistOf := 4
  Else If Copy(T, 1, 3) = 'WIN' Then DistOf := 5
  Else If (Copy(T, 1, 5) = 'LINUX') Or (Copy(T, 1, 6) = 'UBUNTU') Or (Copy(T, 1, 6) = 'DEBIAN') Then DistOf := 6
  Else DistOf := 7;
End;

{ ---- telechargement de l'image ISO (fenetre de progression) ---- }

Var
  DwFrame, DwClient, DwDist : LongInt;
  PendV : TVm;
  PendHd : String;                    { disque neuf a effacer si le telechargement echoue }
  DwBtn : LongInt;

Procedure CfgFinish(Var V : TVm; Start : Boolean);
Var I : LongInt;
Begin
  If Not VmSave(V) Then
  Begin
    Dummy := Ask('Impossible d''`ecrire ' + V.Vbox + '.', '`Emulateur PC', MB_OK Or MB_ERROR, MgrFrame);
    Exit;
  End;
  I := -1;
  If CfgEdit >= 0 Then
  Begin
    Vms[CfgEdit] := V;
    I := CfgEdit;
  End
  Else If NVm < MaxVm Then
  Begin
    Vms[NVm] := V;
    I := NVm;
    CurSel := NVm;
    Inc(NVm);
  End;
  RegSave;
  If MgrClient <> 0 Then
  Begin
    Dummy := WinPostMsg(MgrClient, WM_VMTITLE, 0, 0);
    Dummy := WinInvalidateRect(MgrClient, 0, 0);
  End;
  { installation : la machine demarre sur le CD-ROM telecharge }
  If Start And (I >= 0) And (VmFrame = 0) Then
  Begin
    CurSel := I;
    FillList;
    StartVm(I);
  End;
End;

Function MoStr(B : LongInt) : String;
Begin
  MoStr := IStr(B Div 1048576) + ',' + IStr(((B Mod 1048576) * 10) Div 1048576) + ' Mo';
End;

Procedure DwClose;
Begin
  If DwFrame <> 0 Then Dummy := WinDestroyWindow(DwFrame);
  DwFrame := 0; DwClient := 0;
  If MgrFrame <> 0 Then Dummy := WinEnableWindow(MgrFrame, 1);
End;

Procedure DwPaint(H : LongInt);
Var Rc : Array[0..3] Of LongInt; W, P, X : LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  RgbMode;
  FBar(0, 0, CW - 1, CH - 1, $CCCCCC);
  OutTxt(16, 12, Fr('T`el`echargement de ') + DistName(DwDist) + Fr(' `a partir de GitHub'), $000080, $CCCCCC);
  OutTxt(16, 36, 'Source : github.com/gladir/' + DistRepo(DwDist), $101010, $CCCCCC);
  OutTxt(16, 54, 'Fichier : ' + Copy(PendV.Cd, 1, 52), $101010, $CCCCCC);
  { barre de progression }
  W := CW - 32;
  Edge(16, 80, 16 + W, 102, $808080, $FFFFFF);
  FBar(17, 81, 15 + W, 101, $FFFFFF);
  P := 0;
  If DlTotal > 0 Then P := (DlDone Div 1024) * 1000 Div MaxI(1, DlTotal Div 1024);
  If P > 1000 Then P := 1000;
  X := ((W - 2) * P) Div 1000;
  If X > 0 Then FBar(17, 81, 17 + X - 1, 101, $2050A0);
  If DlState <= 1 Then S := Fr('Connexion `a GitHub...')
  Else
  Begin
    S := MoStr(DlDone);
    If DlTotal > 0 Then S := S + ' sur ' + MoStr(DlTotal) + ' (' + IStr(P Div 10) + ' %)';
    If DlRate > 0 Then S := S + ' - ' + IStr(DlRate Div 1024) + ' Ko/s';
  End;
  OutTxt(16, 110, S, $101010, $CCCCCC);
  OutTxt(16, 132, Fr('La machine d`emarrera ensuite sur ce CD-ROM pour l''installation.'), $404040, $CCCCCC);
  Dummy := WinEndPaint(Hps);
End;

Function DwProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var S : String;
Begin
  DwProc := 0;
  Case Msg0 Of
    WM_PAINT : DwPaint(H);
    WM_TIMER : Begin
                 If DlState = 3 Then
                 Begin
                   DwClose;
                   CfgFinish(PendV, True);
                 End
                 Else If DlState = 4 Then
                 Begin
                   S := DlErr;
                   DwClose;
                   If PendHd <> '' Then Dummy := DosDelete(Z(PendHd));
                   Dummy := Ask(Fr('Le t`el`echargement de ') + DistName(DwDist) + Fr(' a `echou`e : ') + S,
                                '`Emulateur PC', MB_OK Or MB_ERROR, MgrFrame);
                 End
                 Else If DlState = 5 Then
                 Begin
                   DwClose;
                   If PendHd <> '' Then Dummy := DosDelete(Z(PendHd));
                 End
                 Else Dummy := WinInvalidateRect(H, 0, 0);
               End;
    WM_COMMAND : If Lo16(Mp1) = ID_CANCEL Then DlAbort := 1;
    WM_CLOSE : DlAbort := 1;
  Else
    DwProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

Procedure ShowDl(D : LongInt);
Var Flg : LongInt;
Begin
  DwDist := D;
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER Or FCF_TASKLIST;
  DwClient := 0;
  DwFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('EMPCDL'), Z2(Fr('T`el`echargement - `Emulateur PC')),
                                0, 0, 0, LongInt(@DwClient));
  CenterFrame(DwFrame, 540, 200);
  CH := 200;
  DwBtn := Ctl(DwClient, WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, 540 - 110, 200 - 38, 90, 28, ID_CANCEL);
  If MgrFrame <> 0 Then Dummy := WinEnableWindow(MgrFrame, 0);
  DlStart(DistUrl(D), PendV.Cd);
  Dummy := WinStartTimer(Hab, DwClient, 2, 250);
End;

Procedure CfgOk;
Var V : TVm; Hd, Dir : String; Mb, Sel : LongInt; Git : Boolean;
Begin
  PendHd := '';
  V.Used := True;
  V.Name := CtlText(CName);
  If V.Name = '' Then
  Begin
    Dummy := Ask('Donnez un nom `a la machine.', '`Emulateur PC', MB_OK Or MB_ICONWARNING, CfgFrame);
    Exit;
  End;
  Sel := WinSendMsg(CType, LM_QUERYSELECTION, -1, 0);
  If (Sel < 0) Or (Sel >= NDist) Then Sel := 4;
  Git := (CfgEdit < 0) And (Sel < DistGit);
  V.OsType := DistOs(Sel);
  V.Distro := '';
  If Sel < DistGit Then V.Distro := DistName(Sel);
  { type inchange d'une machine existante : on garde son OSType }
  If (CfgEdit >= 0) And (Sel = DistOf(Vms[CfgEdit])) Then
  Begin
    V.OsType := Vms[CfgEdit].OsType;
    V.Distro := Vms[CfgEdit].Distro;
  End;
  If Git And (V.Name = Fr('Nouvelle machine')) Then V.Name := DistName(Sel);
  Case WinSendMsg(CCpu, LM_QUERYSELECTION, -1, 0) Of
    0 : V.Cpu := CPU_8086;
    2 : V.Cpu := CPU_P6;
  Else
    V.Cpu := CPU_80386;
  End;
  V.MemMb := SVal(CtlText(CMem));
  If Git And (V.MemMb = 32) Then V.MemMb := DistMem(Sel);
  { 8086 : 1 Mo d'adresses ; la valeur est gardee pour un passage au 80386 }
  If (V.Cpu = CPU_8086) And ((V.MemMb < 1) Or (V.MemMb > 128)) Then V.MemMb := 1;
  If (V.MemMb < 1) Or (V.MemMb > 128) Then
  Begin
    Dummy := Ask('La m`emoire vive doit `etre de 1 `a 128 Mo.', '`Emulateur PC', MB_OK Or MB_ICONWARNING, CfgFrame);
    Exit;
  End;
  Hd := CtlText(CHd);
  If CfgEdit >= 0 Then
  Begin
    V.Vbox := Vms[CfgEdit].Vbox; V.Uuid := Vms[CfgEdit].Uuid;
    V.Hd0Uuid := Vms[CfgEdit].Hd0Uuid; V.Hd1Uuid := Vms[CfgEdit].Hd1Uuid; V.CdUuid := Vms[CfgEdit].CdUuid;
    If UpS(Hd) <> UpS(Vms[CfgEdit].Hd0) Then V.Hd0Uuid := '';
  End
  Else
  Begin
    Dir := VmsDir;
    Dir := Dir + SafeName(V.Name);
    Dummy := DosCreateDir(Z(Dir), 0);
    V.Vbox := Dir + '\' + SafeName(V.Name) + '.VBOX';
    V.Uuid := ''; V.Hd0Uuid := ''; V.Hd1Uuid := ''; V.CdUuid := '';
    If FExists(V.Vbox) Then
    Begin
      Dummy := Ask('Une machine nomm`ee ' + V.Name + ' existe d`ej`a (' + V.Vbox + ').', '`Emulateur PC',
                   MB_OK Or MB_ICONWARNING, CfgFrame);
      Exit;
    End;
  End;
  { installation : un disque dur neuf s'il n'y en a pas }
  If Git And (Hd = '') Then Dummy := WinSendMsg(CNew, BM_SETCHECK, 1, 0);
  If WinSendMsg(CNew, BM_QUERYCHECK, 0, 0) <> 0 Then
  Begin
    Mb := SVal(CtlText(CSize));
    If Git And (Mb = 64) Then Mb := DistHd(Sel);
    If (Mb < 1) Or (Mb > 32768) Then Mb := 64;
    If Hd = '' Then Hd := DirOf(V.Vbox) + SafeName(V.Name) + '.VHD';
    If FExists(Hd) Then
    Begin
      Dummy := Ask('Le disque ' + Hd + ' existe d`ej`a.', '`Emulateur PC', MB_OK Or MB_ICONWARNING, CfgFrame);
      Exit;
    End;
    If Not VhdCreate(Hd, Mb) Then
    Begin
      Dummy := Ask('Impossible de cr`eer le disque ' + Hd + '.', '`Emulateur PC', MB_OK Or MB_ERROR, CfgFrame);
      Exit;
    End;
    PendHd := Hd;
  End
  Else If (Hd <> '') And Not FExists(Hd) Then
  Begin
    Dummy := Ask('Disque introuvable : ' + Hd, '`Emulateur PC', MB_OK Or MB_ICONWARNING, CfgFrame);
    Exit;
  End;
  V.Hd0 := Hd;
  V.Hd1 := CtlText(CHd2);
  V.Fd := CtlText(CFd);
  V.Cd := CtlText(CCd);
  If Copy(V.Cd, 1, 1) = '(' Then V.Cd := '';
  If (V.Cd <> '') And Not FExists(V.Cd) And Not Git Then
  Begin
    Dummy := Ask('Image de CD-ROM introuvable : ' + V.Cd, '`Emulateur PC', MB_OK Or MB_ICONWARNING, CfgFrame);
    Exit;
  End;
  If WinSendMsg(CBootFd, BM_QUERYCHECK, 0, 0) <> 0 Then V.BootFd := 1 Else V.BootFd := 0;
  If WinSendMsg(CBootCd, BM_QUERYCHECK, 0, 0) <> 0 Then V.BootCd := 1 Else V.BootCd := 0;
  If Git Then
  Begin
    { image ISO d'installation de GitHub dans le dossier de la machine }
    V.Cd := DirOf(V.Vbox) + NameOf(DistPath(Sel));
    V.BootCd := 1;
    CfgClose;
    If FExists(V.Cd) Then
    Begin
      CfgFinish(V, True);
      Exit;
    End;
    PendV := V;
    ShowDl(Sel);
    Exit;
  End;
  CfgClose;
  CfgFinish(V, False);
End;

{ type choisi dans la liste : pour une distribution de GitHub, nom,
  memoire, disque neuf et amorcage par le CD-ROM proposes }
Procedure CfgType;
Var Sel, K : LongInt; N : String; Std : Boolean;
Begin
  If CfgEdit >= 0 Then Exit;
  Sel := WinSendMsg(CType, LM_QUERYSELECTION, -1, 0);
  If (Sel >= 0) And (Sel < NDist) Then
  Begin
    Dummy := WinSendMsg(CCpu, LM_SELECTITEM, CpuIndex(DistCpu(Sel)), 1);
  End;
  If (Sel < 0) Or (Sel >= DistGit) Then Exit;
  N := CtlText(CName);
  Std := N = Fr('Nouvelle machine');
  For K := 0 To DistGit - 1 Do If N = DistName(K) Then Std := True;
  If Std Then SetText(CName, DistName(Sel));
  SetText(CMem, IStr(DistMem(Sel)));
  If CtlText(CHd) = '' Then
  Begin
    Dummy := WinSendMsg(CNew, BM_SETCHECK, 1, 0);
    SetText(CSize, IStr(DistHd(Sel)));
  End;
  Dummy := WinSendMsg(CBootCd, BM_SETCHECK, 1, 0);
  SetText(CCd, Fr('(image t`el`echarg`ee de GitHub)'));
End;

Function CfgProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  CfgProc := 0;
  Case Msg0 Of
    WM_PAINT : Begin
                 Hps := WinBeginPaint(H, 0, 0);
                 Dummy := WinQueryWindowRect(H, LongInt(@Rc));
                 Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
                 Dummy := WinEndPaint(Hps);
               End;
    WM_COMMAND : Case Lo16(Mp1) Of
                   ID_OK : CfgOk;
                   ID_CANCEL : CfgClose;
                 End;
    WM_CONTROL : If (Lo16(Mp1) = ID_TYPE) And (Hi16(Mp1) = 3) Then CfgType;
    WM_CLOSE : CfgClose;
  Else
    CfgProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

Procedure CfgLabel(S : String; Y : LongInt);
Begin
  Gray(Ctl(CfgClient, WC_STATIC, S, SS_TEXT, 16, Y + 3, 150, 20, 0));
End;

Function CfgEntry(S : String; Y, W, Id : LongInt) : LongInt;
Var E : LongInt;
Begin
  E := Ctl(CfgClient, WC_ENTRYFIELD, S, ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP, 172, Y, W, 24, Id);
  Dummy := WinSendMsg(E, EM_SETTEXTLIMIT, 250, 0);
  CfgEntry := E;
End;

Procedure ShowCfg(I : LongInt);
Var Flg, W, H, K : LongInt; V : TVm; T : String;
Begin
  If CfgFrame <> 0 Then Exit;
  CfgEdit := I;
  If I >= 0 Then V := Vms[I]
  Else
  Begin
    V.Name := 'Nouvelle machine'; V.OsType := 'DOS'; V.MemMb := 32; V.Hd0 := ''; V.Hd1 := ''; V.Fd := '';
    V.BootFd := 0; V.Cd := ''; V.BootCd := 0; V.Distro := ''; V.Cpu := DistCpu(4);
  End;
  If I >= 0 Then T := Fr('Configuration de ') + V.Name Else T := Fr('Nouvelle machine virtuelle');
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER Or FCF_TASKLIST;
  CfgClient := 0;
  CfgFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('EMPCCFG'), Z2(T), 0, 0, 0, LongInt(@CfgClient));
  W := 600; H := 416;
  CenterFrame(CfgFrame, W, H);
  CH := H;
  Gray(Ctl(CfgClient, WC_STATIC, 'G`en`eral', SS_GROUPBOX, 8, 4, W - 16, 74, 0));
  CfgLabel('Nom :', 24);
  CName := CfgEntry(V.Name, 24, 400, ID_NAME);
  CfgLabel('Type (OSType) :', 50);
  { liste deroulante : systemes de GitHub (image ISO d'installation
    telechargee) ou fournis localement }
  CType := Ctl(CfgClient, WC_COMBOBOX, '', CBS_DROPDOWNLIST Or WS_TABSTOP, 172, 50, 400, 24, ID_TYPE);
  For K := 0 To NDist - 1 Do Dummy := WinSendMsg(CType, LM_INSERTITEM, -1, Z(Fr(DistLabel(K))));
  If I >= 0 Then K := DistOf(V) Else K := 4;
  Dummy := WinSendMsg(CType, LM_SELECTITEM, K, 1);
  { Systeme : processeur emule et memoire }
  Gray(Ctl(CfgClient, WC_STATIC, 'Syst`eme', SS_GROUPBOX, 8, 82, W - 16, 56, 0));
  CfgLabel('Processeur :', 102);
  CCpu := Ctl(CfgClient, WC_COMBOBOX, '', CBS_DROPDOWNLIST Or WS_TABSTOP, 172, 102, 240, 24, ID_CPU);
  Dummy := WinSendMsg(CCpu, LM_INSERTITEM, -1, Z(Fr(CpuLabel(CPU_8086))));
  Dummy := WinSendMsg(CCpu, LM_INSERTITEM, -1, Z(Fr(CpuLabel(CPU_80386))));
  Dummy := WinSendMsg(CCpu, LM_INSERTITEM, -1, Z(Fr(CpuLabel(CPU_P6))));
  Dummy := WinSendMsg(CCpu, LM_SELECTITEM, CpuIndex(V.Cpu), 1);
  Gray(Ctl(CfgClient, WC_STATIC, 'M`emoire (Mo) :', SS_TEXT, 420, 105, 104, 20, 0));
  CMem := CfgEntry(IStr(V.MemMb), 102, 60, ID_MEM);
  Dummy := WinSetWindowPos(CMem, 0, 526, CH - 102 - 24, 58, 24, SWP_MOVE Or SWP_SIZE);
  Gray(Ctl(CfgClient, WC_STATIC, 'Stockage', SS_GROUPBOX, 8, 144, W - 16, 222, 0));
  CfgLabel('Disque dur 0 :', 160);
  CHd := CfgEntry(V.Hd0, 160, 400, ID_HD);
  CNew := Ctl(CfgClient, WC_BUTTON, 'Nouveau disque ~dynamique (VHD) de', BS_AUTOCHECKBOX Or WS_TABSTOP,
              172, 188, 330, 22, ID_NEWHD);
  Gray(CNew);
  CSize := CfgEntry('64', 188, 60, ID_HDSZ);
  Dummy := WinSetWindowPos(CSize, 0, 506, CH - 188 - 24, 60, 24, SWP_MOVE Or SWP_SIZE);
  Gray(Ctl(CfgClient, WC_STATIC, 'Mo', SS_TEXT, 570, 191, 24, 20, 0));
  CfgLabel('Disque dur 1 :', 218);
  CHd2 := CfgEntry(V.Hd1, 218, 400, ID_HD2);
  CfgLabel('Disquette (A:) :', 246);
  CFd := CfgEntry(V.Fd, 246, 400, ID_FD);
  CfgLabel('CD-ROM (ISO) :', 274);
  CCd := CfgEntry(V.Cd, 274, 400, 29);
  CBootFd := Ctl(CfgClient, WC_BUTTON, '~Amorcer d''abord la disquette', BS_AUTOCHECKBOX Or WS_TABSTOP, 172, 304, 300, 22, 28);
  Gray(CBootFd);
  If V.BootFd <> 0 Then Dummy := WinSendMsg(CBootFd, BM_SETCHECK, 1, 0);
  CBootCd := Ctl(CfgClient, WC_BUTTON, 'Amorcer d''abord le ~CD-ROM', BS_AUTOCHECKBOX Or WS_TABSTOP, 172, 330, 300, 22, 30);
  Gray(CBootCd);
  If V.BootCd <> 0 Then Dummy := WinSendMsg(CBootCd, BM_SETCHECK, 1, 0);
  Dummy := Ctl(CfgClient, WC_BUTTON, 'OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, W - 210, H - 38, 90, 28, ID_OK);
  Dummy := Ctl(CfgClient, WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, W - 110, H - 38, 90, 28, ID_CANCEL);
  If MgrFrame <> 0 Then Dummy := WinEnableWindow(MgrFrame, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, CName);
End;

{ ==================================================================== }
{ Gestionnaire (fenetre principale)                                     }
{ ==================================================================== }

Const
  TbH = 44;

Var
  MgrW, MgrH, ListW : LongInt;

Procedure FillList;
Var K : LongInt; S : String;
Begin
  If ListBox = 0 Then Exit;
  Dummy := WinSendMsg(ListBox, LM_DELETEALL, 0, 0);
  For K := 0 To NVm - 1 Do
  Begin
    S := Vms[K].Name;
    If (VmFrame <> 0) And (K = CurVm) Then S := S + Fr(' (en fonction)');
    Dummy := WinSendMsg(ListBox, LM_INSERTITEM, -1, Z(S));
  End;
  If (CurSel >= 0) And (CurSel < NVm) Then Dummy := WinSendMsg(ListBox, LM_SELECTITEM, CurSel, 1);
End;

{ icone d'ordinateur (ecran et clavier) }
Procedure DrawPc(X, Y : LongInt; On : Boolean);
Begin
  FBar(X, Y, X + 39, Y + 29, $404040);
  If On Then FBar(X + 3, Y + 3, X + 36, Y + 25, $108020) Else FBar(X + 3, Y + 3, X + 36, Y + 25, $203070);
  FBar(X + 6, Y + 6, X + 20, Y + 8, $C0C0C0);
  FBar(X + 16, Y + 30, X + 23, Y + 33, $404040);
  FBar(X + 6, Y + 34, X + 33, Y + 37, $606060);
End;

Procedure Section(Y : LongInt; T : String);
Begin
  FBar(ListW + 20, Y, MgrW - 12, Y + 19, $2050A0);
  OutTxt(ListW + 28, Y + 2, Fr(T), $FFFFFF, $2050A0);
End;

Procedure Field(Y : LongInt; L, V : String);
Begin
  OutTxt(ListW + 30, Y, Fr(L), $303030, $E8E8E8);
  OutTxt(ListW + 190, Y, Copy(V, 1, (MgrW - ListW - 210) Div 8), $101010, $E8E8E8);
End;

Function MethodLong(M : LongInt) : String;
Begin
  Case M Of
    VXM_EMU : MethodLong := '`Emulation en Pascal';
    VXM_SVM : MethodLong := 'AMD-V (SVM) avec NPT';
    VXM_VMX : MethodLong := 'Intel VT-x avec EPT';
  Else
    MethodLong := 'Mode virtuel 8086 (plan B)';
  End;
End;

Procedure MgrPaint(H : LongInt);
Var Rc : Array[0..3] Of LongInt; Y, Best : LongInt; V : TVm; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  RgbMode;
  FBar(0, 0, CW - 1, TbH - 1, $CCCCCC);
  Edge(0, TbH - 2, CW - 1, TbH - 1, $808080, $FFFFFF);
  FBar(0, TbH, ListW + 11, CH - 1, $CCCCCC);
  FBar(ListW + 12, TbH, CW - 1, CH - 1, $E8E8E8);
  Edge(ListW + 12, TbH + 6, CW - 7, CH - 7, $808080, $FFFFFF);
  Best := KrnVirt(VX_INFO, 0, 0);
  If (CurSel < 0) Or (CurSel >= NVm) Then
  Begin
    OutTxt(ListW + 30, TbH + 30, Fr('Bienvenue dans l''`Emulateur PC !'), $000080, $E8E8E8);
    { lignes courtes : la fenetre tient dans un ecran de 640 x 480 }
    OutTxt(ListW + 30, TbH + 60, Fr('Cr`eez une machine (Nouvelle) ou copiez'), $101010, $E8E8E8);
    OutTxt(ListW + 30, TbH + 78, Fr('une machine de VirtualBox (.vbox, .vhd,'), $101010, $E8E8E8);
    OutTxt(ListW + 30, TbH + 96, Fr('.vdi) dans le dossier ') + Copy(VmsDir, 1, Length(VmsDir) - 1) + '.', $101010, $E8E8E8);
    OutTxt(ListW + 30, TbH + 128, Fr('Processeurs `emul`es en Pascal :'), $101010, $E8E8E8);
    OutTxt(ListW + 30, TbH + 146, Fr('Intel 8086, Intel 80386 ou'), $101010, $E8E8E8);
    OutTxt(ListW + 30, TbH + 164, Fr('Intel Pentium Pro.'), $101010, $E8E8E8);
  End
  Else
  Begin
    V := Vms[CurSel];
    DrawPc(ListW + 30, TbH + 18, (VmFrame <> 0) And (CurSel = CurVm));
    OutTxt(ListW + 84, TbH + 20, V.Name, $000080, $E8E8E8);
    If (VmFrame <> 0) And (CurSel = CurVm) Then S := 'En fonction' Else S := '`Eteinte';
    OutTxt(ListW + 84, TbH + 38, Fr(S), $101010, $E8E8E8);
    Y := TbH + 66;
    Section(Y, 'G`en`eral'); Y := Y + 24;
    Field(Y, 'Nom :', V.Name); Y := Y + 18;
    If V.Distro <> '' Then S := V.Distro + ' (' + V.OsType + ')' Else S := V.OsType;
    Field(Y, 'Syst`eme :', S); Y := Y + 22;
    Section(Y, 'Syst`eme'); Y := Y + 24;
    Field(Y, 'Processeur :', Fr(CpuLabel(V.Cpu))); Y := Y + 18;
    If V.Cpu = CPU_8086 Then S := '640 Ko (1 Mo d''adresses)' Else S := IStr(V.MemMb) + ' Mo';
    Field(Y, 'M`emoire vive :', S); Y := Y + 18;
    If V.BootCd <> 0 Then S := 'CD-ROM, disque dur'
    Else If V.BootFd <> 0 Then S := 'Disquette, disque dur' Else S := 'Disque dur, disquette';
    Field(Y, 'Ordre d''amor`cage :', S); Y := Y + 18;
    Field(Y, 'Moteur :', Fr(MethodLong(Best))); Y := Y + 22;
    Section(Y, 'Stockage'); Y := Y + 24;
    If V.Hd0 <> '' Then S := NameOf(V.Hd0) + ' (' + DiskFmt(V.Hd0) + ')' Else S := Fr('vide');
    Field(Y, 'IDE primaire 0 :', S); Y := Y + 18;
    If V.Hd1 <> '' Then Begin Field(Y, 'IDE primaire 1 :', NameOf(V.Hd1)); Y := Y + 18; End;
    If V.Cd <> '' Then Begin Field(Y, 'IDE secondaire 0 :', NameOf(V.Cd) + ' (CD-ROM)'); Y := Y + 18; End;
    If V.Fd <> '' Then S := NameOf(V.Fd) Else S := Fr('vide');
    Field(Y, 'Disquette :', S); Y := Y + 22;
    Section(Y, 'Fichier'); Y := Y + 24;
    Field(Y, '', Copy(V.Vbox, 1, 40));
  End;
  Dummy := WinEndPaint(Hps);
End;

Procedure MgrCommand(Id : LongInt);
Var S : String; K : LongInt;
Begin
  Case Id Of
    CM_NEW, ID_BNEW : ShowCfg(-1);
    CM_SETTINGS, ID_BSET : If (CurSel >= 0) And (CurSel < NVm) Then
                           Begin
                             If (VmFrame <> 0) And (CurSel = CurVm) Then
                               Dummy := Ask('`Eteignez la machine avant de la configurer.', '`Emulateur PC',
                                            MB_OK Or MB_ICONWARNING, MgrFrame)
                             Else ShowCfg(CurSel);
                           End;
    CM_START, ID_BSTART : StartVm(CurSel);
    CM_INFO, ID_BINFO : ShowInfo;
    CM_REMOVE, ID_BDEL :
      If (CurSel >= 0) And (CurSel < NVm) And Not ((VmFrame <> 0) And (CurSel = CurVm)) Then
        If Ask('Retirer la machine ' + Vms[CurSel].Name + ' de la liste ? (ses fichiers sont gard`es)',
               '`Emulateur PC', MB_YESNO Or MB_ICONQUESTION, MgrFrame) = MBID_YES Then
        Begin
          For K := CurSel To NVm - 2 Do Vms[K] := Vms[K + 1];
          Dec(NVm);
          If CurSel >= NVm Then CurSel := NVm - 1;
          IniWrite('Machine' + IStr(NVm), '');
          RegSave;
          FillList;
          Dummy := WinInvalidateRect(MgrClient, 0, 0);
        End;
    CM_REFRESH : Begin ScanDir(VmsDir, 0); RegSave; FillList; Dummy := WinInvalidateRect(MgrClient, 0, 0); End;
    CM_ADD : Begin
               S := Copy(VmsDir, 1, Length(VmsDir) - 1);
               Dummy := Ask('Copiez le fichier .vbox (et ses disques) ou un disque .vhd/.vdi dans le dossier ' +
                            S + ' puis choisissez Machine > Actualiser : la machine est ajout`ee.',
                            'Ajouter une machine', MB_OK Or MB_INFORMATION, MgrFrame);
             End;
    CM_QUIT : Dummy := WinPostMsg(MgrClient, WM_QUIT, 0, 0);
    CM_HELP : Begin
                LClr;
                LLine(Fr('L''`Emulateur PC ex`ecute des machines de VirtualBox (.vbox, .vhd, .vdi)'));
                LLine(Fr('sur un processeur Intel 8086, 80386 ou Pentium Pro `emul`e en Pascal.'));
                LLine('');
                LLine(Fr('- Nouvelle : cr`ee une machine (et au besoin un disque VHD dynamique).'));
                LLine(Fr('- Configuration : processeur, m`emoire, disques, ordre d''amor`cage.'));
                LLine(Fr('- 8086 : 1 Mo, mode r`eel seulement (DOS, programmes du PC/XT).'));
                LLine(Fr('- 80386 : modes r`eel, prot`eg`e et V86, pagination (Windows 3.x...).'));
                LLine(Fr('- Pentium Pro : 80486 et Pentium Pro, pages de 4 Mo (OS2-Zero, Pasdows95).'));
                LLine(Fr('- D`emarrer : ouvre la fen`etre de la machine ; le clavier y est remis `a l''invite.'));
                LLine(Fr('- Machine > Information de la machine : processeur `emul`e et compteurs.'));
                LLine('');
                LLine(Fr('Les machines de ') + VmsDir + Fr(' sont trouv`ees au d`emarrage (Machine > Actualiser).'));
                Dummy := LMsgBox(Fr('Aide de l''`Emulateur PC'), MB_OK Or MB_INFORMATION, MgrFrame);
              End;
    CM_ABOUT : VmCommand(CM_ABOUT);
  End;
End;

Function MgrProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var N : LongInt;
Begin
  MgrProc := 0;
  Case Msg0 Of
    WM_PAINT : MgrPaint(H);
    WM_COMMAND : MgrCommand(Lo16(Mp1));
    WM_CONTROL : If Lo16(Mp1) = ID_LIST Then
                 Begin
                   N := WinSendMsg(ListBox, LM_QUERYSELECTION, -1, 0);
                   If (N >= 0) And (N < NVm) And (N <> CurSel) Then
                   Begin
                     CurSel := N;
                     Dummy := WinInvalidateRect(H, 0, 0);
                   End;
                   If Hi16(Mp1) = 5 Then StartVm(CurSel);
                 End;
    WM_VMTITLE : FillList;
    WM_CLOSE : Begin
                 If VmFrame <> 0 Then
                 Begin
                   If Ask('Une machine est en fonction. L''`eteindre et quitter ?', '`Emulateur PC',
                          MB_YESNO Or MB_ICONQUESTION, MgrFrame) <> MBID_YES Then Exit;
                   VmReqStop := 1;
                   N := 0;
                   While (VmState <> VS_OFF) And (N < 300) Do
                   Begin
                     Dummy := DosSleep(10);
                     Inc(N);
                   End;
                 End;
                 Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
               End;
  Else
    MgrProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

Procedure ShowManager;
Var Flg, H0, H1, M : LongInt;
Begin
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  MgrClient := 0;
  MgrFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('EMPCMAIN'), Z2(Fr('`Emulateur PC')), 0, 0, 0,
                                 LongInt(@MgrClient));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1000, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle machine...');
  MItem(MIS_TEXT, 0, CM_ADD, '~Ajouter une machine...');
  MItem(MIS_TEXT, 0, CM_REMOVE, '~Retirer la machine');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 5);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1100, '~Machine');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_START, '~D`emarrer');
  MItem(MIS_TEXT, 0, CM_SETTINGS, '~Configuration...');
  MItem(MIS_TEXT, 0, CM_REFRESH, '~Actualiser');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_INFO, '~Information de la machine...');
  MenuClose(H1, 5);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1300, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_HELP, '~Aide de l''`Emulateur PC');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de l''`Emulateur PC');
  MenuClose(H1, 2);
  MenuClose(H0, 3);
  M := WinCreateMenu(MgrFrame, LongInt(@MenuT));
  { ecran de 640 x 480 : fenetre et boutons plus etroits }
  If WinQuerySysValue(HWND_DESKTOP, 20) < 800 Then
  Begin
    MgrW := 624; MgrH := 400; ListW := 170;
  End
  Else
  Begin
    MgrW := 780; MgrH := 470; ListW := 250;
  End;
  CenterFrame(MgrFrame, MgrW, MgrH);
  CH := MgrH;
  BtnNew := Ctl(MgrClient, WC_BUTTON, '~Nouvelle', BS_PUSHBUTTON, 8, 8, 90, 28, ID_BNEW);
  BtnSet := Ctl(MgrClient, WC_BUTTON, '~Configuration', BS_PUSHBUTTON, 104, 8, 120, 28, ID_BSET);
  BtnDel := Ctl(MgrClient, WC_BUTTON, '~Retirer', BS_PUSHBUTTON, 230, 8, 80, 28, ID_BDEL);
  BtnStart := Ctl(MgrClient, WC_BUTTON, '~D`emarrer', BS_PUSHBUTTON, 316, 8, 90, 28, ID_BSTART);
  If MgrW < 700 Then
    BtnInfo := Ctl(MgrClient, WC_BUTTON, '~Information', BS_PUSHBUTTON, 412, 8, 110, 28, ID_BINFO)
  Else
    BtnInfo := Ctl(MgrClient, WC_BUTTON, '~Information de la machine', BS_PUSHBUTTON, 412, 8, 250, 28, ID_BINFO);
  ListBox := Ctl(MgrClient, WC_LISTBOX, '', WS_TABSTOP, 8, TbH + 6, ListW, MgrH - TbH - 14, ID_LIST);
  FillList;
  Dummy := WinSetFocus(HWND_DESKTOP, ListBox);
End;

{ ==================================================================== }
{ Essais (/TEST)                                                        }
{ ==================================================================== }

Function ScreenLine(R : LongInt) : String;
Var S : String; C, V : LongInt;
Begin
  S := '';
  For C := 0 To 79 Do
  Begin
    V := GB($B8000 + (R * 80 + C) * 2);
    If (V >= 32) And (V < 127) Then S := S + Chr(V) Else S := S + ' ';
  End;
  ScreenLine := TrimS(S);
End;

Procedure RunTests;
Var Ok, N, K, T0, Best, E : LongInt; V : TVm; Err, S : String; Key : Boolean;
Begin
  Ok := 0; N := 0;
  LoadFonts;
  Best := KrnVirt(VX_INFO, LongInt(@Info), 0);
  Log('EMULPC : methode ' + MethodName(Best) + ', ' + GetZ(LongInt(@Info) + 161) + ', drapeaux ' + Hex(Info[2], 4));
  { 1 : disque VHD dynamique cree, secteur d'amorce ecrit (allocation d'un bloc) }
  Inc(N);
  Dummy := DosDelete(Z('D:\VXTEST.VHD'));
  If VhdCreate('D:\VXTEST.VHD', 16) And DkOpen(0, 'D:\VXTEST.VHD') Then
  Begin
    ZeroB(LongInt(@SecBuf), 512);
    For K := 0 To 511 Do SecBuf[K] := 0;
    T0 := 0;
    For E := 1 To 3 Do
    Begin
    If E = 1 Then S := TBoot1 Else If E = 2 Then S := TBoot2 Else S := TBoot3;
    K := 1;
    While K < Length(S) Do
    Begin
      SecBuf[T0 + (K - 1) Div 2] := (Pos(S[K], '0123456789ABCDEF') - 1) * 16 + Pos(S[K + 1], '0123456789ABCDEF') - 1;
      K := K + 2;
    End;
    T0 := T0 + Length(S) Div 2;
    End;
    SecBuf[510] := $55; SecBuf[511] := $AA;
    If DkWriteSec(0, 0, LongInt(@SecBuf)) Then
    Begin
      For K := 0 To 511 Do SecBuf[K] := $5A;
      If DkWriteSec(0, 1, LongInt(@SecBuf)) Then
      Begin
        DkClose(0);
        If DkOpen(0, 'D:\VXTEST.VHD') And DkReadSec(0, 1, LongInt(@SecBuf)) And (SecBuf[0] = $5A) Then
        Begin
          Inc(Ok);
          Log('EMULPC : TEST1 VHD dynamique ' + IStr(DkSect[0] Div 2048) + ' Mo, CHS ' + IStr(DkCyl[0]) + '/' +
              IStr(DkHeads[0]) + '/' + IStr(DkSpt[0]) + ', blocs ' + IStr(DkNBlk[0]));
        End;
      End;
    End;
  End;
  DkCloseAll;
  { 2 : fichier .vbox ecrit puis relu }
  Inc(N);
  V.Used := True; V.Name := 'Essai DOS'; V.OsType := 'DOS'; V.MemMb := 4; V.Hd0 := 'D:\VXTEST.VHD'; V.Hd1 := '';
  V.Fd := ''; V.BootFd := 0; V.Uuid := ''; V.Hd0Uuid := ''; V.Hd1Uuid := ''; V.Vbox := 'D:\VXTEST.VBOX';
  V.Cd := ''; V.CdUuid := ''; V.BootCd := 0; V.Distro := ''; V.Cpu := CPU_8086;
  If VmSave(V) And VmLoad('D:\VXTEST.VBOX', Vms[0]) Then
    If (Vms[0].Name = 'Essai DOS') And (Vms[0].MemMb = 4) And (UpS(Vms[0].Hd0) = 'D:\VXTEST.VHD') And
       (Vms[0].Cpu = CPU_8086) Then
    Begin
      Inc(Ok);
      Log('EMULPC : TEST2 .vbox ' + Vms[0].Name + ' ' + IStr(Vms[0].MemMb) + ' Mo ' + Vms[0].Hd0);
    End;
  NVm := 1;
  Vms[0].Cpu := CPU_80386;
  { 3 : amorcage de l'invite, BIOS, minuterie, clavier, mode 13h (80386) }
  Inc(N);
  If VmOpen(0, Err) Then
  Begin
    Log('EMULPC : machine creee, ' + MethodName(VmMethod) + ', memoire ' + Hex(GMem, 8));
    T0 := NowMs; Key := False;
    While (VmHalted = 0) And (NowMs - T0 < 30000) Do
    Begin
      VmStep;
      If (Pos('R', DbgLine) > 0) And (Err = '') Then Err := ScreenLine(3);
      If Not Key And (Pos('T', DbgLine) > 0) Then
      Begin
        KbKey($1E); KbKey($9E);
        Key := True;
      End;
    End;
    Log('EMULPC : invite "' + DbgLine + '" ' + IStr(VmExits) + ' sorties, ' + IStr(VmIrqs) + ' interruptions');
    Log('EMULPC : ecran "' + Err + '" / "' + ScreenLine(0) + '"');
    If VmMsg <> '' Then Log('EMULPC : ' + VmMsg);
    If ((DbgLine = 'RWTaGXA.') Or ((VmMethod = VXM_V86) And (DbgLine = 'RWTaGX-.'))) And (Err = 'Machine virtuelle : amorcage du disque') And
       (ScreenLine(0) = 'Essai termine.') Then
    Begin
      Inc(Ok);
      Log('EMULPC : TEST3 invite R(lecture) W(ecriture) T(minuterie) a(clavier) G(mode 13h) X(INT 15h) A(ligne A20)');
    End;
    { 4 : information de la machine }
    Inc(N);
    BuildInfo;
    If (InfoN > 10) And (Info[12] = VmMethod) And (Info[17] > 0) Then
    Begin
      Inc(Ok);
      Log('EMULPC : TEST4 information ' + IStr(InfoN) + ' lignes, ' + IStr(Info[17]) + ' sorties du noyau');
    End;
    VmClose;
  End
  Else Log('EMULPC : machine non creee : ' + Err);
  { 5 : ecriture de l'invite conservee dans le VHD }
  Inc(N);
  If DkOpen(0, 'D:\VXTEST.VHD') And DkReadSec(0, 3000, LongInt(@SecBuf)) Then
    If (SecBuf[0] = $34) And (SecBuf[1] = $12) Then
    Begin
      Inc(Ok);
      Log('EMULPC : TEST5 secteur 3000 ecrit par l''invite relu');
    End;
  DkCloseAll;
  { 6 : processeur 8086 (jeu d'instructions, drapeaux, repli a 1 Mo) }
  Inc(N);
  If DkOpen(0, 'D:\VXTEST.VHD') Then
  Begin
    For K := 0 To 511 Do SecBuf[K] := 0;
    S := TBoot86;
    K := 1;
    While K < Length(S) Do
    Begin
      SecBuf[(K - 1) Div 2] := (Pos(S[K], '0123456789ABCDEF') - 1) * 16 + Pos(S[K + 1], '0123456789ABCDEF') - 1;
      K := K + 2;
    End;
    SecBuf[510] := $55; SecBuf[511] := $AA;
    If DkWriteSec(0, 0, LongInt(@SecBuf)) Then ;
  End;
  DkCloseAll;
  Vms[0].Cpu := CPU_8086;
  If VmOpen(0, Err) Then
  Begin
    T0 := NowMs;
    While (VmHalted = 0) And (Pos('.', DbgLine) = 0) And (NowMs - T0 < 20000) Do VmStep;
    Log('EMULPC : 8086 "' + DbgLine + '" ' + IStr(XInsCnt) + ' instructions');
    If DbgLine = '123456.' Then
    Begin
      Inc(Ok);
      Log('EMULPC : TEST6 8086 : PUSHF F000h, 61h = JNO, PUSH SP, SHL de 33, repli a 1 Mo, 640 Ko');
    End;
    VmClose;
  End;
  Log('EMULPC : ' + IStr(Ok) + '/' + IStr(N) + ' essais reussis');
End;

{ diagnostic : demarrer un disque sans fenetre (/BOOTTEST:disque), taper
  /KEYS:texte apres /WAIT:n secondes, puis journal de l'ecran sur COM1 }
Var
  BootHd : String;
  BootHdMb, BootMem, BootRun, NewDlg, BootCpu : LongInt;
  BootShot : String;

{ ecran de l'invite dans un fichier BMP de 8 bits (essais) }
Procedure ShotBmp(Path : String);
Var H, Pos, Sz, Off : LongInt; Hd : Array[0..53] Of Byte; S : String;
Begin
  InitBmi;
  RenderScreen;
  ScrH := DispH;
  If UpS(Path) = 'COM' Then
  Begin
    { image brute sur COM1 : en-tete puis lignes hexadecimales }
    Log('SHOT ' + IStr(SW_) + ' ' + IStr(ScrH));
    For Pos := 0 To 255 Do
      Log('PAL ' + Hex(RdB(LongInt(@Bmi) + 16 + Pos * 4 + 2), 2) + Hex(RdB(LongInt(@Bmi) + 16 + Pos * 4 + 1), 2) +
          Hex(RdB(LongInt(@Bmi) + 16 + Pos * 4), 2));
    For Sz := 0 To ScrH - 1 Do
    Begin
      { ligne Sz depuis le haut }
      Off := (SH_ - 1 - Sz) * SW_;
      For H := 0 To 7 Do
      Begin
        S := 'PIX ' + IStr(Sz) + ' ';
        For Pos := 0 To 79 Do S := S + Hex(Fb[Off + H * 80 + Pos], 2);
        Log(S);
      End;
    End;
    Exit;
  End;
  H := FCreate(Path);
  If H < 0 Then Exit;
  Off := 54 + 1024;
  Sz := Off + SW_ * ScrH;
  FillChar(Hd, SizeOf(Hd), 0);
  Hd[0] := Ord('B'); Hd[1] := Ord('M');
  WrL(LongInt(@Hd) + 2, Sz); WrL(LongInt(@Hd) + 10, Off);
  WrL(LongInt(@Hd) + 14, 40); WrL(LongInt(@Hd) + 18, SW_); WrL(LongInt(@Hd) + 22, ScrH);
  WrW(LongInt(@Hd) + 26, 1); WrW(LongInt(@Hd) + 28, 8); WrL(LongInt(@Hd) + 34, SW_ * ScrH);
  Pos := 0;
  If FWrite(H, Pos, LongInt(@Hd), 54) Then ;
  { palette : celle du BITMAPINFO de PM (bleu, vert, rouge, 0) }
  If FWrite(H, 54, LongInt(@Bmi) + 16, 1024) Then ;
  { lignes du bas vers le haut : les ScrH lignes du haut de l'image }
  If FWrite(H, Off, LongInt(@Fb) + (SH_ - ScrH) * SW_, SW_ * ScrH) Then ;
  Dummy := DosClose(H);
End;

Procedure BootTest(Path, Keys : String; Wait : LongInt);
Var T0, K, Step, LastT : LongInt; Err, S : String;
Begin
  LoadFonts;
  Vms[0].Used := True; Vms[0].Name := BaseOf(Path); Vms[0].OsType := 'DOS'; Vms[0].Hd0 := Path; Vms[0].Hd1 := '';
  Vms[0].Fd := ''; Vms[0].BootFd := 0; Vms[0].Vbox := '';
  Vms[0].Cd := ''; Vms[0].CdUuid := ''; Vms[0].BootCd := 0; Vms[0].Distro := ''; Vms[0].Cpu := BootCpu;
  NVm := 1;
  Vms[0].MemMb := BootMem;
  If ExtOf(Path) = 'ISO' Then
  Begin
    { CD-ROM d'installation : amorce par le CD, disque dur /HD: (cree par
      /HDMB:n s'il n'existe pas) }
    Vms[0].Cd := Path; Vms[0].BootCd := 1; Vms[0].Hd0 := BootHd;
    If (BootHd <> '') And Not FExists(BootHd) And (BootHdMb > 0) Then
      If Not VhdCreate(BootHd, BootHdMb) Then Log('EMULPC : impossible de creer ' + BootHd);
  End
  Else
  Begin
    { image de disquette (taille d'une disquette de 360 Ko a 2,88 Mo) :
      amorce par la disquette A:, disque dur /HD: }
    T0 := FOpen(Path, False);
    K := -1;
    If T0 >= 0 Then
    Begin
      K := FSize(T0);
      Dummy := DosClose(T0);
    End;
    If (K = 368640) Or (K = 737280) Or (K = 1228800) Or (K = 1474560) Or (K = 2949120) Then
    Begin
      Vms[0].Fd := Path; Vms[0].BootFd := 1; Vms[0].Hd0 := BootHd;
    End;
  End;
  If Not VmOpen(0, Err) Then
  Begin
    Log('EMULPC : ' + Err);
    Exit;
  End;
  If Vms[0].Cd <> '' Then
    Log('EMULPC : CD-ROM ' + Path + ' (' + IStr(DkSect[DkCd] Div 4) + ' secteurs, El Torito ' + IStr(CdEmu) +
        ', image ' + IStr(CdBootLba) + ', ' + IStr(CdBootCnt) + ' secteurs en ' + Hex(CdLoadSeg, 4) + 'h)');
  If DkH[0] >= 0 Then
    Log('EMULPC : ' + DkPath[0] + ' (' + DkFmt[0] + ', ' + IStr(DkSect[0] Div 2048) + ' Mo, CHS ' + IStr(DkCyl[0]) + '/' +
        IStr(DkHeads[0]) + '/' + IStr(DkSpt[0]) + ') par ' + MethodName(VmMethod));
  If DkH[2] >= 0 Then Log('EMULPC : disquette ' + DkPath[2] + ' (' + IStr(DkSect[2] Div 2) + ' Ko) par ' +
                          MethodName(VmMethod));
  T0 := NowMs; Step := 0; LastT := T0;
  While (NowMs - T0 < (Wait + BootRun) * 1000) And (VmReqStop = 0) Do
  Begin
    VmStep;
    If NowMs - LastT >= 5000 Then
    Begin
      { une ligne toutes les 5 secondes : progression de l'invite }
      LastT := NowMs;
      Log('EMULPC t=' + IStr((LastT - T0) Div 1000) + ' s : ' + IStr(XInsCnt) + ' instructions, ' + Hex(XSel[XCS], 4) +
          ':' + Hex(XIp, 8) + ' CR0 ' + Hex(XCr0, 8) + ' exc ' + IStr(XExcCnt) + ' E9 "' + Copy(DbgLine, 1, 40) + '"');
    End;
    If (Step = 0) And (NowMs - T0 > Wait * 1000) Then
    Begin
      TypeText(Keys);
      Step := 1;
    End;
  End;
  Log('EMULPC : ' + IStr(XInsCnt) + ' instructions en ' + IStr(NowMs - T0) + ' ms, ' + IStr(XExcCnt) +
      ' exceptions, CR0 ' + Hex(XCr0, 8) + ', CS:EIP ' + Hex(XSel[XCS], 4) + ':' + Hex(XIp, 8));
  Log('EMULPC : ' + IStr(VmExits) + ' sorties, ' + IStr(VmIrqs) + ' interruptions, ' + IStr(VmSvc) +
      ' services, ' + IStr(MmioCnt) + ' instructions VGA emulees, disque ' + IStr(DkReads[0]) + ' lectures ' +
      IStr(DkWrites[0]) + ' ecritures, CD ' +
      IStr(DkReads[DkCd] + DkReads[DkEmu]) + ' lectures, mode ' + Hex(BdaB($49), 2));
  If VmMsg <> '' Then Log('EMULPC : ' + VmMsg);
  { dernieres exceptions de l'invite : vecteur, CS:EIP, code d'erreur }
  S := '';
  For K := MaxI(0, XExLogN - 8) To XExLogN - 1 Do
    S := S + ' ' + Hex(XExLog[(K And 15) * 4], 2) + '@' + Hex(XExLog[(K And 15) * 4 + 1], 4) + ':' +
         Hex(XExLog[(K And 15) * 4 + 2], 8) + '/' + Hex(XExLog[(K And 15) * 4 + 3], 4);
  If S <> '' Then Log('EMULPC : exceptions' + S);
  If BootShot <> '' Then ShotBmp(BootShot);
  If DbgLine <> '' Then Log('EMULPC : port E9h "' + DbgLine + '"');
  S := '';
  For K := 0 To 255 Do If SvcCnt[K] > 0 Then S := S + ' ' + Hex(K, 2) + 'h:' + IStr(SvcCnt[K]);
  Log('EMULPC : services' + S);
  S := '';
  For K := 0 To 1023 Do If (PortCnt[K] > 100) And (Length(S) < 200) Then S := S + ' ' + Hex(K, 3) + 'h:' + IStr(PortCnt[K]);
  Log('EMULPC : ports' + S);
  For K := 0 To 24 Do
  Begin
    S := ScreenLine(K);
    If S <> '' Then Log('ECRAN ' + IStr(K) + ' : ' + S);
  End;
  VmClose;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  K, E, Best : LongInt;
  S, StartName, BootPath, BootKeys, AddPath : String;
  BootWait : LongInt;
  Dt : Array[0..15] Of Byte;

BEGIN
  InDlg := 0; TestMode := 0; TraceOn := 0; NVm := 0; CurVm := -1; CurSel := -1; VmFrame := 0; VmWin := 0; MgrClient := 0;
  InfoFrame := 0; CfgFrame := 0; DwFrame := 0; PickFrame := 0; PopMenu := 0; PopUntil := 0; GMem := 0; VmsRootS := ''; VmState := VS_OFF; StartName := ''; BootPath := ''; BootKeys := ''; AddPath := ''; BootWait := 30;
  BootHd := ''; BootHdMb := 0; BootMem := 32; BootRun := 20; NewDlg := 0; BootShot := ''; BootCpu := CPU_80386;
  VxMemA := 0; VxInsD := 0; XSetCpu(386);
  For K := 0 To NDk - 1 Do DkH[K] := -1;
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  For K := 1 To ParamCount Do
  Begin
    S := UpS(ParamStr(K));
    If S = '/TEST' Then TestMode := 1;
    If S = '/TRACE' Then TraceOn := 1;
    If S = '/NEW' Then NewDlg := 1;
    If Copy(S, 1, 7) = '/START:' Then StartName := Copy(ParamStr(K), 8, 255);
    If Copy(S, 1, 10) = '/BOOTTEST:' Then BootPath := Copy(ParamStr(K), 11, 255);
    If Copy(S, 1, 5) = '/ADD:' Then AddPath := Copy(ParamStr(K), 6, 255);
    If Copy(S, 1, 6) = '/KEYS:' Then
    Begin
      { le texte continue sur les mots suivants (espaces) jusqu'au prochain parametre }
      BootKeys := Copy(ParamStr(K), 7, 255);
      E := K + 1;
      While (E <= ParamCount) And (Copy(ParamStr(E), 1, 1) <> '/') Do
      Begin
        BootKeys := BootKeys + ' ' + ParamStr(E);
        Inc(E);
      End;
    End;
    If Copy(S, 1, 6) = '/WAIT:' Then BootWait := SVal(Copy(S, 7, 9));
    If Copy(S, 1, 4) = '/HD:' Then BootHd := Copy(ParamStr(K), 5, 255);
    If Copy(S, 1, 6) = '/HDMB:' Then BootHdMb := SVal(Copy(S, 7, 9));
    If Copy(S, 1, 5) = '/MEM:' Then BootMem := SVal(Copy(S, 6, 9));
    If Copy(S, 1, 5) = '/RUN:' Then BootRun := SVal(Copy(S, 6, 9));
    If S = '/CPU:8086' Then BootCpu := CPU_8086;
    If S = '/CPU:80386' Then BootCpu := CPU_80386;
    If (S = '/CPU:PENTIUMPRO') Or (S = '/CPU:686') Then BootCpu := CPU_P6;
    If Copy(S, 1, 6) = '/SHOT:' Then BootShot := Copy(ParamStr(K), 7, 250);
    If Copy(S, 1, 5) = '/VMS:' Then
    Begin
      VmsRootS := Copy(ParamStr(K), 6, 250);
      If Copy(VmsRootS, Length(VmsRootS), 1) <> '\' Then VmsRootS := VmsRootS + '\';
      Dummy := DosCreateDir(Z(Copy(VmsRootS, 1, Length(VmsRootS) - 1)), 0);
    End;
  End;
  StartKeys := BootKeys;
  If BootPath <> '' Then
  Begin
    BootTest(BootPath, BootKeys, BootWait);
    Halt(0);
  End;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  { l'emulateur ne demande rien au processeur de l'hote }
  Best := KrnVirt(VX_INFO, LongInt(@Info), 0);
  LoadFonts;
  Dummy := WinRegisterClass(Hab, Z('EMPCMAIN'), LongInt(@MgrProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('EMPCVM'), LongInt(@VmProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('EMPCINFO'), LongInt(@InfoProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('EMPCCFG'), LongInt(@CfgProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('EMPCDL'), LongInt(@DwProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('EMPCPICK'), LongInt(@PickProc), 0, 0);
  RegLoad;
  If AddPath <> '' Then
  Begin
    If ExtOf(AddPath) = 'VBOX' Then K := VmAddFile(AddPath) Else K := VmFromDisk(AddPath);
    If K >= 0 Then RegSave;
  End;
  If NVm > 0 Then CurSel := 0;
  ShowManager;
  If NewDlg <> 0 Then ShowCfg(-1);
  If StartName <> '' Then
    For K := 0 To NVm - 1 Do
      If UpS(Vms[K].Name) = UpS(StartName) Then
      Begin
        CurSel := K;
        FillList;
        StartVm(K);
      End;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If VmFrame <> 0 Then
  Begin
    VmReqStop := 1;
    E := 0;
    While (VmState <> VS_OFF) And (E < 300) Do
    Begin
      Dummy := DosSleep(10);
      Inc(E);
    End;
  End;
  Dummy := WinDestroyWindow(MgrFrame);
END.

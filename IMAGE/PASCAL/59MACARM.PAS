{ Programme pour macOS sur processeur Apple : cible -CMACOSARM64 d'OS2PC

  Exemple 59 de Pascal Developer (C:\PASCAL).

  OS2PC produit aussi des executables pour les Mac a processeur Apple
  (M1, M2, M3... : demandes 253 et 254) : -CMACOSARM64 donne un Mach-O
  64 bits arm64 en mode console (MH_EXECUTE, MH_PIE, point d'entree
  LC_MAIN, dyld et libSystem nommes comme le demande macOS, signature
  ad hoc comme celle de l'editeur de liens d'Apple : macOS arm64 refuse
  un programme non signe). Le programme fait lui-meme ses appels
  systeme BSD (instruction SVC #0x80). Le fichier produit n'a pas
  d'extension, comme sous macOS. Dans OS2-Zero, MACHORUN.EXE, la couche
  macOS, l'execute en interpretant le code arm64 ; Boreal Pascal (BP),
  Zero Turbo Pascal (TURBO) et Pascal Developer (Compiler, Cible, macOS
  64 bits ARM, puis Ctrl+F9) le lancent par elle. En ligne de commande :

    OS2PC -CMACOSARM64 59MACARM.PAS 59MACARM
    MACHORUN 59MACARM un deux trois

  Sur un Mac a processeur Apple, le meme fichier se lance dans le
  Terminal par ./59MACARM un deux trois (apres chmod +x ; pour un
  fichier telecharge : xattr -d com.apple.quarantine 59MACARM). Cet
  essai sur un vrai Mac n'a pas ete fait : le fichier a ete relu par les
  outils de LLVM (objdump), sa signature verifiee page par page, et il a
  ete execute par MACHORUN et, sous Linux, par qemu-aarch64 avec un
  petit chargeur d'essai qui place le programme ailleurs en memoire.

  Les symboles conditionnels DARWIN, MACOS, MACOS64, UNIX, CPUAARCH64,
  CPUARM64 et CPU64 sont definis ; LINUX, MSDOS, WIN32 et CPUX86_64 ne le
  sont pas. Le meme source se compile aussi pour macOS x86-64
  (-CMACOS64), pour Linux et pour OS/2 (cible par defaut) : les autres
  branches sont alors suivies. Les unites Dos, Strings et Crt sont
  celles d'OS2PC, faites sur les appels systeme de macOS. Les reels
  (Real, Double, Extended) sont calcules en double precision par le
  processeur arm64 ; Sin, Cos, Ln, Exp sont des fonctions Pascal de la
  couche d'OS2PC. OS2PC garde des pointeurs de 4 octets : le programme
  et ses donnees sont dans une fenetre de 4 Go que le code adresse a
  partir du registre x27. Halt(N) donne le code de sortie ($? sous
  macOS, ERRORLEVEL dans CMD.EXE). }

Program ProgMacArm;

{$I-}

Uses Dos;

Var
  I, N : Integer;
  S : SearchRec;
  A, M, J, Js : Word;
  F : Text;
  L : String;
  R : Real;
  Fact : Comp;

Begin
  {$IFDEF CPUAARCH64}
  WriteLn('Programme macOS 64 bits ARM (Mach-O arm64), compil'#130' par OS2PC -CMACOSARM64');
  {$ELSE}
  {$IFDEF DARWIN}
  WriteLn('Programme macOS 64 bits x86-64 (choisir Compiler, Cible, macOS 64 bits ARM)');
  {$ELSE}
  {$IFDEF LINUX}
  WriteLn('Programme Linux (choisir Compiler, Cible, macOS 64 bits ARM)');
  {$ELSE}
  WriteLn('Programme OS/2 (choisir Compiler, Cible, macOS 64 bits ARM)');
  {$ENDIF}
  {$ENDIF}
  {$ENDIF}
  WriteLn('Taille d''un pointeur : ', SizeOf(Pointer), ' octets');
  WriteLn('Programme : ', ParamStr(0));
  WriteLn('Param'#138'tres : ', ParamCount);
  For I := 1 To ParamCount Do WriteLn('  ', I, ' : ', ParamStr(I));
  GetDate(A, M, J, Js);
  WriteLn('Date : ', J, '/', M, '/', A);
  { calcul en virgule flottante (registres d du processeur arm64) }
  R := Sqrt(2.0);
  WriteLn('Racine de 2 : ', R:0:6);
  WriteLn('Pi * 100    : ', Pi * 100:0:4);
  WriteLn('Sin(Pi/6)   : ', Sin(Pi / 6):0:4);
  WriteLn('Exp(1)      : ', Exp(1.0):0:6);
  WriteLn('Trunc(-2.7) : ', Trunc(-2.7), '   Round(2.5) : ', Round(2.5));
  Fact := 1;
  For I := 1 To 20 Do Fact := Fact * I;
  WriteLn('20!         : ', Fact:0:0);
  { un fichier texte ecrit, relu puis efface (open, write, read, unlink) }
  Assign(F, 'MACARM59.TXT');
  Rewrite(F);
  If IOResult = 0 Then
  Begin
    WriteLn(F, 'Bonjour du Mac ARM');
    Close(F);
    Reset(F);
    ReadLn(F, L);
    Close(F);
    Erase(F);
    WriteLn('Fichier relu : ', L);
  End
  Else WriteLn('Le r'#130'pertoire courant refuse l'''#130'criture.');
  { les sources Pascal du repertoire courant (getdirentries64) }
  N := 0;
  FindFirst('*.PAS', AnyFile, S);
  While (DosError = 0) And (N < 5) Do
  Begin
    WriteLn('  ', S.Name, ' : ', S.Size, ' octets');
    Inc(N);
    FindNext(S);
  End;
  WriteLn('Code de sortie : ', ParamCount);
  Halt(ParamCount);
End.

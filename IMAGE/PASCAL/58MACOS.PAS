{ Programme pour macOS : cible -CMACOS64 d'OS2PC

  Exemple 58 de Pascal Developer (C:\PASCAL).

  OS2PC produit aussi des executables de macOS (demande 242) : -CMACOS64
  donne un Mach-O 64 bits x86-64 en mode console (MH_EXECUTE, point
  d'entree LC_MAIN, dyld et libSystem nommes comme le demande macOS,
  mais le programme fait lui-meme ses appels systeme BSD par
  l'instruction SYSCALL). Le fichier produit n'a pas d'extension, comme
  sous macOS. Dans OS2-Zero, MACHORUN.EXE, la couche macOS, l'execute ;
  Boreal Pascal (BP), Zero Turbo Pascal (TURBO) et Pascal Developer
  (Compiler, Cible, macOS 64 bits, puis Ctrl+F9) le lancent par elle.
  En ligne de commande :

    OS2PC -CMACOS64 58MACOS.PAS 58MACOS
    MACHORUN 58MACOS un deux trois

  Sur un Mac a processeur Intel (ou avec Rosetta 2), le meme fichier se
  lance dans le Terminal par ./58MACOS un deux trois (apres chmod +x ;
  macOS refuse un programme non signe telecharge : codesign -s - ou
  xattr -d com.apple.quarantine). Cet essai sur un vrai Mac n'a pas ete
  fait : seuls les outils d'Apple de LLVM (otool, objdump) ont relu le
  fichier.

  Les symboles conditionnels DARWIN, MACOS, MACOS64 et UNIX sont
  definis, avec CPUX86_64 ; LINUX, MSDOS et WIN32 ne le sont pas. Le
  meme source se compile aussi pour Linux (-CLINUX64) et pour OS/2
  (cible par defaut) : les branches $ELSE sont alors suivies. Les unites
  Dos, Strings et Crt sont celles d'OS2PC, faites sur les appels systeme
  de macOS. Les accents des chaines sont en page de code 850, comme pour
  OS/2 : sur un terminal, le programme les ecrit en UTF-8. Halt(N) donne
  le code de sortie ($? sous macOS, ERRORLEVEL dans CMD.EXE). OS2PC garde
  des pointeurs de 4 octets : le programme et ses donnees restent sous
  2 Go (la page zero du Mach-O fait 4 Mo au lieu des 4 Go habituels). }

Program ProgMacOS;

{$I-}

Uses Dos;

Var
  I, N : Integer;
  S : SearchRec;
  A, M, J, Js, H, Mi, Se, Ce : Word;
  F : Text;
  L : String;

Begin
  {$IFDEF DARWIN}
  WriteLn('Programme macOS 64 bits (Mach-O x86-64), compil'#130' par OS2PC -CMACOS64');
  {$ELSE}
  {$IFDEF LINUX}
  WriteLn('Programme Linux (choisir Compiler, Cible, macOS 64 bits)');
  {$ELSE}
  WriteLn('Programme OS/2 (choisir Compiler, Cible, macOS 64 bits)');
  {$ENDIF}
  {$ENDIF}
  WriteLn('Taille d''un pointeur : ', SizeOf(Pointer), ' octets');
  WriteLn('Programme : ', ParamStr(0));
  WriteLn('Param'#138'tres : ', ParamCount);
  For I := 1 To ParamCount Do WriteLn('  ', I, ' : ', ParamStr(I));
  GetDate(A, M, J, Js);
  GetTime(H, Mi, Se, Ce);
  WriteLn('Date : ', J, '/', M, '/', A, '  heure : ', H, ':', Mi Div 10, Mi Mod 10);
  {$IFDEF UNIX}
  WriteLn('HOME = ', GetEnv('HOME'));
  {$ELSE}
  WriteLn('PATH = ', Copy(GetEnv('PATH'), 1, 60));
  {$ENDIF}
  { un fichier texte ecrit, relu puis efface (open, write, read, unlink) }
  Assign(F, 'MACOS58.TXT');
  Rewrite(F);
  If IOResult = 0 Then
  Begin
    WriteLn(F, 'Bonjour de macOS');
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

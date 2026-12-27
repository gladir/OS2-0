{ Programme pour Android (telephone ARM64) : cible -CANDROID64 d'OS2PC

  Exemple 60 de Pascal Developer (C:\PASCAL).

  OS2PC produit aussi des executables pour Android sur processeur ARM
  64 bits (demandes 259 et 264) : -CANDROID64 donne un ELF 64 bits
  aarch64 (EM_AARCH64) en mode console, lie statiquement et independant
  de la position (PIE : ET_DYN sans interpreteur, comme l'exige Android
  depuis la version 5), pages de 16 Ko (valable aussi sur les appareils
  a pages de 4 Ko). Le programme fait lui-meme ses appels systeme de
  Linux (instruction SVC #0, numero dans X8), sans la bibliotheque C
  d'Android (bionic) : il tourne aussi sous Linux ARM64 (Raspberry Pi
  en 64 bits, serveurs ARM). Le fichier produit n'a pas d'extension.
  Dans OS2-Zero, MACHORUN.EXE l'execute : son processeur AArch64 (fait
  pour les programmes arm64 de macOS) sert aussi aux programmes Linux
  ARM64, avec les appels systeme de Linux ; le noyau le lance tout seul
  pour un ELF aarch64. Boreal Pascal (BP), Zero Turbo Pascal (TURBO) et
  Pascal Developer (Compiler, Cible, Android ARM64, puis Ctrl+F9) le
  lancent ainsi. En ligne de commande :

    OS2PC -CANDROID64 60ANDROI.PAS 60ANDROI
    60ANDROI un deux trois

  Sur un telephone Android (mode developpeur et debogage USB actifs),
  depuis un ordinateur ou l'outil adb est installe :

    adb push 60ANDROI /data/local/tmp/
    adb shell chmod 755 /data/local/tmp/60ANDROI
    adb shell /data/local/tmp/60ANDROI un deux trois

  (/data/local/tmp est le seul repertoire ou l'utilisateur shell peut
  ecrire et executer). Cet essai sur un vrai telephone n'a pas ete fait,
  faute d'appareil : le fichier a ete relu par readelf et llvm-objdump,
  et execute sous Linux par qemu-aarch64 (qui le place, comme Android,
  a une adresse choisie au hasard) et dans OS2-Zero par MACHORUN.

  Les symboles conditionnels LINUX, ANDROID, UNIX, CPUAARCH64, CPUARM64
  et CPU64 sont definis ; DARWIN, MSDOS, WIN32 et CPUX86_64 ne le sont
  pas. Le meme source se compile aussi pour macOS, pour Linux x86 et
  pour OS/2 (cible par defaut) : les autres branches sont alors
  suivies. Les unites Dos, Strings et Crt sont celles d'OS2PC, faites
  sur les appels systeme de Linux. Les reels sont calcules en double
  precision par le processeur ; OS2PC garde des pointeurs de 4 octets :
  le programme et ses donnees sont dans une fenetre de 4 Go que le code
  adresse a partir du registre x27. Halt(N) donne le code de sortie
  ($? dans adb shell, ERRORLEVEL dans CMD.EXE). }

Program ProgAndroid;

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
  {$IFDEF ANDROID}
  WriteLn('Programme Android ARM64 (ELF aarch64, PIE), compil'#130' par OS2PC -CANDROID64');
  {$ELSE}
  {$IFDEF DARWIN}
  WriteLn('Programme macOS (choisir Compiler, Cible, Android ARM64)');
  {$ELSE}
  {$IFDEF LINUX}
  WriteLn('Programme Linux x86 (choisir Compiler, Cible, Android ARM64)');
  {$ELSE}
  WriteLn('Programme OS/2 (choisir Compiler, Cible, Android ARM64)');
  {$ENDIF}
  {$ENDIF}
  {$ENDIF}
  WriteLn('Taille d''un pointeur : ', SizeOf(Pointer), ' octets');
  WriteLn('Programme : ', ParamStr(0));
  WriteLn('Param'#138'tres : ', ParamCount);
  For I := 1 To ParamCount Do WriteLn('  ', I, ' : ', ParamStr(I));
  GetDate(A, M, J, Js);
  WriteLn('Date : ', J, '/', M, '/', A);
  L := GetEnv('PATH');
  If Length(L) > 50 Then L := Copy(L, 1, 50) + '...';
  WriteLn('PATH = ', L);
  { calcul en virgule flottante }
  R := Sqrt(2.0);
  WriteLn('Racine de 2 : ', R:0:6);
  WriteLn('Pi * 100    : ', Pi * 100:0:4);
  WriteLn('Sin(Pi/6)   : ', Sin(Pi / 6):0:4);
  WriteLn('Exp(1)      : ', Exp(1.0):0:6);
  WriteLn('Trunc(-2.7) : ', Trunc(-2.7), '   Round(2.5) : ', Round(2.5));
  Fact := 1;
  For I := 1 To 20 Do Fact := Fact * I;
  WriteLn('20!         : ', Fact:0:0);
  { un fichier texte ecrit, relu puis efface (openat, write, read,
    unlinkat) }
  Assign(F, 'ANDROI60.TXT');
  Rewrite(F);
  If IOResult = 0 Then
  Begin
    WriteLn(F, 'Bonjour d''Android');
    Close(F);
    Reset(F);
    ReadLn(F, L);
    Close(F);
    Erase(F);
    WriteLn('Fichier relu : ', L);
  End
  Else WriteLn('Le r'#130'pertoire courant refuse l'''#130'criture (sous Android : cd /data/local/tmp).');
  { les sources Pascal du repertoire courant (getdents64) }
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

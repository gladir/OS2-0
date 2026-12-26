{ Programme pour Linux : cibles -CLINUX32 et -CLINUX64 d'OS2PC

  Exemple 56 de Pascal Developer (C:\PASCAL).

  OS2PC produit aussi des executables de Linux (demande 238) :
  -CLINUX32 donne un ELF 32 bits i386, -CLINUX64 un ELF 64 bits x86-64,
  lies statiquement (aucune bibliotheque de Linux n'est demandee). Le
  fichier produit n'a pas d'extension, comme sous Linux. Il tourne sur
  un vrai Linux et dans OS2-Zero : le noyau reconnait l'en-tete ELF et
  le fait executer par ELFRUN, la couche Linux d'OS2-Zero. Dans Boreal
  Pascal (BP) ou Zero Turbo Pascal (TURBO) : Compiler, Cible, Linux 32
  bits ou Linux 64 bits, puis Ctrl+F9. En ligne de commande :

    OS2PC -CLINUX64 56LINUX.PAS 56LINUX
    56LINUX un deux trois

  Les symboles conditionnels LINUX et UNIX sont definis, avec LINUX32
  (CPU386) ou LINUX64 (CPUX86_64) ; MSDOS ne l'est pas. Le meme source
  se compile aussi pour OS/2 (cible par defaut) : la branche $ELSE est
  alors suivie. Les unites Dos et Strings sont celles d'OS2PC, faites
  sur les appels systeme de Linux. Les accents des chaines sont en page
  de code 850, comme pour OS/2 : sur un terminal de Linux, le programme
  les ecrit en UTF-8. Halt(N) donne le code de sortie ($? sous Linux,
  ERRORLEVEL dans CMD.EXE). Meme en 64 bits, OS2PC garde des pointeurs
  de 4 octets : le programme et ses donnees restent sous 2 Go. }

Program ProgLinux;

Uses Dos;

Var
  I, N : Integer;
  S : SearchRec;
  A, M, J, Js : Word;

Begin
  {$IFDEF LINUX64}
  WriteLn('Programme Linux 64 bits (ELF x86-64), compil'#130' par OS2PC -CLINUX64');
  {$ELSE}
  {$IFDEF LINUX32}
  WriteLn('Programme Linux 32 bits (ELF i386), compil'#130' par OS2PC -CLINUX32');
  {$ELSE}
  WriteLn('Programme OS/2 (choisir Compiler, Cible, Linux 32 ou 64 bits)');
  {$ENDIF}
  {$ENDIF}
  WriteLn('Taille d''un pointeur : ', SizeOf(Pointer), ' octets');
  WriteLn('Programme : ', ParamStr(0));
  WriteLn('Param'#138'tres : ', ParamCount);
  For I := 1 To ParamCount Do WriteLn('  ', I, ' : ', ParamStr(I));
  GetDate(A, M, J, Js);
  WriteLn('Date : ', J, '/', M, '/', A);
  {$IFDEF UNIX}
  WriteLn('HOME = ', GetEnv('HOME'));
  {$ELSE}
  WriteLn('PATH = ', Copy(GetEnv('PATH'), 1, 60));
  {$ENDIF}
  { les sources Pascal du repertoire courant (unite Dos) }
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

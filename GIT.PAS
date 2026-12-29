{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: GIT - Zero Git, la commande git d'OS2-Zero (clone complet
                de git, en mode texte, compatible avec le git d'origine).
}

Program Git;

{$R-,S-,I-}

{ Compilation : OS2PC GIT.PAS GIT.EXE   (programme console, CMD.EXE ou Bash)

  GIT [-C dossier] [-c nom=valeur] [--git-dir=..] [--work-tree=..] commande [args]

  Origine : le moteur Git vient du Client GitHub de Pasdows 95
  (APPS/GITCLI.PAS, porte sous OS2-Zero dans APPS/GITCLI.PAS) ; il est
  recopie ici (un programme = un fichier, pas d'unite partagee) puis
  complete pour offrir les commandes de git en ligne de commande, avec les
  memes options principales, les memes sorties (en anglais, comme git, pour
  les scripts) et les memes codes de retour (0, 1, 128 fatal, 129 usage).
  git --version : "git version 2.47.0 (Zero Git, OS2-Zero)".

  Moteur (repris de GITCLI) : SHA-1, zlib (inflate, deflate), Adler-32,
  CRC-32, objets libres, packs et index v2 (OFS_DELTA, REF_DELTA), index
  du dossier de travail (DIRC v2), arbres, commits, etiquettes, references
  libres et packed-refs, reflogs, config (systeme, globale, locale),
  .gitignore, diff (plus longue sous-suite commune), fusion a trois voies,
  protocole "smart" de git en HTTP et HTTPS (TLS32.DLL) et git://.
  Le format du depot .git est celui de git : un depot cree ici est lu par
  le git d'origine (git fsck --strict) et inversement.

  Commandes :
  - zone de travail : init, clone (--bare --mirror -b -o --depth -n -q),
    add, mv, rm, restore, status (-s -b --porcelain), clean ;
  - historique : log (--oneline --graph --all --decorate --stat -p
    --format, plages, chemins), show, diff (--cached --stat --name-only
    --name-status...), shortlog, blame/annotate, grep, describe, whatchanged,
    range-diff, bisect (start/good/bad/skip/run/log/reset...) ;
  - historique commun : branch, tag (legeres, annotees), commit (-a -m -F
    --amend -s --allow-empty), merge (--no-ff --ff-only --squash -s -X
    --abort --continue), rebase (--onto, -i par l'editeur), cherry-pick,
    revert, reset (--soft --mixed --hard), switch, checkout, stash, notes,
    worktree, submodule ;
  - collaboration : fetch, pull, push, remote, ls-remote, bundle,
    format-patch, am, apply, archive (tar, tgz, zip) ;
  - entretien et plomberie : gc, repack, prune, pack-refs, count-objects,
    fsck, rev-parse, rev-list, cat-file, hash-object, ls-files, ls-tree,
    update-ref, symbolic-ref, show-ref, for-each-ref, write-tree,
    read-tree, commit-tree, merge-base, name-rev, check-ignore,
    update-index, var, stripspace, cherry, reflog, config, help, version.
  - ajouts de Zero Git : git help (et git <cmd> -h) en francais ; git /?
    et git <cmd> /? donnent la meme aide (comme les autres commandes) ; git
    citool et git gui lancent C:\GITCLI.EXE (client graphique) sur le
    depot courant, ou disent qu'il n'est pas installe.
  - option globale de Zero Git --stderr-to-stdout (demande 274, pour Zero
    Lazygit, LAZYGIT.PAS) : la sortie d'erreur suit la sortie standard
    (le noyau ne redirige que la sortie standard d'un programme lance :
    ainsi les messages d'erreur vont aussi dans le fichier du lanceur) et
    aucune question n'est posee a la console (comme GIT_TERMINAL_PROMPT=0 :
    "terminal prompts disabled" au lieu d'attendre des identifiants).

  Reseau et identifiants : http(s)://, git://, chemin local ou file://,
  paquet (bundle). Proxy : http.proxy, sinon https_proxy, http_proxy,
  all_proxy. Identifiants HTTPS, dans l'ordre : l'URL, GIT_USERNAME et
  GIT_PASSWORD, GITHUB_TOKEN (github.com), le fichier .git-credentials du
  dossier HOME (sinon C:\), puis une question a la console (mot de passe
  non affiche ; GIT_TERMINAL_PROMPT=0 l'interdit). Ils ne sont jamais
  ecrits dans le depot ni dans un journal ; credential.helper=store les
  garde dans .git-credentials seulement si on le demande.

  Console : pas de pager ; couleurs ANSI si la sortie est la console
  (color.ui=auto, NO_COLOR, --no-color). CMD.EXE d'OS2-Zero redirige la
  sortie dans le noyau : DosQueryHType ne le voit pas, d'ou le test des
  fichiers ouverts en ecriture par le processus parent (KrnTaskCtl 118).
  Editeur : GIT_EDITOR, core.editor, VISUAL, EDITOR, sinon C:\TEDIT.EXE.
  Les noms de fichiers sont gardes en UTF-8 dans le depot (comme git) et
  convertis en page 850 sur le disque.

  Differences connues avec git : les packs ecrits (push, gc, bundle) ne
  sont pas compresses en deltas (git les lit sans difficulte) ; pas de
  pager, pas de signature GPG, pas de protocole ssh:// ; git gc ne garde
  pas de delai de grace (les objets inaccessibles restent jusqu'a
  --prune=now) ; diff pendant un conflit : "* Unmerged path" au lieu
  du diff combine.

  Le source est en un seul fichier, sans fichier inclus ; les chaines en francais
  utilisent la page de code 850 (#130 e accent aigu, #138, #133...).
  (2026, demande 375 : une cinquantaine de messages - erreurs du reseau, de
  TLS, des packs, progression - etaient ecrits en ISO 8859-1 (#233, #224,
  #244...) ; ils sont passes en page 850, comme le reste, et GitProgress
  n'applique plus AnsiToOem a son texte. Les EDI qui convertissaient ces
  octets (GitTo850 de C++ Developer, Lat1To850 de Vitrine Studio) n'ont
  plus qu'a convertir l'UTF-8 du contenu du depot.) Le telechargement
  direct depuis github.com, qui demande une cle secp256r1 par
  HelloRetryRequest, passe par TLS32.DLL (demande 375).
}
Const
  PS = '\';
  AllFiles = '*.*';

Type
  PByt = ^Byte;
  PLng = ^LongInt;

{ ---- DOSCALLS ---- }
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ofs, Method, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFileInfo(H, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosDeleteDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosMove(POld, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSAttach(PDev, Ordinal, Level, PBuf, PCb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(IStart, ILast, PBuf, CbBuf : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateMutexSem(PName, PH, Attr, State : LongInt) : LongInt; External 'DOSCALLS';
Function DosRequestMutexSem(H, Timeout : LongInt) : LongInt; External 'DOSCALLS';
Function DosReleaseMutexSem(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetInfoBlocks(PPtib, PPpib : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosExit(Action, Code : LongInt) : LongInt; External 'DOSCALLS';
{ ---- TCPIP32 ---- }
Function sock_init : LongInt; External 'TCPIP32' Name 'sock_init';
Function socket(Af, Typ, Pr : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function connect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function send(S, B, N, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function recv(S, B, N, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function soclose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function shutdown(S, How : LongInt) : LongInt; External 'TCPIP32' Name 'shutdown';
Function gethostbyname(N : LongInt) : LongInt; External 'TCPIP32' Name 'gethostbyname';
Function inet_addr(N : LongInt) : LongInt; External 'TCPIP32' Name 'inet_addr';
{ ---- TLS32 ---- }
Function TlsOpen(S, PHost : LongInt) : LongInt; External 'TLS32' Name 'TLSOPEN';
Function TlsSend(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSSEND';
Function TlsRecv(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSRECV';
Function TlsClose(H : LongInt) : LongInt; External 'TLS32' Name 'TLSCLOSE';
Function TlsError(B, Cb : LongInt) : LongInt; External 'TLS32' Name 'TLSERROR';

Var
  Dummy0 : LongInt;
  TestMode : Boolean;                  { /TEST : essais sans fenetre }

{ ligne sur le port serie COM1 (journal des essais) }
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

{ millisecondes depuis le demarrage (QSV_MS_COUNT) }
Function MsTick : LongInt;
Var V : LongInt;
Begin
  V := 0;
  If DosQuerySysInfo(14, 14, LongInt(@V), 4) <> 0 Then V := 0;
  MsTick := V;
End;

{ le noyau ne preempte pas un programme de PM : un long calcul (inflate,
  delta, SHA-1 d'une image ISO de plusieurs dizaines de Mo) gelerait tout
  le systeme, pointeur de la souris compris. Breathe(W) compte le travail
  fait (W : octets traites, environ) et cede le processeur aux autres
  taches (DosSleep(0)) toutes les 30 ms au plus ; le verrou de
  l'application reste pris (la fenetre se redessine aux points surs, voir
  GitProgress). }
Var
  BrWork, BrTick : LongInt;

Procedure Breathe(W : LongInt);
Var T : LongInt;
Begin
  BrWork := BrWork + W;
  If BrWork < 32768 Then Exit;
  BrWork := 0;
  T := MsTick;
  If (T - BrTick >= 30) Or (T < BrTick) Then
  Begin
    Dummy0 := DosSleep(0);
    BrTick := MsTick;
  End;
End;

{ chaine ASCIIZ a l'adresse A }
Procedure PutZA(A : LongInt; Const S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do PByt(A + I - 1)^ := Ord(S[I]);
  PByt(A + Length(S))^ := 0;
End;

{ ==================================================================== }
{ Noyau Git : utilitaires, tampons d'octets                             }
{ ==================================================================== }

Type
  TByteArr = Array[0..$7FFFFFF] Of Byte;
  PBytes = ^TByteArr;
  TSha = Array[0..19] Of Byte;
  { tampon d'octets extensible }
  TBuf = Record
    P : PBytes;
    N, Cap : LongInt;
  End;

Type
  TLongArr4 = Array[0..$3FFFFFF] Of LongInt;

Var
  GitErr : String;                     { derniere erreur (texte) }
  ShaZero : TSha;
  GitOom : Boolean;                    { une allocation a echoue }

{ progression d'une operation longue (definie par le programme) }
Procedure GitProgress(Const What : String; Done, Total : LongInt); Forward;

Procedure BufInit(Var B : TBuf);
Begin
  B.P := Nil; B.N := 0; B.Cap := 0;
End;

Procedure BufFree(Var B : TBuf);
Begin
  If B.P <> Nil Then FreeMem(B.P, B.Cap);
  B.P := Nil; B.N := 0; B.Cap := 0;
End;

{ capacite d'au moins N octets (contenu garde) }
Procedure BufNeed(Var B : TBuf; N : LongInt);
Var Q : PBytes; C : LongInt;
Begin
  If N <= B.Cap Then Exit;
  C := B.Cap * 2;
  If C < 256 Then C := 256;
  While C < N Do C := C * 2;
  { gros tampons (images de plusieurs Mo) : au plus juste, +25 % au moins,
    pour ne pas demander le double de la memoire necessaire }
  If C > 4194304 Then
  Begin
    C := B.Cap + B.Cap Div 4;
    If C < N Then C := N;
    C := (C + 65535) And Not 65535;
  End;
  GetMem(Q, C);
  If Q = Nil Then
  Begin
    { memoire epuisee : le tampon garde sa taille, les ecritures qui ne
      tiennent pas sont ignorees (GitOom) }
    GitOom := True;
    GitErr := 'm'#130'moire insuffisante';
    Exit;
  End;
  If B.N > 0 Then Move(B.P^[0], Q^[0], B.N);
  If B.P <> Nil Then FreeMem(B.P, B.Cap);
  B.P := Q; B.Cap := C;
End;

Procedure BufByte(Var B : TBuf; V : LongInt);
Begin
  If B.N >= B.Cap Then BufNeed(B, B.N + 1);
  If B.N >= B.Cap Then Exit;
  B.P^[B.N] := V And 255;
  Inc(B.N);
End;

Procedure BufStr(Var B : TBuf; Const S : String);
Var I : LongInt;
Begin
  BufNeed(B, B.N + Length(S));
  If B.N + Length(S) > B.Cap Then Exit;
  For I := 1 To Length(S) Do
  Begin
    B.P^[B.N] := Ord(S[I]);
    Inc(B.N);
  End;
End;

Procedure BufMem(Var B : TBuf; Const Src; N : LongInt);
Begin
  If N <= 0 Then Exit;
  BufNeed(B, B.N + N);
  If B.N + N > B.Cap Then Exit;
  Move(Src, B.P^[B.N], N);
  B.N := B.N + N;
End;

Procedure BufAppend(Var B : TBuf; Var S : TBuf; Ofs, N : LongInt);
Begin
  If N <= 0 Then Exit;
  BufNeed(B, B.N + N);
  If B.N + N > B.Cap Then Exit;
  Move(S.P^[Ofs], B.P^[B.N], N);
  B.N := B.N + N;
End;

Procedure BufCopy(Var D : TBuf; Var S : TBuf);
Begin
  D.N := 0;
  BufAppend(D, S, 0, S.N);
End;

{ chaine depuis le tampon (au plus 250 caracteres) }
Function BufStrAt(Var B : TBuf; Ofs, N : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := '';
  If N > 250 Then N := 250;
  For I := 0 To N - 1 Do
    If Ofs + I < B.N Then S := S + Chr(B.P^[Ofs + I]);
  BufStrAt := S;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
  UpStr := S;
End;

Function LowStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If (S[I] >= 'A') And (S[I] <= 'Z') Then S[I] := Chr(Ord(S[I]) + 32);
  LowStr := S;
End;

Function TrimS(S : String) : String;
Begin
  While (S <> '') And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  While (S <> '') And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9) Or
        (S[Length(S)] = #13) Or (S[Length(S)] = #10)) Do
    Delete(S, Length(S), 1);
  TrimS := S;
End;

Const
  HexD : String[16] = '0123456789abcdef';

Function HexB(V : LongInt) : String;
Begin
  HexB := HexD[((V Shr 4) And 15) + 1] + HexD[(V And 15) + 1];
End;

Function Hex8(V : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 0 To 7 Do
  Begin
    S := HexD[(V And 15) + 1] + S;
    V := V Shr 4;
  End;
  Hex8 := S;
End;

Function ShaHex(Const H : TSha) : String;
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 0 To 19 Do S := S + HexB(H[I]);
  ShaHex := S;
End;

Function HexVal(C : Char) : LongInt;
Begin
  Case C Of
    '0'..'9' : HexVal := Ord(C) - 48;
    'a'..'f' : HexVal := Ord(C) - 87;
    'A'..'F' : HexVal := Ord(C) - 55;
  Else
    HexVal := -1;
  End;
End;

{ 40 chiffres hexadecimaux -> empreinte ; faux si invalide }
Function ShaParse(Const S : String; Var H : TSha) : Boolean;
Var I, A, B : LongInt;
Begin
  ShaParse := False;
  If Length(S) < 40 Then Exit;
  For I := 0 To 19 Do
  Begin
    A := HexVal(S[I * 2 + 1]); B := HexVal(S[I * 2 + 2]);
    If (A < 0) Or (B < 0) Then Exit;
    H[I] := A * 16 + B;
  End;
  ShaParse := True;
End;

Function ShaEq(Const A, B : TSha) : Boolean;
Var I : LongInt;
Begin
  ShaEq := False;
  For I := 0 To 19 Do If A[I] <> B[I] Then Exit;
  ShaEq := True;
End;

Function ShaIsZero(Const A : TSha) : Boolean;
Begin
  ShaIsZero := ShaEq(A, ShaZero);
End;

{ comparaison (ordre des octets) : -1, 0, 1 }
Function ShaCmp(Const A, B : TSha) : LongInt;
Var I : LongInt;
Begin
  ShaCmp := 0;
  For I := 0 To 19 Do
    If A[I] <> B[I] Then
    Begin
      If A[I] < B[I] Then ShaCmp := -1 Else ShaCmp := 1;
      Exit;
    End;
End;

Procedure ShaFrom(Var B : TBuf; Ofs : LongInt; Var H : TSha);
Var I : LongInt;
Begin
  For I := 0 To 19 Do H[I] := B.P^[Ofs + I];
End;

{ ==================================================================== }
{ SHA-1, CRC-32, Adler-32                                               }
{ ==================================================================== }

Type
  TSha1 = Record
    H0, H1, H2, H3, H4 : LongInt;
    W : Array[0..79] Of LongInt;
    Blk : Array[0..63] Of Byte;
    BN : LongInt;
    Len : LongInt;                     { octets (moins de 512 Mo) }
  End;

Procedure Sha1Init(Var C : TSha1);
Begin
  C.H0 := $67452301; C.H1 := LongInt($EFCDAB89); C.H2 := LongInt($98BADCFE);
  C.H3 := $10325476; C.H4 := LongInt($C3D2E1F0);
  C.BN := 0; C.Len := 0;
End;

{ un bloc de 64 octets (P^[O..O+63]) ; rotations ecrites en ligne et
  une boucle par groupe de 20 tours (le SHA-1 de gros fichiers compte) }
Procedure Sha1Run(Var C : TSha1; P : PBytes; O : LongInt);
{ compression SHA-1 d'un bloc de 64 octets (P^[O..O+63]) : assembleur 386
  deroule (genere), 5 registres pour a..e, BSWAP pour lire les mots
  gros-boutistes ; C.W recoit le message etendu. Le code Pascal
  equivalent faisait la moitie du temps d'un clonage (images ISO de
  plusieurs dizaines de Mo). Parametres : C [ebp+16], P [ebp+12],
  O [ebp+8]. }
Begin
  Breathe(64);
  asm
    push esi
    push edi
    push ebx
    push ebp
    mov edi,[ebp+16]
    mov esi,[ebp+12]
    add esi,[ebp+8]
    mov eax,[esi+0]
    bswap eax
    mov [edi+20],eax
    mov eax,[esi+4]
    bswap eax
    mov [edi+24],eax
    mov eax,[esi+8]
    bswap eax
    mov [edi+28],eax
    mov eax,[esi+12]
    bswap eax
    mov [edi+32],eax
    mov eax,[esi+16]
    bswap eax
    mov [edi+36],eax
    mov eax,[esi+20]
    bswap eax
    mov [edi+40],eax
    mov eax,[esi+24]
    bswap eax
    mov [edi+44],eax
    mov eax,[esi+28]
    bswap eax
    mov [edi+48],eax
    mov eax,[esi+32]
    bswap eax
    mov [edi+52],eax
    mov eax,[esi+36]
    bswap eax
    mov [edi+56],eax
    mov eax,[esi+40]
    bswap eax
    mov [edi+60],eax
    mov eax,[esi+44]
    bswap eax
    mov [edi+64],eax
    mov eax,[esi+48]
    bswap eax
    mov [edi+68],eax
    mov eax,[esi+52]
    bswap eax
    mov [edi+72],eax
    mov eax,[esi+56]
    bswap eax
    mov [edi+76],eax
    mov eax,[esi+60]
    bswap eax
    mov [edi+80],eax
    mov eax,[edi+72]
    xor eax,[edi+52]
    xor eax,[edi+28]
    xor eax,[edi+20]
    rol eax,1
    mov [edi+84],eax
    mov eax,[edi+76]
    xor eax,[edi+56]
    xor eax,[edi+32]
    xor eax,[edi+24]
    rol eax,1
    mov [edi+88],eax
    mov eax,[edi+80]
    xor eax,[edi+60]
    xor eax,[edi+36]
    xor eax,[edi+28]
    rol eax,1
    mov [edi+92],eax
    mov eax,[edi+84]
    xor eax,[edi+64]
    xor eax,[edi+40]
    xor eax,[edi+32]
    rol eax,1
    mov [edi+96],eax
    mov eax,[edi+88]
    xor eax,[edi+68]
    xor eax,[edi+44]
    xor eax,[edi+36]
    rol eax,1
    mov [edi+100],eax
    mov eax,[edi+92]
    xor eax,[edi+72]
    xor eax,[edi+48]
    xor eax,[edi+40]
    rol eax,1
    mov [edi+104],eax
    mov eax,[edi+96]
    xor eax,[edi+76]
    xor eax,[edi+52]
    xor eax,[edi+44]
    rol eax,1
    mov [edi+108],eax
    mov eax,[edi+100]
    xor eax,[edi+80]
    xor eax,[edi+56]
    xor eax,[edi+48]
    rol eax,1
    mov [edi+112],eax
    mov eax,[edi+104]
    xor eax,[edi+84]
    xor eax,[edi+60]
    xor eax,[edi+52]
    rol eax,1
    mov [edi+116],eax
    mov eax,[edi+108]
    xor eax,[edi+88]
    xor eax,[edi+64]
    xor eax,[edi+56]
    rol eax,1
    mov [edi+120],eax
    mov eax,[edi+112]
    xor eax,[edi+92]
    xor eax,[edi+68]
    xor eax,[edi+60]
    rol eax,1
    mov [edi+124],eax
    mov eax,[edi+116]
    xor eax,[edi+96]
    xor eax,[edi+72]
    xor eax,[edi+64]
    rol eax,1
    mov [edi+128],eax
    mov eax,[edi+120]
    xor eax,[edi+100]
    xor eax,[edi+76]
    xor eax,[edi+68]
    rol eax,1
    mov [edi+132],eax
    mov eax,[edi+124]
    xor eax,[edi+104]
    xor eax,[edi+80]
    xor eax,[edi+72]
    rol eax,1
    mov [edi+136],eax
    mov eax,[edi+128]
    xor eax,[edi+108]
    xor eax,[edi+84]
    xor eax,[edi+76]
    rol eax,1
    mov [edi+140],eax
    mov eax,[edi+132]
    xor eax,[edi+112]
    xor eax,[edi+88]
    xor eax,[edi+80]
    rol eax,1
    mov [edi+144],eax
    mov eax,[edi+136]
    xor eax,[edi+116]
    xor eax,[edi+92]
    xor eax,[edi+84]
    rol eax,1
    mov [edi+148],eax
    mov eax,[edi+140]
    xor eax,[edi+120]
    xor eax,[edi+96]
    xor eax,[edi+88]
    rol eax,1
    mov [edi+152],eax
    mov eax,[edi+144]
    xor eax,[edi+124]
    xor eax,[edi+100]
    xor eax,[edi+92]
    rol eax,1
    mov [edi+156],eax
    mov eax,[edi+148]
    xor eax,[edi+128]
    xor eax,[edi+104]
    xor eax,[edi+96]
    rol eax,1
    mov [edi+160],eax
    mov eax,[edi+152]
    xor eax,[edi+132]
    xor eax,[edi+108]
    xor eax,[edi+100]
    rol eax,1
    mov [edi+164],eax
    mov eax,[edi+156]
    xor eax,[edi+136]
    xor eax,[edi+112]
    xor eax,[edi+104]
    rol eax,1
    mov [edi+168],eax
    mov eax,[edi+160]
    xor eax,[edi+140]
    xor eax,[edi+116]
    xor eax,[edi+108]
    rol eax,1
    mov [edi+172],eax
    mov eax,[edi+164]
    xor eax,[edi+144]
    xor eax,[edi+120]
    xor eax,[edi+112]
    rol eax,1
    mov [edi+176],eax
    mov eax,[edi+168]
    xor eax,[edi+148]
    xor eax,[edi+124]
    xor eax,[edi+116]
    rol eax,1
    mov [edi+180],eax
    mov eax,[edi+172]
    xor eax,[edi+152]
    xor eax,[edi+128]
    xor eax,[edi+120]
    rol eax,1
    mov [edi+184],eax
    mov eax,[edi+176]
    xor eax,[edi+156]
    xor eax,[edi+132]
    xor eax,[edi+124]
    rol eax,1
    mov [edi+188],eax
    mov eax,[edi+180]
    xor eax,[edi+160]
    xor eax,[edi+136]
    xor eax,[edi+128]
    rol eax,1
    mov [edi+192],eax
    mov eax,[edi+184]
    xor eax,[edi+164]
    xor eax,[edi+140]
    xor eax,[edi+132]
    rol eax,1
    mov [edi+196],eax
    mov eax,[edi+188]
    xor eax,[edi+168]
    xor eax,[edi+144]
    xor eax,[edi+136]
    rol eax,1
    mov [edi+200],eax
    mov eax,[edi+192]
    xor eax,[edi+172]
    xor eax,[edi+148]
    xor eax,[edi+140]
    rol eax,1
    mov [edi+204],eax
    mov eax,[edi+196]
    xor eax,[edi+176]
    xor eax,[edi+152]
    xor eax,[edi+144]
    rol eax,1
    mov [edi+208],eax
    mov eax,[edi+200]
    xor eax,[edi+180]
    xor eax,[edi+156]
    xor eax,[edi+148]
    rol eax,1
    mov [edi+212],eax
    mov eax,[edi+204]
    xor eax,[edi+184]
    xor eax,[edi+160]
    xor eax,[edi+152]
    rol eax,1
    mov [edi+216],eax
    mov eax,[edi+208]
    xor eax,[edi+188]
    xor eax,[edi+164]
    xor eax,[edi+156]
    rol eax,1
    mov [edi+220],eax
    mov eax,[edi+212]
    xor eax,[edi+192]
    xor eax,[edi+168]
    xor eax,[edi+160]
    rol eax,1
    mov [edi+224],eax
    mov eax,[edi+216]
    xor eax,[edi+196]
    xor eax,[edi+172]
    xor eax,[edi+164]
    rol eax,1
    mov [edi+228],eax
    mov eax,[edi+220]
    xor eax,[edi+200]
    xor eax,[edi+176]
    xor eax,[edi+168]
    rol eax,1
    mov [edi+232],eax
    mov eax,[edi+224]
    xor eax,[edi+204]
    xor eax,[edi+180]
    xor eax,[edi+172]
    rol eax,1
    mov [edi+236],eax
    mov eax,[edi+228]
    xor eax,[edi+208]
    xor eax,[edi+184]
    xor eax,[edi+176]
    rol eax,1
    mov [edi+240],eax
    mov eax,[edi+232]
    xor eax,[edi+212]
    xor eax,[edi+188]
    xor eax,[edi+180]
    rol eax,1
    mov [edi+244],eax
    mov eax,[edi+236]
    xor eax,[edi+216]
    xor eax,[edi+192]
    xor eax,[edi+184]
    rol eax,1
    mov [edi+248],eax
    mov eax,[edi+240]
    xor eax,[edi+220]
    xor eax,[edi+196]
    xor eax,[edi+188]
    rol eax,1
    mov [edi+252],eax
    mov eax,[edi+244]
    xor eax,[edi+224]
    xor eax,[edi+200]
    xor eax,[edi+192]
    rol eax,1
    mov [edi+256],eax
    mov eax,[edi+248]
    xor eax,[edi+228]
    xor eax,[edi+204]
    xor eax,[edi+196]
    rol eax,1
    mov [edi+260],eax
    mov eax,[edi+252]
    xor eax,[edi+232]
    xor eax,[edi+208]
    xor eax,[edi+200]
    rol eax,1
    mov [edi+264],eax
    mov eax,[edi+256]
    xor eax,[edi+236]
    xor eax,[edi+212]
    xor eax,[edi+204]
    rol eax,1
    mov [edi+268],eax
    mov eax,[edi+260]
    xor eax,[edi+240]
    xor eax,[edi+216]
    xor eax,[edi+208]
    rol eax,1
    mov [edi+272],eax
    mov eax,[edi+264]
    xor eax,[edi+244]
    xor eax,[edi+220]
    xor eax,[edi+212]
    rol eax,1
    mov [edi+276],eax
    mov eax,[edi+268]
    xor eax,[edi+248]
    xor eax,[edi+224]
    xor eax,[edi+216]
    rol eax,1
    mov [edi+280],eax
    mov eax,[edi+272]
    xor eax,[edi+252]
    xor eax,[edi+228]
    xor eax,[edi+220]
    rol eax,1
    mov [edi+284],eax
    mov eax,[edi+276]
    xor eax,[edi+256]
    xor eax,[edi+232]
    xor eax,[edi+224]
    rol eax,1
    mov [edi+288],eax
    mov eax,[edi+280]
    xor eax,[edi+260]
    xor eax,[edi+236]
    xor eax,[edi+228]
    rol eax,1
    mov [edi+292],eax
    mov eax,[edi+284]
    xor eax,[edi+264]
    xor eax,[edi+240]
    xor eax,[edi+232]
    rol eax,1
    mov [edi+296],eax
    mov eax,[edi+288]
    xor eax,[edi+268]
    xor eax,[edi+244]
    xor eax,[edi+236]
    rol eax,1
    mov [edi+300],eax
    mov eax,[edi+292]
    xor eax,[edi+272]
    xor eax,[edi+248]
    xor eax,[edi+240]
    rol eax,1
    mov [edi+304],eax
    mov eax,[edi+296]
    xor eax,[edi+276]
    xor eax,[edi+252]
    xor eax,[edi+244]
    rol eax,1
    mov [edi+308],eax
    mov eax,[edi+300]
    xor eax,[edi+280]
    xor eax,[edi+256]
    xor eax,[edi+248]
    rol eax,1
    mov [edi+312],eax
    mov eax,[edi+304]
    xor eax,[edi+284]
    xor eax,[edi+260]
    xor eax,[edi+252]
    rol eax,1
    mov [edi+316],eax
    mov eax,[edi+308]
    xor eax,[edi+288]
    xor eax,[edi+264]
    xor eax,[edi+256]
    rol eax,1
    mov [edi+320],eax
    mov eax,[edi+312]
    xor eax,[edi+292]
    xor eax,[edi+268]
    xor eax,[edi+260]
    rol eax,1
    mov [edi+324],eax
    mov eax,[edi+316]
    xor eax,[edi+296]
    xor eax,[edi+272]
    xor eax,[edi+264]
    rol eax,1
    mov [edi+328],eax
    mov eax,[edi+320]
    xor eax,[edi+300]
    xor eax,[edi+276]
    xor eax,[edi+268]
    rol eax,1
    mov [edi+332],eax
    mov eax,[edi+324]
    xor eax,[edi+304]
    xor eax,[edi+280]
    xor eax,[edi+272]
    rol eax,1
    mov [edi+336],eax
    mov eax,[edi+0]
    mov ebx,[edi+4]
    mov ecx,[edi+8]
    mov edx,[edi+12]
    mov esi,[edi+16]
    add esi,[edi+20]
    add esi,5A827999h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,ebx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+24]
    add edx,5A827999h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,eax
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+28]
    add ecx,5A827999h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,esi
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+32]
    add ebx,5A827999h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,edx
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+36]
    add eax,5A827999h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,ecx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+40]
    add esi,5A827999h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,ebx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+44]
    add edx,5A827999h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,eax
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+48]
    add ecx,5A827999h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,esi
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+52]
    add ebx,5A827999h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,edx
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+56]
    add eax,5A827999h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,ecx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+60]
    add esi,5A827999h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,ebx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+64]
    add edx,5A827999h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,eax
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+68]
    add ecx,5A827999h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,esi
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+72]
    add ebx,5A827999h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,edx
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+76]
    add eax,5A827999h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,ecx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+80]
    add esi,5A827999h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,ebx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+84]
    add edx,5A827999h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,eax
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+88]
    add ecx,5A827999h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,esi
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+92]
    add ebx,5A827999h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,edx
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+96]
    add eax,5A827999h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,ecx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+100]
    add esi,6ED9EBA1h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+104]
    add edx,6ED9EBA1h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+108]
    add ecx,6ED9EBA1h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+112]
    add ebx,6ED9EBA1h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+116]
    add eax,6ED9EBA1h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+120]
    add esi,6ED9EBA1h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+124]
    add edx,6ED9EBA1h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+128]
    add ecx,6ED9EBA1h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+132]
    add ebx,6ED9EBA1h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+136]
    add eax,6ED9EBA1h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+140]
    add esi,6ED9EBA1h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+144]
    add edx,6ED9EBA1h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+148]
    add ecx,6ED9EBA1h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+152]
    add ebx,6ED9EBA1h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+156]
    add eax,6ED9EBA1h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+160]
    add esi,6ED9EBA1h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+164]
    add edx,6ED9EBA1h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+168]
    add ecx,6ED9EBA1h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+172]
    add ebx,6ED9EBA1h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+176]
    add eax,6ED9EBA1h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+180]
    add esi,08F1BBCDCh
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,edx
    add esi,ebp
    mov ebp,ebx
    and ebp,ecx
    add esi,ebp
    rol ebx,30
    add edx,[edi+184]
    add edx,08F1BBCDCh
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,ecx
    add edx,ebp
    mov ebp,eax
    and ebp,ebx
    add edx,ebp
    rol eax,30
    add ecx,[edi+188]
    add ecx,08F1BBCDCh
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,ebx
    add ecx,ebp
    mov ebp,esi
    and ebp,eax
    add ecx,ebp
    rol esi,30
    add ebx,[edi+192]
    add ebx,08F1BBCDCh
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,eax
    add ebx,ebp
    mov ebp,edx
    and ebp,esi
    add ebx,ebp
    rol edx,30
    add eax,[edi+196]
    add eax,08F1BBCDCh
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,esi
    add eax,ebp
    mov ebp,ecx
    and ebp,edx
    add eax,ebp
    rol ecx,30
    add esi,[edi+200]
    add esi,08F1BBCDCh
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,edx
    add esi,ebp
    mov ebp,ebx
    and ebp,ecx
    add esi,ebp
    rol ebx,30
    add edx,[edi+204]
    add edx,08F1BBCDCh
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,ecx
    add edx,ebp
    mov ebp,eax
    and ebp,ebx
    add edx,ebp
    rol eax,30
    add ecx,[edi+208]
    add ecx,08F1BBCDCh
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,ebx
    add ecx,ebp
    mov ebp,esi
    and ebp,eax
    add ecx,ebp
    rol esi,30
    add ebx,[edi+212]
    add ebx,08F1BBCDCh
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,eax
    add ebx,ebp
    mov ebp,edx
    and ebp,esi
    add ebx,ebp
    rol edx,30
    add eax,[edi+216]
    add eax,08F1BBCDCh
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,esi
    add eax,ebp
    mov ebp,ecx
    and ebp,edx
    add eax,ebp
    rol ecx,30
    add esi,[edi+220]
    add esi,08F1BBCDCh
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,edx
    add esi,ebp
    mov ebp,ebx
    and ebp,ecx
    add esi,ebp
    rol ebx,30
    add edx,[edi+224]
    add edx,08F1BBCDCh
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,ecx
    add edx,ebp
    mov ebp,eax
    and ebp,ebx
    add edx,ebp
    rol eax,30
    add ecx,[edi+228]
    add ecx,08F1BBCDCh
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,ebx
    add ecx,ebp
    mov ebp,esi
    and ebp,eax
    add ecx,ebp
    rol esi,30
    add ebx,[edi+232]
    add ebx,08F1BBCDCh
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,eax
    add ebx,ebp
    mov ebp,edx
    and ebp,esi
    add ebx,ebp
    rol edx,30
    add eax,[edi+236]
    add eax,08F1BBCDCh
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,esi
    add eax,ebp
    mov ebp,ecx
    and ebp,edx
    add eax,ebp
    rol ecx,30
    add esi,[edi+240]
    add esi,08F1BBCDCh
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,edx
    add esi,ebp
    mov ebp,ebx
    and ebp,ecx
    add esi,ebp
    rol ebx,30
    add edx,[edi+244]
    add edx,08F1BBCDCh
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,ecx
    add edx,ebp
    mov ebp,eax
    and ebp,ebx
    add edx,ebp
    rol eax,30
    add ecx,[edi+248]
    add ecx,08F1BBCDCh
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,ebx
    add ecx,ebp
    mov ebp,esi
    and ebp,eax
    add ecx,ebp
    rol esi,30
    add ebx,[edi+252]
    add ebx,08F1BBCDCh
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,eax
    add ebx,ebp
    mov ebp,edx
    and ebp,esi
    add ebx,ebp
    rol edx,30
    add eax,[edi+256]
    add eax,08F1BBCDCh
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,esi
    add eax,ebp
    mov ebp,ecx
    and ebp,edx
    add eax,ebp
    rol ecx,30
    add esi,[edi+260]
    add esi,0CA62C1D6h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+264]
    add edx,0CA62C1D6h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+268]
    add ecx,0CA62C1D6h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+272]
    add ebx,0CA62C1D6h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+276]
    add eax,0CA62C1D6h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+280]
    add esi,0CA62C1D6h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+284]
    add edx,0CA62C1D6h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+288]
    add ecx,0CA62C1D6h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+292]
    add ebx,0CA62C1D6h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+296]
    add eax,0CA62C1D6h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+300]
    add esi,0CA62C1D6h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+304]
    add edx,0CA62C1D6h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+308]
    add ecx,0CA62C1D6h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+312]
    add ebx,0CA62C1D6h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+316]
    add eax,0CA62C1D6h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+320]
    add esi,0CA62C1D6h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+324]
    add edx,0CA62C1D6h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+328]
    add ecx,0CA62C1D6h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+332]
    add ebx,0CA62C1D6h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+336]
    add eax,0CA62C1D6h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add [edi+0],eax
    add [edi+4],ebx
    add [edi+8],ecx
    add [edi+12],edx
    add [edi+16],esi
    pop ebp
    pop ebx
    pop edi
    pop esi
  end;
End;

Procedure Sha1Block(Var C : TSha1);
Begin
  Sha1Run(C, PBytes(@C.Blk), 0);
End;

Procedure Sha1Byte(Var C : TSha1; V : LongInt);
Begin
  C.Blk[C.BN] := V;
  Inc(C.BN); Inc(C.Len);
  If C.BN = 64 Then
  Begin
    Sha1Block(C);
    C.BN := 0;
  End;
End;

Procedure Sha1Ptr(Var C : TSha1; P : PBytes; Ofs, N : LongInt);
Var I, E : LongInt;
Begin
  I := Ofs; E := Ofs + N;
  While I < E Do
  Begin
    If (C.BN = 0) And (E - I >= 64) Then
    Begin
      { blocs entiers : directement depuis la source }
      Sha1Run(C, P, I);
      I := I + 64;
    End
    Else
    Begin
      C.Blk[C.BN] := P^[I];
      Inc(C.BN); Inc(I);
      If C.BN = 64 Then
      Begin
        Sha1Block(C);
        C.BN := 0;
      End;
    End;
  End;
  C.Len := C.Len + N;
End;

Procedure Sha1Mem(Var C : TSha1; Var B : TBuf; Ofs, N : LongInt);
Begin
  Sha1Ptr(C, B.P, Ofs, N);
End;

Procedure Sha1Str(Var C : TSha1; Const S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do Sha1Byte(C, Ord(S[I]));
End;

Procedure Sha1Put(Var H : TSha; V, At : LongInt);
Begin
  H[At] := (V Shr 24) And 255; H[At + 1] := (V Shr 16) And 255;
  H[At + 2] := (V Shr 8) And 255; H[At + 3] := V And 255;
End;

Procedure Sha1Final(Var C : TSha1; Var H : TSha);
Var L, I : LongInt;
Begin
  L := C.Len;
  Sha1Byte(C, $80);
  While C.BN <> 56 Do Sha1Byte(C, 0);
  { longueur en bits sur 64 bits (moins de 512 Mo) }
  For I := 0 To 2 Do Sha1Byte(C, 0);
  Sha1Byte(C, (L Shr 29) And 7);
  Sha1Byte(C, (L Shr 21) And 255);
  Sha1Byte(C, (L Shr 13) And 255);
  Sha1Byte(C, (L Shr 5) And 255);
  Sha1Byte(C, (L Shl 3) And 255);
  Sha1Put(H, C.H0, 0); Sha1Put(H, C.H1, 4); Sha1Put(H, C.H2, 8);
  Sha1Put(H, C.H3, 12); Sha1Put(H, C.H4, 16);
End;

Var
  CrcTab : Array[0..255] Of LongInt;
  CrcReady : Boolean;

Procedure CrcInit;
Var I, J, C : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    C := I;
    For J := 0 To 7 Do
      If (C And 1) <> 0 Then C := LongInt($EDB88320) Xor (C Shr 1)
      Else C := C Shr 1;
    CrcTab[I] := C;
  End;
  CrcReady := True;
End;

Function Crc32(Var B : TBuf; Ofs, N : LongInt) : LongInt;
Var C, I : LongInt;
Begin
  If Not CrcReady Then CrcInit;
  C := LongInt($FFFFFFFF);
  For I := Ofs To Ofs + N - 1 Do
    C := CrcTab[(C Xor B.P^[I]) And 255] Xor (C Shr 8);
  Crc32 := Not C;
End;

{ Adler-32 en continu : V = valeur precedente (1 au debut) }
Function AdlerUpd(V : LongInt; P : PBytes; Ofs, N : LongInt) : LongInt;
Var A, S, I : LongInt;
Begin
  A := V And $FFFF; S := (V Shr 16) And $FFFF;
  For I := Ofs To Ofs + N - 1 Do
  Begin
    A := A + P^[I];
    If A >= 65521 Then A := A - 65521;
    S := S + A;
    If S >= 65521 Then S := S - 65521;
  End;
  AdlerUpd := (S Shl 16) Or A;
End;

Function Adler32(Var B : TBuf; Ofs, N : LongInt) : LongInt;
Begin
  Adler32 := AdlerUpd(1, B.P, Ofs, N);
End;

{ ==================================================================== }
{ zlib : inflate (blocs stockes, Huffman fixe et dynamique) et deflate  }
{ (blocs stockes)                                                       }
{ ==================================================================== }

Type
  THuff = Record
    Cnt : Array[0..15] Of LongInt;
    Sym : Array[0..287] Of LongInt;
  End;

{ fichiers (implantes par la plate-forme) : poignee >= 0, -1 si erreur }
Function FOpenR(Const P : String) : LongInt; Forward;
Function FCreate(Const P : String) : LongInt; Forward;
Function FReadAt(H, Pos : LongInt; Q : PBytes; N : LongInt) : LongInt;
  Forward;
Function FWrite(H : LongInt; Q : PBytes; N : LongInt) : Boolean; Forward;
Function FSize(H : LongInt) : LongInt; Forward;
Procedure FClose(H : LongInt); Forward;
{ supprime un dossier vide (sans erreur fatale) }
Function FRmDir(Const P : String) : Boolean; Forward;

Const
  ZChunk = 32768;

Type
  TZChunk = Array[0..ZChunk - 1] Of Byte;

Var
  ZIn : PBytes;                        { entree de l'inflate }
  ZPos, ZEnd, ZBit, ZBitN : LongInt;
  ZErr : Boolean;
  ZLitW, ZDst, ZFixL, ZFixD : THuff;
  ZFixOk : Boolean;
  { entree depuis un fichier : tampon ZInB, ZFBase = position (fichier) de
    ZInB[0] }
  ZFH, ZFBase, ZFSize : LongInt;
  ZInB : ^TZChunk;
  { sortie : memoire (ZMem, ZO) ou flux (fenetre de 32 Ko, puis fichier
    ZOutH et/ou empreinte ZSha) }
  ZMem : Boolean;
  ZO : ^TBuf;
  ZWin, ZOB : ^TZChunk;
  ZOBN, ZTotal, ZLimit, ZOutH, ZSkip : LongInt;
  ZShaOn, ZStop : Boolean;

Const
  LenBase : Array[0..28] Of LongInt = (3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17,
    19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258);
  LenExtra : Array[0..28] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1,
    2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0);
  DistBase : Array[0..29] Of LongInt = (1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33,
    49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097,
    6145, 8193, 12289, 16385, 24577);
  DistExtra : Array[0..29] Of LongInt = (0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4,
    5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13);
  ClOrder : Array[0..18] Of LongInt = (16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11,
    4, 12, 3, 13, 2, 14, 1, 15);

{ entree depuis un fichier : lit le morceau suivant }
Function ZRefill : Boolean;
Var N : LongInt;
Begin
  ZRefill := False;
  If ZFH < 0 Then Exit;
  ZFBase := ZFBase + ZEnd;
  N := ZFSize - ZFBase;
  If N > ZChunk Then N := ZChunk;
  If N <= 0 Then Exit;
  N := FReadAt(ZFH, ZFBase, PBytes(ZInB), N);
  If N <= 0 Then Exit;
  ZIn := PBytes(ZInB); ZPos := 0; ZEnd := N;
  ZRefill := True;
End;

Function ZByteIn : LongInt;
Begin
  ZByteIn := -1;
  If ZPos >= ZEnd Then
    If Not ZRefill Then Exit;
  ZByteIn := ZIn^[ZPos];
  Inc(ZPos);
End;

{ sortie en flux : vide le tampon vers le fichier et l'empreinte }
Var
  ZSha : TSha1;

Procedure ZFlush;
Begin
  If ZOBN <= 0 Then Exit;
  If ZShaOn Then Sha1Ptr(ZSha, PBytes(ZOB), 0, ZOBN);
  If ZOutH >= 0 Then
    If Not FWrite(ZOutH, PBytes(ZOB), ZOBN) Then ZErr := True;
  ZOBN := 0;
End;

Procedure ZOut(V : LongInt);
Begin
  If ZMem Then
  Begin
    If ZO^.N >= ZO^.Cap Then BufNeed(ZO^, ZO^.N + 1);
    If ZO^.N >= ZO^.Cap Then
    Begin
      ZErr := True; Exit;
    End;
    ZO^.P^[ZO^.N] := V; Inc(ZO^.N);
  End
  Else
  Begin
    ZWin^[ZTotal And (ZChunk - 1)] := V;
    If ZSkip > 0 Then Dec(ZSkip)
    Else
    Begin
      ZOB^[ZOBN] := V; Inc(ZOBN);
      If ZOBN >= ZChunk Then ZFlush;
    End;
  End;
  Inc(ZTotal);
  If ZTotal >= ZLimit Then ZStop := True;
End;

Function ZBits(N : LongInt) : LongInt;
Var V : LongInt;
Begin
  While ZBitN < N Do
  Begin
    If ZPos >= ZEnd Then
      If Not ZRefill Then
      Begin
        ZErr := True;
        ZBits := 0;
        Exit;
      End;
    ZBit := ZBit Or (ZIn^[ZPos] Shl ZBitN);
    Inc(ZPos);
    ZBitN := ZBitN + 8;
  End;
  V := ZBit And ((1 Shl N) - 1);
  ZBit := ZBit Shr N;
  ZBitN := ZBitN - N;
  ZBits := V;
End;

Procedure HuffBuild(Var H : THuff; Var Lens : Array Of LongInt; N : LongInt);
Var Offs : Array[0..15] Of LongInt; I : LongInt;
Begin
  For I := 0 To 15 Do H.Cnt[I] := 0;
  For I := 0 To N - 1 Do Inc(H.Cnt[Lens[I]]);
  H.Cnt[0] := 0;
  Offs[1] := 0;
  For I := 1 To 14 Do Offs[I + 1] := Offs[I] + H.Cnt[I];
  For I := 0 To N - 1 Do
    If Lens[I] <> 0 Then
    Begin
      H.Sym[Offs[Lens[I]]] := I;
      Inc(Offs[Lens[I]]);
    End;
End;

Function HuffDecode(Var H : THuff) : LongInt;
Var Code, First, Index, Len, C : LongInt;
Begin
  Code := 0; First := 0; Index := 0;
  For Len := 1 To 15 Do
  Begin
    { un bit (ZBits(1) en ligne : c'est la boucle la plus parcourue) }
    If ZBitN = 0 Then
    Begin
      If ZPos >= ZEnd Then
        If Not ZRefill Then
        Begin
          ZErr := True; HuffDecode := -1; Exit;
        End;
      ZBit := ZIn^[ZPos];
      Inc(ZPos);
      ZBitN := 8;
    End;
    Code := Code Or (ZBit And 1);
    ZBit := ZBit Shr 1;
    Dec(ZBitN);
    C := H.Cnt[Len];
    If Code - C < First Then
    Begin
      HuffDecode := H.Sym[Index + (Code - First)];
      Exit;
    End;
    Index := Index + C;
    First := (First + C) Shl 1;
    Code := Code Shl 1;
  End;
  ZErr := True;
  HuffDecode := -1;
End;

Procedure ZFixed;
Var L : Array[0..287] Of LongInt; I : LongInt;
Begin
  For I := 0 To 143 Do L[I] := 8;
  For I := 144 To 255 Do L[I] := 9;
  For I := 256 To 279 Do L[I] := 7;
  For I := 280 To 287 Do L[I] := 8;
  HuffBuild(ZFixL, L, 288);
  For I := 0 To 29 Do L[I] := 5;
  HuffBuild(ZFixD, L, 30);
  ZFixOk := True;
End;

Function ZCodes(Var Lit, Dst : THuff) : Boolean;
Var S, Len, D, I, K : LongInt;
Begin
  ZCodes := False;
  Repeat
    S := HuffDecode(Lit);
    If S < 0 Then Exit;
    If S < 256 Then ZOut(S)
    Else If S > 256 Then
    Begin
      S := S - 257;
      If S > 28 Then Exit;
      Len := LenBase[S] + ZBits(LenExtra[S]);
      D := HuffDecode(Dst);
      If (D < 0) Or (D > 29) Then Exit;
      D := DistBase[D] + ZBits(DistExtra[D]);
      If ZErr Or (D > ZTotal) Or (D > ZChunk) Then Exit;
      If ZMem Then
      Begin
        BufNeed(ZO^, ZO^.N + Len);
        If ZO^.N + Len > ZO^.Cap Then Exit;
        K := ZO^.N - D;
        For I := 0 To Len - 1 Do ZO^.P^[ZO^.N + I] := ZO^.P^[K + I];
        ZO^.N := ZO^.N + Len;
        ZTotal := ZTotal + Len;
        If ZTotal >= ZLimit Then ZStop := True;
      End
      Else
        For I := 1 To Len Do ZOut(ZWin^[(ZTotal - D) And (ZChunk - 1)]);
    End;
    If ZStop Then
    Begin
      ZCodes := True; Exit;
    End;
  Until S = 256;
  ZCodes := Not ZErr;
End;

Function ZDynamic : Boolean;
Var L : Array[0..319] Of LongInt; NL, ND, NC, I, S, Prev, R : LongInt;
    CL : THuff;
Begin
  ZDynamic := False;
  NL := ZBits(5) + 257; ND := ZBits(5) + 1; NC := ZBits(4) + 4;
  For I := 0 To 18 Do L[I] := 0;
  For I := 0 To NC - 1 Do L[ClOrder[I]] := ZBits(3);
  HuffBuild(CL, L, 19);
  I := 0;
  While I < NL + ND Do
  Begin
    S := HuffDecode(CL);
    If S < 0 Then Exit;
    If S < 16 Then
    Begin
      L[I] := S; Inc(I);
    End
    Else
    Begin
      Prev := 0;
      If S = 16 Then
      Begin
        If I = 0 Then Exit;
        Prev := L[I - 1];
        R := 3 + ZBits(2);
      End
      Else If S = 17 Then R := 3 + ZBits(3)
      Else R := 11 + ZBits(7);
      If I + R > NL + ND Then Exit;
      While R > 0 Do
      Begin
        L[I] := Prev; Inc(I); Dec(R);
      End;
    End;
  End;
  If ZErr Then Exit;
  HuffBuild(ZLitW, L, NL);
  For I := 0 To ND - 1 Do L[I] := L[NL + I];
  HuffBuild(ZDst, L, ND);
  ZDynamic := True;
End;

{ source de l'inflate : memoire (Src, de Ofs a Ofs + Lim) ou fichier
  (poignee H, a partir de Pos) }
Procedure ZSrcMem(Var Src : TBuf; Ofs, Lim : LongInt);
Begin
  ZFH := -1;
  ZIn := Src.P; ZPos := Ofs; ZEnd := Ofs + Lim; ZFBase := 0;
End;

Procedure ZSrcFile(H, Pos : LongInt);
Begin
  If ZInB = Nil Then GetMem(ZInB, ZChunk);
  ZFH := H; ZFSize := FSize(H);
  ZFBase := Pos; ZEnd := 0; ZPos := 0;
  ZIn := PBytes(ZInB);
End;

{ destination : memoire (ajoute a O) ou flux (fichier OutH >= 0 et/ou
  empreinte ZSha si UseSha ; Skip octets ignores au debut) }
Procedure ZDstMem(Var O : TBuf);
Begin
  ZMem := True; ZO := @O;
End;

Procedure ZDstStream(OutH : LongInt; UseSha : Boolean; Skip : LongInt);
Begin
  If ZWin = Nil Then
  Begin
    GetMem(ZWin, ZChunk); GetMem(ZOB, ZChunk);
  End;
  ZMem := False; ZOutH := OutH; ZShaOn := UseSha; ZSkip := Skip;
  ZOBN := 0;
End;

{ decompresse le flux zlib ; s'arrete apres Limit octets produits ;
  Used : octets du flux consommes }
Function ZRun(Limit : LongInt; Var Used : LongInt) : Boolean;
Var Fin, Typ, Len, NLen, Start, I, C : LongInt; Ok : Boolean;
Begin
  ZRun := False;
  Used := 0;
  Start := ZFBase + ZPos;
  ZBit := 0; ZBitN := 0; ZErr := False; ZStop := False;
  ZTotal := 0; ZLimit := Limit;
  C := ZByteIn;
  If (C < 0) Or ((C And 15) <> 8) Then Exit;
  If ZByteIn < 0 Then Exit;
  If Not ZFixOk Then ZFixed;
  Repeat
    Fin := ZBits(1);
    Typ := ZBits(2);
    If ZErr Then Exit;
    Case Typ Of
      0 :
        Begin
          ZBit := 0; ZBitN := 0;
          Len := ZByteIn; C := ZByteIn;
          Len := Len Or (C Shl 8);
          NLen := ZByteIn; C := ZByteIn;
          If C < 0 Then Exit;
          NLen := NLen Or (C Shl 8);
          If ((Len Xor NLen) And $FFFF) <> $FFFF Then Exit;
          For I := 1 To Len Do
          Begin
            C := ZByteIn;
            If C < 0 Then Exit;
            ZOut(C);
            If ZStop Then Break;
          End;
        End;
      1 : If Not ZCodes(ZFixL, ZFixD) Then Exit;
      2 :
        Begin
          If Not ZDynamic Then Exit;
          Ok := ZCodes(ZLitW, ZDst);
          If Not Ok Then Exit;
        End;
    Else
      Exit;
    End;
    If ZStop Then
    Begin
      If Not ZMem Then ZFlush;
      ZRun := Not ZErr;
      Exit;
    End;
  Until Fin = 1;
  If Not ZMem Then ZFlush;
  If ZErr Then Exit;
  { octets entiers restants dans le tampon de bits : rendus }
  ZPos := ZPos - (ZBitN Div 8);
  Used := ZFBase + ZPos + 4 - Start;     { Adler-32 }
  ZRun := True;
End;

{ flux zlib (en-tete, blocs, Adler-32) de Src a partir de Ofs -> O
  (ajoute) ; Used : octets consommes ; faux si le flux est invalide }
Function ZInflate(Var Src : TBuf; Ofs, Lim : LongInt; Var O : TBuf;
  Var Used : LongInt) : Boolean;
Begin
  ZInflate := False;
  Used := 0;
  If Lim < 6 Then Exit;
  ZSrcMem(Src, Ofs, Lim);
  ZDstMem(O);
  ZInflate := ZRun($7FFFFFFF, Used);
  If Used > Lim Then Used := Lim;
End;

{ flux zlib de N octets de Src (blocs stockes) -> O (ajoute) }
{ compression : LZ77 (chaines de hachage) + codes de Huffman fixes }
Var
  ZoBuf, ZoCnt : LongInt;
  ZHead : ^TLongArr4;
  ZPrev : ^TLongArr4;

Procedure ZPut(Var O : TBuf; V, N : LongInt);
Begin
  ZoBuf := ZoBuf Or (V Shl ZoCnt);
  Inc(ZoCnt, N);
  While ZoCnt >= 8 Do
  Begin
    BufByte(O, ZoBuf And 255);
    ZoBuf := ZoBuf Shr 8;
    Dec(ZoCnt, 8);
  End;
End;

{ code de Huffman (bits de poids fort d'abord) }
Procedure ZPutRev(Var O : TBuf; Code, N : LongInt);
Var R, I : LongInt;
Begin
  R := 0;
  For I := 1 To N Do
  Begin
    R := (R Shl 1) Or (Code And 1);
    Code := Code Shr 1;
  End;
  ZPut(O, R, N);
End;

Procedure ZEmit(Var O : TBuf; V : LongInt);
Begin
  If V < 144 Then ZPutRev(O, $30 + V, 8)
  Else If V < 256 Then ZPutRev(O, $190 + V - 144, 9)
  Else If V < 280 Then ZPutRev(O, V - 256, 7)
  Else ZPutRev(O, $C0 + V - 280, 8);
End;

Procedure ZMatch(Var O : TBuf; L, D : LongInt);
Var K : LongInt;
Begin
  K := 28;
  While LenBase[K] > L Do Dec(K);
  ZEmit(O, 257 + K);
  If LenExtra[K] > 0 Then ZPut(O, L - LenBase[K], LenExtra[K]);
  K := 29;
  While DistBase[K] > D Do Dec(K);
  ZPutRev(O, K, 5);
  If DistExtra[K] > 0 Then ZPut(O, D - DistBase[K], DistExtra[K]);
End;

Procedure ZDeflate(Var Src : TBuf; Ofs, N : LongInt; Var O : TBuf);
Const HSize = 32768; Win = 32768; MaxChain = 48;
Var I, J, H, A, Best, BestD, L, C, Lim, E : LongInt; P : PBytes;
Begin
  BufByte(O, $78); BufByte(O, $9C);
  If ZHead = Nil Then
  Begin
    GetMem(ZHead, HSize * 4); GetMem(ZPrev, Win * 4);
  End;
  For I := 0 To HSize - 1 Do ZHead^[I] := -1;
  ZoBuf := 0; ZoCnt := 0;
  ZPut(O, 1, 1); ZPut(O, 1, 2);        { bloc final, Huffman fixe }
  P := Src.P;
  E := Ofs + N;
  I := Ofs;
  While I < E Do
  Begin
    Best := 0; BestD := 0;
    If I + 2 < E Then
    Begin
      H := ((P^[I] Shl 10) Xor (P^[I + 1] Shl 5) Xor P^[I + 2]) And
        (HSize - 1);
      J := ZHead^[H];
      C := 0;
      Lim := MinL(258, E - I);
      While (J >= 0) And (I - J <= Win - 1) And (C < MaxChain) Do
      Begin
        If (P^[J + Best] = P^[I + Best]) And (P^[J] = P^[I]) Then
        Begin
          L := 0;
          While (L < Lim) And (P^[J + L] = P^[I + L]) Do Inc(L);
          If L > Best Then
          Begin
            Best := L; BestD := I - J;
            If L >= Lim Then Break;
          End;
        End;
        J := ZPrev^[J And (Win - 1)];
        Inc(C);
      End;
      ZPrev^[I And (Win - 1)] := ZHead^[H];
      ZHead^[H] := I;
    End;
    If Best >= 3 Then
    Begin
      ZMatch(O, Best, BestD);
      { insere les positions couvertes dans les chaines }
      For J := I + 1 To I + Best - 1 Do
        If J + 2 < E Then
        Begin
          H := ((P^[J] Shl 10) Xor (P^[J + 1] Shl 5) Xor P^[J + 2]) And
            (HSize - 1);
          ZPrev^[J And (Win - 1)] := ZHead^[H];
          ZHead^[H] := J;
        End;
      Inc(I, Best);
    End
    Else
    Begin
      ZEmit(O, P^[I]);
      Inc(I);
    End;
  End;
  ZEmit(O, 256);
  If ZoCnt > 0 Then ZPut(O, 0, 8 - ZoCnt);
  A := Adler32(Src, Ofs, N);
  BufByte(O, (A Shr 24) And 255); BufByte(O, (A Shr 16) And 255);
  BufByte(O, (A Shr 8) And 255); BufByte(O, A And 255);
End;
{ ==================================================================== }
{ Fichiers                                                              }
{ ==================================================================== }

{ chemins ASCIIZ pour DOSCALLS (sous le verrou : un seul fil a la fois) }
Var
  FZ, FZ2 : Array[0..299] Of Byte;

Function FZa(Const P : String) : LongInt;
Begin
  PutZA(LongInt(@FZ), P);
  FZa := LongInt(@FZ);
End;

Function FZb(Const P : String) : LongInt;
Begin
  PutZA(LongInt(@FZ2), P);
  FZb := LongInt(@FZ2);
End;

{ attributs de P (FILESTATUS3 de DosQueryPathInfo) ; -1 s'il n'existe pas }
Function FAttr(Const P : String) : LongInt;
Var B : Array[0..31] Of Byte;
Begin
  If DosQueryPathInfo(FZa(P), 1, LongInt(@B), 24) <> 0 Then FAttr := -1
  Else FAttr := PLng(LongInt(@B) + 20)^ And $37;
End;

Function FileLoad(Const Path : String; Var B : TBuf) : Boolean;
Var H, N, R : LongInt;
Begin
  FileLoad := False;
  B.N := 0;
  H := FOpenR(Path);
  If H < 0 Then Exit;
  N := FSize(H);
  BufNeed(B, N + 1);
  R := 0;
  If (N > 0) And (B.Cap > N) Then R := FReadAt(H, 0, B.P, N);
  FClose(H);
  If R < 0 Then R := 0;
  B.N := R;
  FileLoad := R = N;
End;

Function FileSave(Const Path : String; Var B : TBuf; Ofs, N : LongInt)
  : Boolean;
Var H : LongInt; Ok : Boolean;
Begin
  FileSave := False;
  H := FCreate(Path);
  If H < 0 Then Exit;
  Ok := True;
  If N > 0 Then Ok := FWrite(H, PBytes(@B.P^[Ofs]), N);
  FClose(H);
  FileSave := Ok;
End;

Function FileSaveStr(Const Path, S : String) : Boolean;
Var B : TBuf;
Begin
  BufInit(B);
  BufStr(B, S);
  FileSaveStr := FileSave(Path, B, 0, B.N);
  BufFree(B);
End;

{ fichier (pas un dossier) existant }
Function FileExist(Const Path : String) : Boolean;
Var A : LongInt;
Begin
  A := FAttr(Path);
  FileExist := (A >= 0) And ((A And $10) = 0);
End;

Function DirExist(Const Path : String) : Boolean;
Var A : LongInt;
Begin
  A := FAttr(Path);
  DirExist := (A >= 0) And ((A And $10) <> 0);
End;

Procedure FileDel(Const Path : String);
Begin
  Dummy0 := DosDelete(FZa(Path));
End;

Function FileRen(Const A, B : String) : Boolean;
Begin
  FileDel(B);
  FileRen := DosMove(FZa(A), FZb(B)) = 0;
End;

Function ParentOf(Const P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> PS) Do Dec(K);
  ParentOf := Copy(P, 1, K - 1);
End;

Function NameOf(Const P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> PS) And (P[K] <> '/') Do Dec(K);
  NameOf := Copy(P, K + 1, 255);
End;

{ cree le dossier et ses parents }
Procedure MkDirs(Const P : String);
Begin
  If (P = '') Or DirExist(P) Then Exit;
  If (Length(P) <= 3) And (Pos(':', P) > 0) Then Exit;
  MkDirs(ParentOf(P));
  Dummy0 := DosCreateDir(FZa(P), 0);
End;

{ chemin Git (a/b/c) -> chemin du systeme }
Function OsPath(Const S : String) : String;
Var T : String; I : LongInt;
Begin
  T := S;
  For I := 1 To Length(T) Do If T[I] = '/' Then T[I] := PS;
  OsPath := T;
End;

{ heure de modification d'un fichier (format DOS : date Shl 16 Or heure)
  et taille (DosQueryPathInfo, FILESTATUS3) }
Function FileStat(Const Path : String; Var Size, Tm : LongInt) : Boolean;
Var B : Array[0..31] Of Byte;
Begin
  FileStat := False;
  Size := 0; Tm := 0;
  If DosQueryPathInfo(FZa(Path), 1, LongInt(@B), 24) <> 0 Then Exit;
  If (B[20] And $10) <> 0 Then Exit;
  Size := PLng(LongInt(@B) + 12)^;
  Tm := ((B[8] Or (B[9] Shl 8)) Shl 16) Or (B[10] Or (B[11] Shl 8));
  FileStat := True;
End;

{ recherche de fichiers (DosFindFirst, FILEFINDBUF3) : FindFirstF puis
  FindNextF tant que vrai ; FindName, FindAttr, FindSize, FindTime ;
  FindCloseF }
Type
  TFind = Record
    H, N : LongInt;
    B : Array[0..299] Of Byte;
  End;

Function FindFirstF(Const Spec : String; Var F : TFind) : Boolean;
Begin
  F.H := -1; F.N := 1;
  FindFirstF := (DosFindFirst(FZa(Spec), LongInt(@F.H), $37, LongInt(@F.B),
    300, LongInt(@F.N), 1) = 0) And (F.N > 0);
End;

Function FindNextF(Var F : TFind) : Boolean;
Begin
  F.N := 1;
  FindNextF := (DosFindNext(F.H, LongInt(@F.B), 300, LongInt(@F.N)) = 0) And
    (F.N > 0);
End;

Procedure FindCloseF(Var F : TFind);
Begin
  If F.H <> -1 Then Dummy0 := DosFindClose(F.H);
  F.H := -1;
End;

Function FindName(Var F : TFind) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To F.B[28] - 1 Do S := S + Chr(F.B[29 + K]);
  FindName := S;
End;

Function FindAttr(Var F : TFind) : LongInt;
Begin
  FindAttr := PLng(LongInt(@F.B[24]))^;
End;

Function FindSize(Var F : TFind) : LongInt;
Begin
  FindSize := PLng(LongInt(@F.B[16]))^;
End;

Function FindTime(Var F : TFind) : LongInt;
Begin
  FindTime := ((F.B[12] Or (F.B[13] Shl 8)) Shl 16) Or
    (F.B[14] Or (F.B[15] Shl 8));
End;

{ ANSI (1252) <-> page de codes 850 (ecran et noms de fichiers
  d'OS/2-0) }
Const
  AnsiOem : Array[128..255] Of Byte = (
    69, 63, 44, 102, 34, 46, 197, 206, 94, 63, 83, 60, 79, 63, 90, 63, 63,
    39, 39, 34, 34, 249, 45, 45, 126, 159, 115, 62, 111, 63, 122, 89, 255,
    173, 155, 156, 63, 157, 124, 21, 34, 169, 166, 174, 170, 45, 158, 196,
    248, 241, 253, 51, 39, 230, 20, 250, 44, 49, 167, 175, 172, 171, 63,
    168, 65, 65, 65, 65, 142, 143, 146, 128, 69, 144, 69, 69, 73, 73, 73,
    73, 68, 165, 79, 79, 79, 79, 153, 120, 79, 85, 85, 85, 154, 89, 63, 225,
    133, 160, 131, 97, 132, 134, 145, 135, 138, 130, 136, 137, 141, 161, 140,
    139, 63, 164, 149, 162, 147, 111, 148, 246, 111, 151, 163, 150, 129, 121,
    63, 152);

Function AnsiToOem(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If Ord(S[K]) >= 128 Then S[K] := Chr(AnsiOem[Ord(S[K])]);
  AnsiToOem := S;
End;

Function OemToAnsi(S : String) : String;
Var K, C : LongInt;
Begin
  For K := 1 To Length(S) Do
    If Ord(S[K]) >= 128 Then
      For C := 160 To 255 Do
        If AnsiOem[C] = Ord(S[K]) Then
        Begin
          S[K] := Chr(C);
          Break;
        End;
  OemToAnsi := S;
End;

{ ==================================================================== }
{ Objets Git : libres (objects/xx/...) et packs (objects/pack)          }
{ ==================================================================== }

Const
  OtCommit = 1; OtTree = 2; OtBlob = 3; OtTag = 4; OtOfsDelta = 6;
  OtRefDelta = 7;
  MaxPack = 100;
  IxK = MaxPack;                       { pack en cours d'indexation }
  BigObj = 2097152;                    { objet plus grand : fichier }

Type
  { pack : l'index (.idx) est en memoire, le .pack est lu dans le fichier
    (un pack peut faire des centaines de Mo) }
  TPack = Record
    Name : String;                     { chemin sans extension }
    Idx : TBuf;
    N, H, Size : LongInt;              { objets, poignee du .pack }
    Loaded : Boolean;
  End;

Var
  GitDir, WorkDir : String;            { .git et dossier de travail }
  ComDir : String;                     { dossier commun (objets, refs) : GitDir sauf arbre de travail lie }
  Packs : Array[0..MaxPack] Of TPack;
  PackN : LongInt;
  PacksRead : Boolean;

Function TypeName(T : LongInt) : String;
Begin
  Case T Of
    OtCommit : TypeName := 'commit';
    OtTree : TypeName := 'tree';
    OtBlob : TypeName := 'blob';
    OtTag : TypeName := 'tag';
  Else
    TypeName := '?';
  End;
End;

Function TypeOfName(Const S : String) : LongInt;
Begin
  If S = 'commit' Then TypeOfName := OtCommit
  Else If S = 'tree' Then TypeOfName := OtTree
  Else If S = 'blob' Then TypeOfName := OtBlob
  Else If S = 'tag' Then TypeOfName := OtTag
  Else TypeOfName := 0;
End;

Function ObjPath(Const H : TSha) : String;
Var S : String;
Begin
  S := ShaHex(H);
  ObjPath := ComDir + PS + 'objects' + PS + Copy(S, 1, 2) + PS +
             Copy(S, 3, 38);
End;

{ empreinte d'un objet (en-tete "type taille\0" puis contenu) }
Procedure ObjHash(T : LongInt; Var D : TBuf; Ofs, N : LongInt; Var H : TSha);
Var C : TSha1;
Begin
  Sha1Init(C);
  Sha1Str(C, TypeName(T) + ' ' + IStr(N));
  Sha1Byte(C, 0);
  Sha1Mem(C, D, Ofs, N);
  Sha1Final(C, H);
End;

{ ------------------------------------------------------------------ }
{ Fichiers temporaires (gros objets) dans .git\pasgit                  }
{ ------------------------------------------------------------------ }

Function TmpPath(Const N : String) : String;
Begin
  MkDirs(ComDir + PS + 'pasgit');
  TmpPath := ComDir + PS + 'pasgit' + PS + N;
End;

{ copie un fichier par morceaux }
Function FileCopy(Const A, B : String) : Boolean;
Var HA, HB, N, Pos : LongInt; Ch : TBuf;
Begin
  FileCopy := False;
  HA := FOpenR(A);
  If HA < 0 Then Exit;
  HB := FCreate(B);
  If HB < 0 Then
  Begin
    FClose(HA); Exit;
  End;
  BufInit(Ch);
  BufNeed(Ch, ZChunk);
  Pos := 0;
  FileCopy := Ch.Cap >= ZChunk;
  If Ch.Cap >= ZChunk Then
    Repeat
      N := FReadAt(HA, Pos, Ch.P, ZChunk);
      If N <= 0 Then Break;
      If Not FWrite(HB, Ch.P, N) Then
      Begin
        FileCopy := False; Break;
      End;
      Pos := Pos + N;
    Until False;
  BufFree(Ch);
  FClose(HA); FClose(HB);
End;

{ empreinte d'un fichier lu par morceaux (en-tete d'objet de type T) }
Function HashFile(Const Path : String; T : LongInt; Var H : TSha)
  : Boolean;
Var F, Sz, Pos, N : LongInt; C : TSha1; Ch : TBuf;
Begin
  HashFile := False;
  F := FOpenR(Path);
  If F < 0 Then Exit;
  Sz := FSize(F);
  BufInit(Ch);
  BufNeed(Ch, ZChunk);
  If Ch.Cap >= ZChunk Then
  Begin
    Sha1Init(C);
    Sha1Str(C, TypeName(T) + ' ' + IStr(Sz));
    Sha1Byte(C, 0);
    Pos := 0;
    While Pos < Sz Do
    Begin
      N := FReadAt(F, Pos, Ch.P, MinL(ZChunk, Sz - Pos));
      If N <= 0 Then Break;
      Sha1Ptr(C, Ch.P, 0, N);
      Pos := Pos + N;
    End;
    Sha1Final(C, H);
    HashFile := Pos = Sz;
  End;
  BufFree(Ch);
  FClose(F);
End;

{ cache des gros objets resolus (fichiers) : bases des chaines de deltas
  de gros fichiers (images ISO...) }
Const
  BigN = 6;

{ derniere base de delta chargee en memoire, en morceaux de 1 Mo (un
  seul bloc de plusieurs dizaines de Mo n'est souvent pas disponible
  quand la memoire est fragmentee) }
Const
  CkSz = 1048576;
  CkMax = 32;

Var
  BaseCk : Array[0..CkMax - 1] Of PBytes;
  BaseCkN, BaseCkLen : LongInt;        { morceaux, taille de la base }
  DUseCk : Boolean;                    { DeltaApplyX : base = BaseCk }
  BaseCFn : String;                    { son fichier (cache des gros objets) }
  BigK, BigOfs, BigT, BigSz : Array[0..BigN - 1] Of LongInt;
  BigSha : Array[0..BigN - 1] Of TSha;     { empreinte de l'objet }
  BigUse : Array[0..BigN - 1] Of LongInt;  { dernier usage (LRU) }
  BigTick : LongInt;
  BigNext, BigMade, BaseLoads, BaseHits : LongInt;

Function BigFile(I : LongInt) : String;
Begin
  BigFile := TmpPath('big' + IStr(I) + '.tmp');
End;

Procedure BaseCDrop;
Var I : LongInt;
Begin
  For I := 0 To BaseCkN - 1 Do FreeMem(BaseCk[I], CkSz);
  BaseCkN := 0; BaseCkLen := -1;
  BaseCFn := '';
End;

{ lit tout le fichier H dans BaseCk ; faux si la memoire manque }
Function BaseCLoad(H : LongInt) : Boolean;
Var Sz, Pos, N, I : LongInt;
Begin
  BaseCLoad := False;
  BaseCDrop;
  Sz := FSize(H);
  If (Sz < 0) Or (Sz > CkMax * CkSz) Then Exit;
  While BaseCkN * CkSz < Sz Do
  Begin
    GetMem(BaseCk[BaseCkN], CkSz);
    If BaseCk[BaseCkN] = Nil Then
    Begin
      BaseCDrop; Exit;
    End;
    Inc(BaseCkN);
  End;
  Pos := 0;
  While Pos < Sz Do
  Begin
    I := Pos Div CkSz;
    N := FReadAt(H, Pos, BaseCk[I], MinL(CkSz, Sz - Pos));
    If N <= 0 Then Break;
    Pos := Pos + N;
  End;
  If Pos <> Sz Then
  Begin
    BaseCDrop; Exit;
  End;
  BaseCkLen := Sz;
  BaseCLoad := True;
End;

Procedure BigClear;
Var I : LongInt;
Begin
  BaseCDrop;
  For I := 0 To BigN - 1 Do
  Begin
    If BigOfs[I] <> 0 Then FileDel(BigFile(I));
    BigOfs[I] := 0;
  End;
End;

Function BigGet(K, Ofs : LongInt; Var T, Sz : LongInt; Var Fn : String)
  : Boolean;
Var I : LongInt;
Begin
  BigGet := False;
  For I := 0 To BigN - 1 Do
    If (BigOfs[I] = Ofs) And (BigK[I] = K) And (Ofs <> 0) Then
    Begin
      Inc(BigTick); BigUse[I] := BigTick;
      T := BigT[I]; Sz := BigSz[I]; Fn := BigFile(I);
      BigGet := True; Exit;
    End;
End;

{ emplacement pour un gros objet (sauf le fichier Avoid, en usage) }
Function BigNew(K, Ofs, T, Sz : LongInt; Const Avoid : String) : String;
Var I, J : LongInt;
Begin
  { le moins recemment utilise (libre d'abord), sauf Avoid }
  I := -1;
  For J := 0 To BigN - 1 Do
    If BigFile(J) <> Avoid Then
      If (I < 0) Or (BigOfs[J] = 0) And (BigOfs[I] <> 0) Or
         ((BigOfs[J] <> 0) = (BigOfs[I] <> 0)) And (BigUse[J] < BigUse[I])
      Then I := J;
  Inc(BigTick); BigUse[I] := BigTick;
  Inc(BigMade);
  If BaseCFn = BigFile(I) Then BaseCDrop;
  BigK[I] := K; BigOfs[I] := Ofs; BigT[I] := T; BigSz[I] := Sz;
  BigNew := BigFile(I);
End;

{ empreinte calculee pendant l'ecriture du gros objet Fn }
Function BigShaOf(Const Fn : String; Var H : TSha) : Boolean;
Var I : LongInt;
Begin
  BigShaOf := False;
  For I := 0 To BigN - 1 Do
    If (BigFile(I) = Fn) And (BigOfs[I] <> 0) Then
    Begin
      H := BigSha[I]; BigShaOf := True; Exit;
    End;
End;

Procedure BigSetSha(Const Fn : String);
Var I : LongInt;
Begin
  For I := 0 To BigN - 1 Do
    If BigFile(I) = Fn Then Sha1Final(ZSha, BigSha[I]);
End;

{ commence l'empreinte d'un objet (en-tete) dans ZSha }
Procedure ShaHead(T, Sz : LongInt);
Begin
  Sha1Init(ZSha);
  Sha1Str(ZSha, TypeName(T) + ' ' + IStr(Sz));
  Sha1Byte(ZSha, 0);
End;

Procedure BigDrop(Const Fn : String);
Var I : LongInt;
Begin
  For I := 0 To BigN - 1 Do
    If BigFile(I) = Fn Then BigOfs[I] := 0;
  If BaseCFn = Fn Then BaseCDrop;
  FileDel(Fn);
End;

{ cache des objets resolus en memoire (bases des chaines de deltas) :
  jusqu'a DcN objets d'au plus DcMax octets, DcBudget octets en tout ; le
  moins recemment utilise sort le premier (sa memoire est rendue). Les
  fichiers moyens (README.md, PMSHELL.PAS : 256 Ko a 2 Mo, chaines de
  deltas de 50 versions) seraient sinon reconstitues depuis la racine de
  leur chaine pour chaque version. }
Const
  DcN = 48;
  DcMax = 2097152;
  DcBudget = 8388608;

Var
  DcKey, DcOfs, DcT, DcUse : Array[0..DcN - 1] Of LongInt;
  DcBuf : Array[0..DcN - 1] Of TBuf;
  DcTick, DcBytes : LongInt;

Procedure DcDrop(I : LongInt);
Begin
  If DcOfs[I] >= 0 Then DcBytes := DcBytes - DcBuf[I].N;
  DcKey[I] := 0; DcOfs[I] := -1;
  BufFree(DcBuf[I]);
End;

Procedure DcClear;
Var I : LongInt;
Begin
  For I := 0 To DcN - 1 Do
  Begin
    DcKey[I] := 0; DcOfs[I] := -1;
    BufFree(DcBuf[I]);
  End;
  DcBytes := 0;
End;

Function DcGet(Key, Ofs : LongInt; Var T : LongInt; Var D : TBuf) : Boolean;
Var I : LongInt;
Begin
  DcGet := False;
  For I := 0 To DcN - 1 Do
    If (DcOfs[I] = Ofs) And (DcKey[I] = Key) Then
    Begin
      D.N := 0;
      BufAppend(D, DcBuf[I], 0, DcBuf[I].N);
      T := DcT[I];
      Inc(DcTick); DcUse[I] := DcTick;
      DcGet := D.N = DcBuf[I].N;
      Exit;
    End;
End;

Procedure DcPut(Key, Ofs, T : LongInt; Var D : TBuf);
Var I, J, K : LongInt; Oom : Boolean; E : String;
Begin
  If D.N > DcMax Then Exit;
  For I := 0 To DcN - 1 Do
    If (DcOfs[I] = Ofs) And (DcKey[I] = Key) Then Exit;
  { place : une entree libre, sinon la moins recemment utilisee ; puis
    les plus anciennes jusqu'a tenir dans le budget }
  I := -1;
  For J := 0 To DcN - 1 Do
    If DcOfs[J] < 0 Then
    Begin
      If I < 0 Then I := J;
    End;
  If I < 0 Then
  Begin
    I := 0;
    For J := 1 To DcN - 1 Do
      If DcUse[J] < DcUse[I] Then I := J;
    DcDrop(I);
  End;
  While DcBytes + D.N > DcBudget Do
  Begin
    J := -1;
    For K := 0 To DcN - 1 Do
      If (DcOfs[K] >= 0) And ((J < 0) Or (DcUse[K] < DcUse[J])) Then J := K;
    If J < 0 Then Break;
    DcDrop(J);
  End;
  DcBuf[I].N := 0;
  Oom := GitOom; E := GitErr;
  BufAppend(DcBuf[I], D, 0, D.N);
  If DcBuf[I].N <> D.N Then
  Begin
    { cache : pas de place, ce n'est pas une erreur }
    BufFree(DcBuf[I]);
    GitOom := Oom; GitErr := E;
    Exit;
  End;
  DcKey[I] := Key; DcOfs[I] := Ofs; DcT[I] := T;
  Inc(DcTick); DcUse[I] := DcTick;
  DcBytes := DcBytes + D.N;
End;

{ ------------------------------------------------------------------ }
{ Packs                                                                }
{ ------------------------------------------------------------------ }

Procedure PackFree(K : LongInt);
Begin
  BufFree(Packs[K].Idx);
  If Packs[K].Loaded And (Packs[K].H >= 0) Then FClose(Packs[K].H);
  Packs[K].H := -1;
  Packs[K].Loaded := False;
End;

{ liste des packs (objects/pack/*.idx), relue apres un fetch }
Procedure PacksScan;
Var SR : TFind; D : String; K : LongInt; Ok : Boolean;
Begin
  For K := 0 To PackN - 1 Do PackFree(K);
  PackN := 0;
  PacksRead := True;
  DcClear;
  BigClear;
  D := ComDir + PS + 'objects' + PS + 'pack' + PS;
  Ok := FindFirstF(D + '*.idx', SR);
  While Ok And (PackN < MaxPack) Do
  Begin
    Packs[PackN].Name := D + Copy(FindName(SR), 1, Length(FindName(SR)) - 4);
    BufInit(Packs[PackN].Idx);
    Packs[PackN].Loaded := False;
    Packs[PackN].H := -1;
    Inc(PackN);
    Ok := FindNextF(SR);
  End;
  FindCloseF(SR);
End;

Function BE32(Var B : TBuf; O : LongInt) : LongInt;
Begin
  BE32 := (B.P^[O] Shl 24) Or (B.P^[O + 1] Shl 16) Or (B.P^[O + 2] Shl 8) Or
          B.P^[O + 3];
End;

Procedure PutBE32(Var B : TBuf; V : LongInt);
Begin
  BufByte(B, (V Shr 24) And 255); BufByte(B, (V Shr 16) And 255);
  BufByte(B, (V Shr 8) And 255); BufByte(B, V And 255);
End;

Function PackLoad(K : LongInt) : Boolean;
Begin
  PackLoad := False;
  If Packs[K].Loaded Then Begin PackLoad := True; Exit; End;
  If Not FileLoad(Packs[K].Name + '.idx', Packs[K].Idx) Then Exit;
  If (Packs[K].Idx.N < 1072) Or (BE32(Packs[K].Idx, 0) <> LongInt($FF744F63))
     Or (BE32(Packs[K].Idx, 4) <> 2) Then
  Begin
    GitErr := 'index de pack non pris en charge : ' + Packs[K].Name;
    Exit;
  End;
  Packs[K].H := FOpenR(Packs[K].Name + '.pack');
  If Packs[K].H < 0 Then
  Begin
    GitErr := 'pack illisible : ' + Packs[K].Name; Exit;
  End;
  Packs[K].Size := FSize(Packs[K].H);
  Packs[K].N := BE32(Packs[K].Idx, 8 + 255 * 4);
  Packs[K].Loaded := True;
  PackLoad := True;
End;

{ position de l'objet H dans le pack K (-1 : absent) }
Function PackFind(K : LongInt; Const H : TSha) : LongInt;
Var Lo, Hi, M, C, J : LongInt; T : TSha;
Begin
  PackFind := -1;
  If Not PackLoad(K) Then Exit;
  If H[0] = 0 Then Lo := 0 Else Lo := BE32(Packs[K].Idx, 8 + (H[0] - 1) * 4);
  Hi := BE32(Packs[K].Idx, 8 + H[0] * 4) - 1;
  While Lo <= Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    ShaFrom(Packs[K].Idx, 1032 + M * 20, T);
    C := ShaCmp(T, H);
    If C = 0 Then
    Begin
      J := 1032 + Packs[K].N * 24 + M * 4;
      PackFind := BE32(Packs[K].Idx, J);
      Exit;
    End;
    If C < 0 Then Lo := M + 1 Else Hi := M - 1;
  End;
End;

{ en-tete d'un objet de pack (dans un tampon) : type, taille, debut des
  donnees, distance de la base (OFS_DELTA), base (REF_DELTA) }
Procedure PackHdr(Var P : TBuf; Ofs : LongInt; Var T, Sz, DataAt,
  OfsBase : LongInt; Var RefBase : TSha);
Var C, Sh, V : LongInt;
Begin
  C := P.P^[Ofs]; Inc(Ofs);
  T := (C Shr 4) And 7;
  Sz := C And 15;
  Sh := 4;
  While (C And 128) <> 0 Do
  Begin
    C := P.P^[Ofs]; Inc(Ofs);
    Sz := Sz Or ((C And 127) Shl Sh);
    Sh := Sh + 7;
  End;
  OfsBase := -1;
  If T = OtOfsDelta Then
  Begin
    C := P.P^[Ofs]; Inc(Ofs);
    V := C And 127;
    While (C And 128) <> 0 Do
    Begin
      C := P.P^[Ofs]; Inc(Ofs);
      V := ((V + 1) Shl 7) Or (C And 127);
    End;
    OfsBase := V;
  End
  Else If T = OtRefDelta Then
  Begin
    ShaFrom(P, Ofs, RefBase);
    Ofs := Ofs + 20;
  End;
  DataAt := Ofs;
End;

{ en-tete d'un objet du pack K (lu dans le fichier) }
Function PackHdrK(K, Ofs : LongInt; Var T, Sz, DataAt, OfsBase : LongInt;
  Var RefBase : TSha) : Boolean;
Var B : TBuf; N : LongInt;
Begin
  PackHdrK := False;
  BufInit(B);
  BufNeed(B, 64);
  FillChar(B.P^[0], 64, 0);
  N := FReadAt(Packs[K].H, Ofs, B.P, MinL(48, Packs[K].Size - Ofs));
  If N > 0 Then
  Begin
    B.N := N;
    PackHdr(B, 0, T, Sz, DataAt, OfsBase, RefBase);
    DataAt := DataAt + Ofs;
    PackHdrK := (T >= 1) And (T <= 7) And (T <> 5);
  End;
  BufFree(B);
End;

{ tailles en tete d'un delta : base, resultat ; P : debut des
  instructions }
Function DeltaVint(Var Dl : TBuf; Var P : LongInt) : LongInt;
Var V, S, B : LongInt;
Begin
  V := 0; S := 0;
  Repeat
    If P >= Dl.N Then Break;
    B := Dl.P^[P]; Inc(P);
    V := V Or ((B And 127) Shl S);
    S := S + 7;
  Until (B And 128) = 0;
  DeltaVint := V;
End;

Procedure DeltaHdr(Var Dl : TBuf; Var BSz, RSz, P : LongInt);
Begin
  P := 0;
  BSz := DeltaVint(Dl, P);
  RSz := DeltaVint(Dl, P);
End;

{ ecrit des octets vers la sortie d'un delta : memoire (O) ou flux
  (tampon ZOB, puis fichier et/ou empreinte : voir ZDstStream) }
Var
  DOutMem : Boolean;
  DO_ : ^TBuf;

Procedure DEmit(P : PBytes; Ofs, N : LongInt);
Var K : LongInt;
Begin
  Breathe(N + 16);
  If DOutMem Then
  Begin
    BufNeed(DO_^, DO_^.N + N);
    If DO_^.N + N > DO_^.Cap Then
    Begin
      ZErr := True; Exit;
    End;
    Move(P^[Ofs], DO_^.P^[DO_^.N], N);
    DO_^.N := DO_^.N + N;
    Exit;
  End;
  While N > 0 Do
  Begin
    K := MinL(N, ZChunk - ZOBN);
    Move(P^[Ofs], ZOB^[ZOBN], K);
    ZOBN := ZOBN + K; Ofs := Ofs + K; N := N - K;
    If ZOBN >= ZChunk Then ZFlush;
  End;
End;

{ applique le delta Dl a la base (memoire Base, ou fichier BaseH >= 0) ;
  resultat : memoire O (OutH < 0 et pas d'empreinte) ou flux }
Function DeltaApplyX(Var Base : TBuf; BaseH : LongInt; Var Dl : TBuf;
  Var O : TBuf; OutH : LongInt; UseSha : Boolean) : Boolean;
Const DWin = 65536;
Var P, BSz, RSz, Sh, C, Ofs, Len, Done, N, BLen, WOfs : LongInt; Ch : TBuf;
Begin
  DeltaApplyX := False;
  WOfs := 0;
  DeltaHdr(Dl, BSz, RSz, P);
  If DUseCk Then BLen := BaseCkLen
  Else If BaseH >= 0 Then BLen := FSize(BaseH) Else BLen := Base.N;
  If BSz <> BLen Then Exit;
  DOutMem := (OutH < 0) And Not UseSha;
  If DOutMem Then
  Begin
    O.N := 0;
    DO_ := @O;
    BufNeed(O, RSz);
  End
  Else ZDstStream(OutH, UseSha, 0);
  ZErr := False;
  BufInit(Ch);
  Done := 0;
  While (P < Dl.N) And Not ZErr Do
  Begin
    C := Dl.P^[P]; Inc(P);
    If (C And 128) <> 0 Then
    Begin
      Ofs := 0; Len := 0;
      For Sh := 0 To 3 Do
        If (C And (1 Shl Sh)) <> 0 Then
        Begin
          Ofs := Ofs Or (Dl.P^[P] Shl (Sh * 8)); Inc(P);
        End;
      For Sh := 0 To 2 Do
        If (C And (16 Shl Sh)) <> 0 Then
        Begin
          Len := Len Or (Dl.P^[P] Shl (Sh * 8)); Inc(P);
        End;
      If Len = 0 Then Len := $10000;
      If (Ofs < 0) Or (Ofs + Len > BLen) Then
      Begin
        BufFree(Ch); Exit;
      End;
      If DUseCk Then
      Begin
        { base en morceaux : une copie peut chevaucher deux morceaux }
        While Len > 0 Do
        Begin
          N := MinL(Len, CkSz - Ofs Mod CkSz);
          DEmit(BaseCk[Ofs Div CkSz], Ofs Mod CkSz, N);
          Ofs := Ofs + N; Len := Len - N; Done := Done + N;
        End;
      End
      Else If BaseH < 0 Then DEmit(Base.P, Ofs, Len)
      Else
      Begin
        { base dans un fichier : fenetre de lecture de 512 Ko (les copies
          d'un delta sont nombreuses et souvent petites) }
        BufNeed(Ch, DWin);
        If Ch.Cap < DWin Then
        Begin
          BufFree(Ch); Exit;
        End;
        While Len > 0 Do
        Begin
          If (Ofs < WOfs) Or (Ofs >= WOfs + Ch.N) Then
          Begin
            WOfs := Ofs - 4096;
            If WOfs < 0 Then WOfs := 0;
            Ch.N := FReadAt(BaseH, WOfs, Ch.P, MinL(DWin, BLen - WOfs));
            If (Ch.N <= 0) Or (Ofs >= WOfs + Ch.N) Then
            Begin
              BufFree(Ch); Exit;
            End;
          End;
          N := MinL(Len, WOfs + Ch.N - Ofs);
          DEmit(Ch.P, Ofs - WOfs, N);
          Ofs := Ofs + N; Len := Len - N; Done := Done + N;
        End;
        Len := 0;
      End;
      Done := Done + Len;
    End
    Else If C > 0 Then
    Begin
      If P + C > Dl.N Then
      Begin
        BufFree(Ch); Exit;
      End;
      DEmit(Dl.P, P, C);
      P := P + C;
      Done := Done + C;
    End
    Else
    Begin
      BufFree(Ch); Exit;
    End;
  End;
  BufFree(Ch);
  If Not DOutMem Then ZFlush;
  DeltaApplyX := (Done = RSz) And Not ZErr;
End;

{ DeltaApplyX avec la base en morceaux (BaseCk) si Ck }
Function DeltaApplyCk(Ck : Boolean; Var Base : TBuf; BaseH : LongInt;
  Var Dl : TBuf; Var O : TBuf; OutH : LongInt; UseSha : Boolean) : Boolean;
Begin
  DUseCk := Ck;
  DeltaApplyCk := DeltaApplyX(Base, BaseH, Dl, O, OutH, UseSha);
  DUseCk := False;
End;

{ delta Git en memoire : base + instructions -> O }
Function DeltaApply(Var Base, Dl : TBuf; Var O : TBuf) : Boolean;
Begin
  DeltaApply := DeltaApplyX(Base, -1, Dl, O, -1, False);
End;

Var
  PackRefHookOn : Boolean;
  { resolution d'un pack : objet sans enfant dans l'arbre des deltas, seule
    son empreinte est calculee (pas de fichier pour un gros objet) }
  PgShaOnly, PgShaSet : Boolean;
  { resolution d'un pack : objet avec enfants, garde en memoire (cache) au
    niveau 0 aussi : ses deltas le suivent dans l'ordre de resolution }
  PgKeep : Boolean;
  PgSha : TSha;             { bases REF_DELTA du pack en cours }

Function IxRefHook(Const H : TSha; Var T, Sz : LongInt; Var D : TBuf;
  Var Fn : String) : Boolean; Forward;
Function ObjGet(Const H : TSha; Var T, Sz : LongInt; Var D : TBuf;
  Var Fn : String) : Boolean; Forward;

Const
  BaseMemMax = 33554432;               { base de delta en memoire : 32 Mo }

Function PackGet(K, Ofs : LongInt; Var T, Sz : LongInt; Var D : TBuf;
  Var Fn : String; Depth : LongInt) : Boolean; Forward;

{ objet du pack K a la position Ofs, deltas resolus : en memoire (D) s'il
  fait au plus BigObj octets, sinon dans le fichier Fn (cache) }
Function PackGet1(K, Ofs : LongInt; Var T, Sz : LongInt; Var D : TBuf;
  Var Fn : String; Depth : LongInt) : Boolean;
Var T0, Sz0, At, OB, U, BT, BSz, BH, OH, P0, RSz : LongInt; RB : TSha;
    Dl, Base : TBuf; Ok, UseCk : Boolean; BFn : String;
Begin
  PackGet1 := False;
  Fn := '';
  D.N := 0;
  If Depth > 60 Then Exit;
  If DcGet(K, Ofs, T, D) Then
  Begin
    Sz := D.N; PackGet1 := True; Exit;
  End;
  If BigGet(K, Ofs, T, Sz, Fn) Then
  Begin
    PackGet1 := True; Exit;
  End;
  If Not PackHdrK(K, Ofs, T0, Sz0, At, OB, RB) Then Exit;
  If (T0 >= OtCommit) And (T0 <= OtTag) Then
  Begin
    T := T0; Sz := Sz0;
    ZSrcFile(Packs[K].H, At);
    If Sz0 <= BigObj Then
    Begin
      BufNeed(D, Sz0 + 1);
      ZDstMem(D);
      Ok := ZRun($7FFFFFFF, U) And (D.N = Sz0) And Not ZErr;
      If Ok And ((Depth > 0) Or PgKeep) Then DcPut(K, Ofs, T, D);
    End
    Else
    Begin
      Fn := BigNew(K, Ofs, T, Sz, '');
      OH := FCreate(Fn);
      Ok := OH >= 0;
      If Ok Then
      Begin
        ShaHead(T, Sz);
        ZDstStream(OH, True, 0);
        Ok := ZRun($7FFFFFFF, U) And (ZTotal = Sz0);
        FClose(OH);
        If Ok Then BigSetSha(Fn);
      End;
      If Not Ok Then BigDrop(Fn);
    End;
    PackGet1 := Ok;
    Exit;
  End;
  { delta : la base d'abord (memoire ou fichier ; un seul niveau de la
    chaine garde ses tampons a la fois), puis les instructions }
  BufInit(Dl); BufInit(Base);
  BFn := '';
  If T0 = OtOfsDelta Then
    Ok := PackGet(K, Ofs - OB, BT, BSz, Base, BFn, Depth + 1)
  Else
  Begin
    Ok := False;
    If PackRefHookOn And (K = IxK) Then
      Ok := IxRefHook(RB, BT, BSz, Base, BFn);
    If Not Ok Then Ok := ObjGet(RB, BT, BSz, Base, BFn);
  End;
  If Ok Then
  Begin
    BufNeed(Dl, Sz0 + 1);
    ZSrcFile(Packs[K].H, At);
    ZDstMem(Dl);
    Ok := ZRun($7FFFFFFF, U) And (Dl.N = Sz0) And Not GitOom;
  End;
  If Ok Then
  Begin
    DeltaHdr(Dl, BSz, RSz, P0);
    T := BT; Sz := RSz;
    BH := -1;
    UseCk := False;
    { base dans un fichier : chargee en memoire si elle y tient (les
      copies d'un delta sautent partout dans la base) et gardee pour les
      deltas suivants qui ont la meme base ; sinon lue dans le fichier }
    If BFn <> '' Then
    Begin
      If (BaseCFn = BFn) And (BaseCkLen = BSz) Then
      Begin
        UseCk := True; Inc(BaseHits);
      End
      Else
      Begin
        BH := FOpenR(BFn);
        If (BH >= 0) And (BSz <= BaseMemMax) Then
        Begin
          Inc(BaseLoads);
          If BaseCLoad(BH) Then
          Begin
            FClose(BH); BH := -1;
            UseCk := True; BaseCFn := BFn;
          End;
        End;
      End;
    End;
    If (BFn <> '') And (BH < 0) And Not UseCk Then
    Begin
      Ok := False;
      GitErr := 'lecture impossible : ' + BFn;
    End
    Else If RSz <= BigObj Then
    Begin
      Ok := DeltaApplyCk(UseCk, Base, BH, Dl, D, -1, False);
      If Ok And ((Depth > 0) Or PgKeep) Then DcPut(K, Ofs, T, D);
    End
    Else If PgShaOnly And (Depth = 0) Then
    Begin
      ShaHead(T, RSz);
      Ok := DeltaApplyCk(UseCk, Base, BH, Dl, D, -1, True);
      If Ok Then Sha1Final(ZSha, PgSha);
      PgShaSet := Ok;
    End
    Else
    Begin
      Fn := BigNew(K, Ofs, T, RSz, BFn);
      OH := FCreate(Fn);
      Ok := OH >= 0;
      If Not Ok Then GitErr := 'cr'#130'ation impossible : ' + Fn;
      If Ok Then
      Begin
        ShaHead(T, RSz);
        Ok := DeltaApplyCk(UseCk, Base, BH, Dl, D, OH, True);
        FClose(OH);
        If Ok Then BigSetSha(Fn);
      End;
      If Not Ok Then
      Begin
        BigDrop(Fn); Fn := '';
      End;
    End;
    If BH >= 0 Then FClose(BH);
  End;
  BufFree(Dl); BufFree(Base);
  If Not Ok And (GitErr = '') Then GitErr := 'objet de pack illisible';
  PackGet1 := Ok;
End;

{ PackGet1 ; si la memoire a manque, les caches (base en memoire, petits
  objets) sont vides et l'objet est demande une seconde fois }
Function PackGet(K, Ofs : LongInt; Var T, Sz : LongInt; Var D : TBuf;
  Var Fn : String; Depth : LongInt) : Boolean;
Var Ok, Oom : Boolean;
Begin
  If Depth > 0 Then
  Begin
    PackGet := PackGet1(K, Ofs, T, Sz, D, Fn, Depth);
    Exit;
  End;
  Oom := GitOom;
  GitOom := False;
  Ok := PackGet1(K, Ofs, T, Sz, D, Fn, 0);
  If (Not Ok) And GitOom Then
  Begin
    BaseCDrop; DcClear;
    BufFree(D);
    GitOom := False; GitErr := '';
    Ok := PackGet1(K, Ofs, T, Sz, D, Fn, 0);
  End;
  { reussi : un manque de memoire en chemin (cache) n'est pas une erreur }
  If Ok Then GitOom := Oom
  Else If Oom Then GitOom := True;
  PackGet := Ok;
End;

{ type et taille d'un objet du pack, sans le reconstituer }
Function PackInfo(K, Ofs : LongInt; Var T, Sz : LongInt; Depth : LongInt)
  : Boolean; Forward;

Function ObjInfo(Const H : TSha; Var T, Sz : LongInt) : Boolean; Forward;

Function PackInfo(K, Ofs : LongInt; Var T, Sz : LongInt; Depth : LongInt)
  : Boolean;
Var T0, Sz0, At, OB, U, BSz, P0, BS : LongInt; RB : TSha; Dl : TBuf;
Begin
  PackInfo := False;
  If (Depth > 60) Or Not PackHdrK(K, Ofs, T0, Sz0, At, OB, RB) Then Exit;
  If T0 <= OtTag Then
  Begin
    T := T0; Sz := Sz0; PackInfo := True; Exit;
  End;
  BufInit(Dl);
  ZSrcFile(Packs[K].H, At);
  ZDstMem(Dl);
  If ZRun(32, U) Then
  Begin
    DeltaHdr(Dl, BSz, Sz, P0);
    If T0 = OtOfsDelta Then PackInfo := PackInfo(K, Ofs - OB, T, BS,
      Depth + 1)
    Else PackInfo := ObjInfo(RB, T, BS);
  End;
  BufFree(Dl);
End;

{ en-tete d'un objet libre : type, taille, longueur de l'en-tete }
Function LooseInfo(Const H : TSha; Var T, Sz, HL : LongInt) : Boolean;
Var F, U, I, K : LongInt; R : TBuf; S : String;
Begin
  LooseInfo := False;
  F := FOpenR(ObjPath(H));
  If F < 0 Then Exit;
  BufInit(R);
  ZSrcFile(F, 0);
  ZDstMem(R);
  If ZRun(64, U) Then
  Begin
    I := 0;
    While (I < R.N) And (R.P^[I] <> 0) Do Inc(I);
    S := BufStrAt(R, 0, I);
    K := Pos(' ', S);
    T := TypeOfName(Copy(S, 1, K - 1));
    Val(Copy(S, K + 1, 20), Sz, K);
    HL := I + 1;
    LooseInfo := (T > 0) And (I < R.N);
  End;
  BufFree(R);
  FClose(F);
End;

Function ObjInfo(Const H : TSha; Var T, Sz : LongInt) : Boolean;
Var K, I, HL : LongInt;
Begin
  ObjInfo := False;
  If LooseInfo(H, T, Sz, HL) Then
  Begin
    ObjInfo := True; Exit;
  End;
  If Not PacksRead Then PacksScan;
  For K := 0 To PackN - 1 Do
  Begin
    I := PackFind(K, H);
    If I >= 0 Then
    Begin
      ObjInfo := PackInfo(K, I, T, Sz, 0);
      Exit;
    End;
  End;
  GitErr := 'objet introuvable : ' + ShaHex(H);
End;

{ objet (libre ou dans un pack) : en memoire (D) ou dans le fichier Fn
  s'il est plus grand que BigObj }
Function ObjGet(Const H : TSha; Var T, Sz : LongInt; Var D : TBuf;
  Var Fn : String) : Boolean;
Var F, U, I, K, HL, OH : LongInt; R : TBuf; Ok : Boolean;
Begin
  ObjGet := False;
  Fn := '';
  D.N := 0;
  T := 0;
  If LooseInfo(H, T, Sz, HL) Then
  Begin
    F := FOpenR(ObjPath(H));
    If F < 0 Then Exit;
    ZSrcFile(F, 0);
    If Sz <= BigObj Then
    Begin
      BufInit(R);
      BufNeed(R, Sz + HL + 1);
      ZDstMem(R);
      Ok := ZRun($7FFFFFFF, U) And (R.N = Sz + HL);
      If Ok Then BufAppend(D, R, HL, Sz);
      BufFree(R);
    End
    Else
    Begin
      Fn := BigNew(-2, (H[0] Shl 16) Or (H[1] Shl 8) Or H[2] Or 1, T, Sz,
        '');
      OH := FCreate(Fn);
      Ok := OH >= 0;
      If Ok Then
      Begin
        ZDstStream(OH, False, HL);
        Ok := ZRun($7FFFFFFF, U) And (ZTotal = Sz + HL);
        FClose(OH);
      End;
      If Not Ok Then
      Begin
        BigDrop(Fn); Fn := '';
      End;
    End;
    FClose(F);
    ObjGet := Ok;
    Exit;
  End;
  If Not PacksRead Then PacksScan;
  For K := 0 To PackN - 1 Do
  Begin
    I := PackFind(K, H);
    If I >= 0 Then
    Begin
      ObjGet := PackGet(K, I, T, Sz, D, Fn, 0);
      Exit;
    End;
  End;
  GitErr := 'objet introuvable : ' + ShaHex(H);
End;

{ lit un objet en memoire (faux s'il est trop grand pour la memoire) }
Function ReadObject(Const H : TSha; Var T : LongInt; Var D : TBuf) : Boolean;
Var Sz : LongInt; Fn : String;
Begin
  ReadObject := False;
  If Not ObjGet(H, T, Sz, D, Fn) Then Exit;
  If Fn <> '' Then
  Begin
    GitErr := 'objet trop volumineux pour la m'#130'moire : ' + ShaHex(H);
    D.N := 0;
    Exit;
  End;
  ReadObject := True;
End;

{ ecrit le contenu d'un objet dans un fichier (toute taille) }
Function ObjToFile(Const H : TSha; Const Path : String; Var T : LongInt)
  : Boolean;
Var D : TBuf; Sz : LongInt; Fn : String;
Begin
  BufInit(D);
  ObjToFile := False;
  If ObjGet(H, T, Sz, D, Fn) Then
  Begin
    If Fn <> '' Then ObjToFile := FileCopy(Fn, Path)
    Else ObjToFile := FileSave(Path, D, 0, D.N);
  End;
  BufFree(D);
End;

Function HasObject(Const H : TSha) : Boolean;
Var K : LongInt;
Begin
  HasObject := True;
  If FileExist(ObjPath(H)) Then Exit;
  If Not PacksRead Then PacksScan;
  For K := 0 To PackN - 1 Do
    If PackFind(K, H) >= 0 Then Exit;
  HasObject := False;
End;

{ ecrit un objet libre (s'il n'existe pas) ; H : son empreinte }
Function WriteObject(T : LongInt; Var D : TBuf; Var H : TSha) : Boolean;
Var R, Z : TBuf; P : String;
Begin
  WriteObject := False;
  ObjHash(T, D, 0, D.N, H);
  If HasObject(H) Then Begin WriteObject := True; Exit; End;
  BufInit(R); BufInit(Z);
  BufStr(R, TypeName(T) + ' ' + IStr(D.N));
  BufByte(R, 0);
  BufAppend(R, D, 0, D.N);
  ZDeflate(R, 0, R.N, Z);
  P := ObjPath(H);
  MkDirs(ParentOf(P));
  If Not GitOom Then WriteObject := FileSave(P, Z, 0, Z.N);
  If Not FileExist(P) Then GitErr := ''#130'criture impossible : ' + P;
  BufFree(R); BufFree(Z);
End;

{ objet libre d'un gros fichier : lu par morceaux, blocs zlib stockes }
{ bloc stocke de N octets de B (a partir de 5) ; Fin : dernier bloc }
Function WofBlk(Var B : TBuf; N, Fin : LongInt; Var A : LongInt;
  O : LongInt) : Boolean;
Begin
  B.P^[0] := Fin;
  B.P^[1] := N And 255; B.P^[2] := (N Shr 8) And 255;
  B.P^[3] := (Not N) And 255; B.P^[4] := ((Not N) Shr 8) And 255;
  A := AdlerUpd(A, B.P, 5, N);
  WofBlk := FWrite(O, B.P, N + 5);
End;

Function WriteObjectFile(T : LongInt; Const Path : String; Var H : TSha)
  : Boolean;
Var F, O, Sz, Pos, N, A, Fin : LongInt; Ch, Hd : TBuf; P, Tmp : String;
    Ok : Boolean;
Begin
  WriteObjectFile := False;
  If Not HashFile(Path, T, H) Then Exit;
  If HasObject(H) Then
  Begin
    WriteObjectFile := True; Exit;
  End;
  F := FOpenR(Path);
  If F < 0 Then Exit;
  Sz := FSize(F);
  P := ObjPath(H);
  MkDirs(ParentOf(P));
  Tmp := P + '.tmp';
  O := FCreate(Tmp);
  If O < 0 Then
  Begin
    FClose(F); Exit;
  End;
  BufInit(Ch); BufInit(Hd);
  BufNeed(Ch, ZChunk + 8);
  Ok := Ch.Cap >= ZChunk + 8;
  A := 1;
  If Ok Then
  Begin
    { en-tete zlib, bloc de l'en-tete de l'objet, puis le fichier en
      blocs de 32 Ko au plus }
    BufByte(Hd, $78); BufByte(Hd, $01);
    Ok := FWrite(O, Hd.P, 2);
    Ch.N := 5;
    BufStr(Ch, TypeName(T) + ' ' + IStr(Sz));
    BufByte(Ch, 0);
    If Sz = 0 Then Fin := 1 Else Fin := 0;
    Ok := Ok And WofBlk(Ch, Ch.N - 5, Fin, A, O);
  End;
  Pos := 0;
  While Ok And (Pos < Sz) Do
  Begin
    N := MinL(ZChunk, Sz - Pos);
    If FReadAt(F, Pos, PBytes(@Ch.P^[5]), N) <> N Then
    Begin
      Ok := False; Break;
    End;
    Pos := Pos + N;
    If Pos >= Sz Then Fin := 1 Else Fin := 0;
    Ok := WofBlk(Ch, N, Fin, A, O);
  End;
  Hd.N := 0;
  PutBE32(Hd, A);
  Ok := Ok And FWrite(O, Hd.P, 4);
  FClose(O); FClose(F);
  BufFree(Ch); BufFree(Hd);
  If Ok Then Ok := FileRen(Tmp, P);
  If Not Ok Then
  Begin
    FileDel(Tmp);
    GitErr := ''#130'criture impossible : ' + P;
  End;
  WriteObjectFile := Ok;
End;

{ ------------------------------------------------------------------ }
{ Pack recu (clone, fetch), dans un fichier : verification, empreintes, }
{ fichier .idx                                                         }
{ ------------------------------------------------------------------ }

Type
  TLongArr = Array[0..$3FFFFFF] Of LongInt;
  TPEnt = Record
    Sha : TSha;
    Ofs, Len, Crc, Typ, Depth, BaseI : LongInt;
    Done : Boolean;
  End;
  TPEntArr = Array[0..$3FFFFF] Of TPEnt;
  PPEntArr = ^TPEntArr;

Var
  IxE : PPEntArr;                      { objets du pack en cours d'indexation }
  IxN : LongInt;
  IxSort : ^TLongArr;

{ base REF_DELTA cherchee parmi les objets deja calcules du pack }
Function IxRefHook(Const H : TSha; Var T, Sz : LongInt; Var D : TBuf;
  Var Fn : String) : Boolean;
Var I : LongInt;
Begin
  IxRefHook := False;
  For I := 0 To IxN - 1 Do
    If IxE^[I].Done And ShaEq(IxE^[I].Sha, H) Then
    Begin
      IxRefHook := PackGet(IxK, IxE^[I].Ofs, T, Sz, D, Fn, 1);
      Exit;
    End;
End;

Procedure IxSortRange(L, R : LongInt);
Var I, J, T : LongInt; P : TSha;
Begin
  I := L; J := R;
  P := IxE^[IxSort^[(L + R) Div 2]].Sha;
  Repeat
    While ShaCmp(IxE^[IxSort^[I]].Sha, P) < 0 Do Inc(I);
    While ShaCmp(IxE^[IxSort^[J]].Sha, P) > 0 Do Dec(J);
    If I <= J Then
    Begin
      T := IxSort^[I]; IxSort^[I] := IxSort^[J]; IxSort^[J] := T;
      Inc(I); Dec(J);
    End;
  Until I > J;
  If L < J Then IxSortRange(L, J);
  If I < R Then IxSortRange(I, R);
End;

{ CRC-32 d'une portion du fichier }
Function CrcFile(H, Ofs, N : LongInt; Var Ch : TBuf) : LongInt;
Var C, K, I, R : LongInt;
Begin
  If Not CrcReady Then CrcInit;
  C := LongInt($FFFFFFFF);
  While N > 0 Do
  Begin
    K := MinL(N, ZChunk);
    R := FReadAt(H, Ofs, Ch.P, K);
    If R <= 0 Then Break;
    For I := 0 To R - 1 Do
      C := CrcTab[(C Xor Ch.P^[I]) And 255] Xor (C Shr 8);
    Ofs := Ofs + R; N := N - R;
  End;
  CrcFile := Not C;
End;

{ objet du pack en cours d'indexation a la position Ofs (parmi les N
  premiers, ranges par position) }
Function IxAt(Ofs, N : LongInt) : LongInt;
Var Lo, Hi, M : LongInt;
Begin
  IxAt := -1;
  Lo := 0; Hi := N - 1;
  While Lo <= Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If IxE^[M].Ofs = Ofs Then
    Begin
      IxAt := M; Exit;
    End;
    If IxE^[M].Ofs < Ofs Then Lo := M + 1 Else Hi := M - 1;
  End;
End;

Procedure IxDone(Cnt : LongInt);
Begin
  If IxE <> Nil Then FreeMem(IxE, (Cnt + 1) * SizeOf(TPEnt));
  IxE := Nil; IxN := 0;
  If Packs[IxK].Loaded And (Packs[IxK].H >= 0) Then FClose(Packs[IxK].H);
  Packs[IxK].H := -1; Packs[IxK].Loaded := False;
  PackRefHookOn := False;
  DcClear;
  BigClear;
End;

{ verifie le pack recu dans le fichier Path, calcule l'empreinte de chaque
  objet et l'enregistre (objects/pack/pack-X.pack et .idx v2) }
Var
  IxTrace : Boolean;                   { /INDEX : trace sur COM1 }
  IxT0 : LongInt;

Function IndexPackFile(Const Path : String) : Boolean;
Var Cnt, I, Ofs, T, Sz, At, OB, U, Left, K, H0, Size, N, Dp : LongInt;
    DCnt, DNext, DStk : ^TLongArr;
    RB, H : TSha; D, Ch, X : TBuf; C : TSha1; Ok : Boolean;
    Nm, Fn, FirstErr : String;
    Tr : Array[0..19] Of Byte;
Begin
  IndexPackFile := False;
  H0 := FOpenR(Path);
  If H0 < 0 Then
  Begin
    GitErr := 'pack re'#135'u illisible'; Exit;
  End;
  Size := FSize(H0);
  BufInit(D); BufInit(Ch); BufInit(X);
  BufNeed(Ch, ZChunk);
  Ch.N := 0;
  If (Size >= 32) And (Ch.Cap >= ZChunk) Then Ch.N := FReadAt(H0, 0, Ch.P, 12);
  If (Ch.N <> 12) Or (BufStrAt(Ch, 0, 4) <> 'PACK') Then
  Begin
    GitErr := 'pack invalide';
    FClose(H0); BufFree(Ch); Exit;
  End;
  Ch.N := 12;
  Cnt := BE32(Ch, 8);
  { somme de controle du pack }
  Sha1Init(C);
  Ofs := 0;
  While Ofs < Size - 20 Do
  Begin
    N := FReadAt(H0, Ofs, Ch.P, MinL(ZChunk, Size - 20 - Ofs));
    If N <= 0 Then Break;
    Sha1Ptr(C, Ch.P, 0, N);
    Ofs := Ofs + N;
    If (Ofs And $FFFFF) < ZChunk Then
      GitProgress('V'#130'rification du pack', Ofs, 0);
  End;
  Sha1Final(C, H);
  N := FReadAt(H0, Size - 20, PBytes(@Tr), 20);
  Ok := N = 20;
  For I := 0 To 19 Do
    If H[I] <> Tr[I] Then Ok := False;
  If Not Ok Then
  Begin
    GitErr := 'somme de contr'#147'le du pack incorrecte';
    FClose(H0); BufFree(Ch); Exit;
  End;
  Packs[IxK].Name := Path; Packs[IxK].H := H0; Packs[IxK].Size := Size;
  Packs[IxK].Loaded := True;
  GetMem(IxE, (Cnt + 1) * SizeOf(TPEnt));
  If IxE = Nil Then
  Begin
    GitErr := 'm'#130'moire insuffisante';
    IxDone(Cnt); BufFree(Ch); Exit;
  End;
  IxN := Cnt;
  { positions, longueurs, objets entiers }
  Ofs := 12;
  For I := 0 To Cnt - 1 Do
  Begin
    IxE^[I].Done := False;
    Ok := PackHdrK(IxK, Ofs, T, Sz, At, OB, RB);
    If Ok Then
    Begin
      ZSrcFile(H0, At);
      If T <= OtTag Then
      Begin
        { empreinte en flux : en-tete puis contenu }
        Sha1Init(ZSha);
        Sha1Str(ZSha, TypeName(T) + ' ' + IStr(Sz));
        Sha1Byte(ZSha, 0);
        ZDstStream(-1, True, 0);
        Ok := ZRun($7FFFFFFF, U) And (ZTotal = Sz);
        If Ok Then
        Begin
          Sha1Final(ZSha, IxE^[I].Sha);
          IxE^[I].Typ := T;
          IxE^[I].Done := True;
        End;
      End
      Else
      Begin
        ZDstStream(-1, False, 0);
        Ok := ZRun($7FFFFFFF, U);
      End;
    End;
    If Not Ok Then
    Begin
      GitErr := 'objet compress'#130' invalide dans le pack (' + IStr(I) + ')';
      IxDone(Cnt); BufFree(Ch); Exit;
    End;
    { profondeur dans la chaine de deltas (bases OFS_DELTA : plus haut
      dans le pack) ; REF_DELTA : a la fin }
    IxE^[I].Depth := 0; IxE^[I].BaseI := -1;
    If T = OtRefDelta Then IxE^[I].Depth := 9999
    Else If T = OtOfsDelta Then
    Begin
      K := IxAt(Ofs - OB, I);
      IxE^[I].BaseI := K;
      If K >= 0 Then IxE^[I].Depth := MinL(IxE^[K].Depth + 1, 9998)
      Else IxE^[I].Depth := 9999;
    End;
    IxE^[I].Ofs := Ofs;
    IxE^[I].Len := At + U - Ofs;
    IxE^[I].Crc := CrcFile(H0, Ofs, IxE^[I].Len, Ch);
    Ofs := At + U;
    If (I And 31) = 0 Then GitProgress('Lecture des objets', I, Cnt);
  End;
  { deltas (les bases REF_DELTA peuvent venir plus loin : passes) }
  PackRefHookOn := True;
  Left := 0;
  For I := 0 To Cnt - 1 Do
    If Not IxE^[I].Done Then Inc(Left);
  { profondeur croissante : la base de chaque delta vient d'etre
    reconstituee (cache) }
  { ordre de resolution : parcours en profondeur de l'arbre des deltas,
    chaine par chaine (chaque delta juste apres sa base, que le cache des
    gros objets garde) ; les REF_DELTA et les orphelins a la fin }
  GetMem(IxSort, (Cnt + 1) * 4);
  GetMem(DCnt, (Cnt + 1) * 4);         { premier enfant }
  GetMem(DNext, (Cnt + 1) * 4);        { frere suivant }
  GetMem(DStk, (Cnt + 1) * 4);         { pile }
  If (IxSort = Nil) Or (DCnt = Nil) Or (DNext = Nil) Or (DStk = Nil) Then
  Begin
    GitErr := 'm'#130'moire insuffisante';
    IxDone(Cnt); BufFree(Ch); Exit;
  End;
  For I := 0 To Cnt - 1 Do
  Begin
    DCnt^[I] := -1; DNext^[I] := -1;
  End;
  For I := Cnt - 1 DownTo 0 Do
    If IxE^[I].BaseI >= 0 Then
    Begin
      DNext^[I] := DCnt^[IxE^[I].BaseI];
      DCnt^[IxE^[I].BaseI] := I;
    End;
  N := 0;
  For I := 0 To Cnt - 1 Do
    If IxE^[I].BaseI < 0 Then
    Begin
      Sz := 1; DStk^[0] := I;
      While Sz > 0 Do
      Begin
        Dec(Sz);
        K := DStk^[Sz];
        IxSort^[N] := K; Inc(N);
        K := DCnt^[K];
        While K >= 0 Do
        Begin
          DStk^[Sz] := K; Inc(Sz);
          K := DNext^[K];
        End;
      End;
    End;
  FreeMem(DNext, (Cnt + 1) * 4);
  FreeMem(DStk, (Cnt + 1) * 4);
  FirstErr := '';
  Repeat
    K := Left;
    For Dp := 0 To N - 1 Do
    Begin
      I := IxSort^[Dp];
      PgShaOnly := DCnt^[I] < 0;
      PgKeep := Not PgShaOnly;
      PgShaSet := False;
      If Not IxE^[I].Done Then
        If PackGet(IxK, IxE^[I].Ofs, T, Sz, D, Fn, 0) Then
        Begin
          If PgShaSet Then
          Begin
            IxE^[I].Sha := PgSha;
            Ok := True;
          End
          Else If Fn <> '' Then
          Begin
            Ok := BigShaOf(Fn, IxE^[I].Sha);
            If Not Ok Then Ok := HashFile(Fn, T, IxE^[I].Sha);
          End
          Else
          Begin
            ObjHash(T, D, 0, D.N, IxE^[I].Sha);
            Ok := True;
          End;
          If Ok Then
          Begin
            IxE^[I].Typ := T;
            IxE^[I].Done := True;
            Dec(Left);
            If ((Left Mod 16) = 0) Or (Sz > BigObj) Then
              GitProgress('R'#130'solution des deltas', Cnt - Left, Cnt);
            If IxTrace And ((Sz > BigObj) Or ((Left Mod 200) = 0)) Then
              Log('GITCLI : objet ' + IStr(Cnt - Left) + '/' + IStr(Cnt) +
                ' ' + IStr(Sz) + ' o, ' + IStr(MsTick - IxT0) + ' ms');
          End;
        End
        Else If FirstErr = '' Then FirstErr := GitErr;
    End;
  Until (Left = 0) Or (Left = K);
  PgShaOnly := False; PgKeep := False;
  FreeMem(DCnt, (Cnt + 1) * 4);
  FreeMem(IxSort, (Cnt + 1) * 4);
  PackRefHookOn := False;
  If Left > 0 Then
  Begin
    GitErr := IStr(Left) + ' objet(s) du pack sans base';
    If FirstErr <> '' Then GitErr := GitErr + ' (' + FirstErr + ')';
    IxDone(Cnt); BufFree(D); BufFree(Ch); Exit;
  End;
  { .idx version 2 }
  GetMem(IxSort, (Cnt + 1) * 4);
  For I := 0 To Cnt - 1 Do IxSort^[I] := I;
  If Cnt > 1 Then IxSortRange(0, Cnt - 1);
  X.N := 0;
  PutBE32(X, LongInt($FF744F63)); PutBE32(X, 2);
  K := 0;
  For I := 0 To 255 Do
  Begin
    While (K < Cnt) And (IxE^[IxSort^[K]].Sha[0] <= I) Do Inc(K);
    PutBE32(X, K);
  End;
  For I := 0 To Cnt - 1 Do BufMem(X, IxE^[IxSort^[I]].Sha, 20);
  For I := 0 To Cnt - 1 Do PutBE32(X, IxE^[IxSort^[I]].Crc);
  For I := 0 To Cnt - 1 Do PutBE32(X, IxE^[IxSort^[I]].Ofs);
  BufMem(X, Tr, 20);
  Sha1Init(C);
  Sha1Mem(C, X, 0, X.N);
  Sha1Final(C, RB);
  BufMem(X, RB, 20);
  FreeMem(IxSort, (Cnt + 1) * 4);
  IxDone(Cnt);
  Nm := ComDir + PS + 'objects' + PS + 'pack';
  MkDirs(Nm);
  Nm := Nm + PS + 'pack-' + ShaHex(H);
  Ok := Not GitOom;
  If Ok Then
  Begin
    FileDel(Nm + '.pack');
    Ok := FileRen(Path, Nm + '.pack');
    If Not Ok Then Ok := FileCopy(Path, Nm + '.pack');
    Ok := Ok And FileSave(Nm + '.idx', X, 0, X.N);
  End;
  If Not Ok Then GitErr := ''#130'criture du pack impossible';
  BufFree(D); BufFree(Ch); BufFree(X);
  PacksRead := False;
  IndexPackFile := Ok;
End;

{ pack en memoire (tests) : enregistre dans un fichier puis indexe }
Function IndexPack(Var P : TBuf) : Boolean;
Var Tmp : String;
Begin
  Tmp := TmpPath('recv.pack');
  IndexPack := FileSave(Tmp, P, 0, P.N) And IndexPackFile(Tmp);
  FileDel(Tmp);
End;

{ ------------------------------------------------------------------ }
{ Pack a envoyer (push) : objets non deltifies                         }
{ ------------------------------------------------------------------ }

Procedure PackBegin(Var P : TBuf; Cnt : LongInt);
Begin
  P.N := 0;
  BufStr(P, 'PACK');
  PutBE32(P, 2);
  PutBE32(P, Cnt);
End;

Procedure PackAdd(Var P : TBuf; T : LongInt; Var D : TBuf);
Var Sz, C : LongInt;
Begin
  Sz := D.N;
  C := (T Shl 4) Or (Sz And 15);
  Sz := Sz Shr 4;
  While Sz > 0 Do
  Begin
    BufByte(P, C Or 128);
    C := Sz And 127;
    Sz := Sz Shr 7;
  End;
  BufByte(P, C);
  ZDeflate(D, 0, D.N, P);
End;

{ ajoute un gros objet (fichier Fn) : blocs zlib stockes, lus par
  morceaux }
Function PackAddFile(Var P : TBuf; T : LongInt; Const Fn : String)
  : Boolean;
Var F, Sz, C, Pos, N, A, Fin : LongInt;
Begin
  PackAddFile := False;
  F := FOpenR(Fn);
  If F < 0 Then Exit;
  Sz := FSize(F);
  C := (T Shl 4) Or (Sz And 15);
  N := Sz Shr 4;
  While N > 0 Do
  Begin
    BufByte(P, C Or 128);
    C := N And 127;
    N := N Shr 7;
  End;
  BufByte(P, C);
  BufByte(P, $78); BufByte(P, $01);
  A := 1; Pos := 0;
  Repeat
    N := MinL(ZChunk, Sz - Pos);
    If Pos + N >= Sz Then Fin := 1 Else Fin := 0;
    BufByte(P, Fin);
    BufByte(P, N And 255); BufByte(P, (N Shr 8) And 255);
    BufByte(P, (Not N) And 255); BufByte(P, ((Not N) Shr 8) And 255);
    BufNeed(P, P.N + N);
    If P.N + N > P.Cap Then Break;
    If (N > 0) And (FReadAt(F, Pos, PBytes(@P.P^[P.N]), N) <> N) Then Break;
    A := AdlerUpd(A, P.P, P.N, N);
    P.N := P.N + N;
    Pos := Pos + N;
  Until Pos >= Sz;
  FClose(F);
  PutBE32(P, A);
  PackAddFile := (Pos >= Sz) And Not GitOom;
End;

Procedure PackEnd(Var P : TBuf);
Var C : TSha1; H : TSha;
Begin
  Sha1Init(C);
  Sha1Mem(C, P, 0, P.N);
  Sha1Final(C, H);
  BufMem(P, H, 20);
End;
{ ==================================================================== }
{ Listes de fichiers (arbres aplatis, index, dossier de travail)        }
{ ==================================================================== }

Type
  TFlatE = Record
    Path : String;
    Sha, Old : TSha;
    Mode, Size, MTime, Flag : LongInt;
  End;
  TFlatArr = Array[0..$FFFFF] Of TFlatE;
  PFlatArr = ^TFlatArr;
  TFlat = Record
    E : PFlatArr;
    N, Cap : LongInt;
  End;

Procedure FlatInit(Var F : TFlat);
Begin
  F.E := Nil; F.N := 0; F.Cap := 0;
End;

Procedure FlatFree(Var F : TFlat);
Begin
  If F.E <> Nil Then FreeMem(F.E, F.Cap * SizeOf(TFlatE));
  FlatInit(F);
End;

Function FlatAdd(Var F : TFlat; Const P : String) : LongInt;
Var Q : PFlatArr; C : LongInt;
Begin
  If F.N >= F.Cap Then
  Begin
    C := F.Cap * 2;
    If C < 64 Then C := 64;
    GetMem(Q, C * SizeOf(TFlatE));
    If F.N > 0 Then Move(F.E^[0], Q^[0], F.N * SizeOf(TFlatE));
    If F.E <> Nil Then FreeMem(F.E, F.Cap * SizeOf(TFlatE));
    F.E := Q; F.Cap := C;
  End;
  F.E^[F.N].Path := P;
  F.E^[F.N].Sha := ShaZero; F.E^[F.N].Old := ShaZero;
  F.E^[F.N].Mode := $81A4;             { 100644 }
  F.E^[F.N].Size := 0; F.E^[F.N].MTime := 0; F.E^[F.N].Flag := 0;
  FlatAdd := F.N;
  Inc(F.N);
End;

Procedure FlatSortR(Var F : TFlat; L, R : LongInt);
Var I, J : LongInt; P : String; T : TFlatE;
Begin
  I := L; J := R;
  P := F.E^[(L + R) Div 2].Path;
  Repeat
    While F.E^[I].Path < P Do Inc(I);
    While F.E^[J].Path > P Do Dec(J);
    If I <= J Then
    Begin
      T := F.E^[I]; F.E^[I] := F.E^[J]; F.E^[J] := T;
      Inc(I); Dec(J);
    End;
  Until I > J;
  If L < J Then FlatSortR(F, L, J);
  If I < R Then FlatSortR(F, I, R);
End;

Procedure FlatSort(Var F : TFlat);
Begin
  If F.N > 1 Then FlatSortR(F, 0, F.N - 1);
End;

{ position du chemin P (liste triee), -1 si absent }
Function FlatLower(Var F : TFlat; Const P : String) : LongInt;
Var Lo, Hi, M : LongInt;
Begin
  Lo := 0; Hi := F.N;
  While Lo < Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If F.E^[M].Path < P Then Lo := M + 1 Else Hi := M;
  End;
  FlatLower := Lo;
End;

Function FlatFind(Var F : TFlat; Const P : String) : LongInt;
Var Lo, Hi, M : LongInt;
Begin
  FlatFind := -1;
  Lo := 0; Hi := F.N - 1;
  While Lo <= Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If F.E^[M].Path = P Then
    Begin
      FlatFind := M; Exit;
    End;
    If F.E^[M].Path < P Then Lo := M + 1 Else Hi := M - 1;
  End;
End;

Procedure FlatCopy(Var D, S : TFlat);
Var I, K : LongInt;
Begin
  D.N := 0;
  For I := 0 To S.N - 1 Do
  Begin
    K := FlatAdd(D, S.E^[I].Path);
    D.E^[K] := S.E^[I];
  End;
End;

{ ==================================================================== }
{ References (HEAD, refs/heads, refs/remotes, packed-refs) et config    }
{ ==================================================================== }

{ contenu du dossier Dir dans L (nom, Mode = 1 pour un dossier, taille,
  date) ; sans . et .. (ni .git si SkipGit) }
Procedure DirList(Const Dir : String; Var L : TFlat; SkipGit : Boolean);
Var SR : TFind; K, A : LongInt; Nm : String; Ok : Boolean;
Begin
  If (Dir <> '') And (Dir[Length(Dir)] = PS) Then
    Ok := FindFirstF(Dir + AllFiles, SR)
  Else Ok := FindFirstF(Dir + PS + AllFiles, SR);
  While Ok Do
  Begin
    Nm := FindName(SR);
    A := FindAttr(SR);
    If (Nm <> '.') And (Nm <> '..') And (Nm <> '') And
       (Not SkipGit Or (LowStr(Nm) <> '.git')) And ((A And 8) = 0) Then
    Begin
      K := FlatAdd(L, Nm);
      L.E^[K].Mode := Ord((A And $10) <> 0);
      L.E^[K].Size := FindSize(SR);
      L.E^[K].MTime := FindTime(SR);
    End;
    Ok := FindNextF(SR);
  End;
  FindCloseF(SR);
End;

{ fichiers propres a l'arbre de travail (HEAD, index, etats) : GitDir ;
  le reste (objets, references, config) : ComDir }
Function PerWorktree(Const Rel : String) : Boolean;
Var R : Boolean;
Begin
  R := (Rel = 'HEAD') Or (Rel = 'index') Or (Rel = 'ORIG_HEAD') Or
    (Rel = 'FETCH_HEAD') Or (Copy(Rel, 1, 6) = 'MERGE_') Or
    (Copy(Rel, 1, 7) = 'REBASE_') Or (Copy(Rel, 1, 7) = 'rebase-') Or
    (Copy(Rel, 1, 12) = 'CHERRY_PICK_') Or (Copy(Rel, 1, 7) = 'REVERT_') Or
    (Copy(Rel, 1, 6) = 'BISECT') Or (Copy(Rel, 1, 12) = 'refs/bisect/') Or
    (Rel = 'logs/HEAD') Or (Copy(Rel, 1, 9) = 'sequencer') Or
    (Copy(Rel, 1, 10) = 'AUTO_MERGE') Or (Rel = 'COMMIT_EDITMSG') Or
    (Copy(Rel, 1, 6) = 'gitdir') Or (Rel = 'commondir') Or
    (Copy(Rel, 1, 7) = 'locked');
  PerWorktree := R;
End;

Function GitPath(Const Rel : String) : String;
Var R : String;
Begin
  If (ComDir = '') Or (ComDir = GitDir) Or PerWorktree(Rel) Then
    R := GitDir + PS + OsPath(Rel)
  Else R := ComDir + PS + OsPath(Rel);
  GitPath := R;
End;

Function FirstLine(Var B : TBuf) : String;
Var I : LongInt;
Begin
  I := 0;
  While (I < B.N) And (B.P^[I] <> 10) And (B.P^[I] <> 13) Do Inc(I);
  FirstLine := BufStrAt(B, 0, I);
End;

{ ligne K (0...) d'un tampon de texte ; faux apres la derniere }
Function BufLine(Var B : TBuf; Var Pos : LongInt; Var S : String) : Boolean;
Var I : LongInt;
Begin
  BufLine := False;
  If Pos >= B.N Then Exit;
  I := Pos;
  While (I < B.N) And (B.P^[I] <> 10) Do Inc(I);
  S := BufStrAt(B, Pos, I - Pos);
  If (S <> '') And (S[Length(S)] = #13) Then Delete(S, Length(S), 1);
  Pos := I + 1;
  BufLine := True;
End;

Function PackedRef(Const Name : String; Var H : TSha) : Boolean;
Var B : TBuf; P : LongInt; S : String;
Begin
  PackedRef := False;
  BufInit(B);
  If FileLoad(GitPath('packed-refs'), B) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do
      If (Length(S) > 41) And (S[1] <> '#') And (S[1] <> '^') And
         (Copy(S, 42, 255) = Name) Then
      Begin
        PackedRef := ShaParse(S, H);
        Break;
      End;
  End;
  BufFree(B);
End;

{ empreinte d'une reference (suit les references symboliques) }
Function RefRead(Name : String; Var H : TSha) : Boolean;
Var B : TBuf; S : String; K : LongInt;
Begin
  RefRead := False;
  BufInit(B);
  For K := 1 To 5 Do
  Begin
    If FileLoad(GitPath(Name), B) Then
    Begin
      S := TrimS(FirstLine(B));
      If Copy(S, 1, 5) = 'ref: ' Then
      Begin
        Name := TrimS(Copy(S, 6, 255));
        Continue;
      End;
      RefRead := ShaParse(S, H);
    End
    Else RefRead := PackedRef(Name, H);
    Break;
  End;
  BufFree(B);
End;

{ branche de HEAD ('' : HEAD detachee) }
Function HeadRef : String;
Var B : TBuf; S : String;
Begin
  HeadRef := '';
  BufInit(B);
  If FileLoad(GitPath('HEAD'), B) Then
  Begin
    S := TrimS(FirstLine(B));
    If Copy(S, 1, 5) = 'ref: ' Then HeadRef := TrimS(Copy(S, 6, 255));
  End;
  BufFree(B);
End;

Function HeadBranch : String;
Var S : String;
Begin
  S := HeadRef;
  If Copy(S, 1, 11) = 'refs/heads/' Then Delete(S, 1, 11);
  HeadBranch := S;
End;

Function RefWrite(Const Name : String; Const H : TSha) : Boolean;
Var P : String;
Begin
  P := GitPath(Name);
  MkDirs(ParentOf(P));
  RefWrite := FileSaveStr(P, ShaHex(H) + #10);
End;

Procedure SetHead(Const Ref : String);
Begin
  If FileSaveStr(GitPath('HEAD'), 'ref: ' + Ref + #10) Then ;
End;

{ supprime une reference (fichier et ligne de packed-refs) }
Procedure RefDelete(Const Name : String);
Var B, O : TBuf; P : LongInt; S : String; Skip : Boolean;
Begin
  FileDel(GitPath(Name));
  BufInit(B); BufInit(O);
  If FileLoad(GitPath('packed-refs'), B) Then
  Begin
    P := 0; Skip := False;
    While BufLine(B, P, S) Do
    Begin
      If (S <> '') And (S[1] = '^') And Skip Then Continue;
      Skip := (Length(S) > 41) And (Copy(S, 42, 255) = Name);
      If Not Skip Then
      Begin
        BufStr(O, S); BufByte(O, 10);
      End;
    End;
    If FileSave(GitPath('packed-refs'), O, 0, O.N) Then ;
  End;
  BufFree(B); BufFree(O);
End;

Const
  MaxRefs = 1000;

Type
  TRefs = Record
    N : LongInt;
    Name : Array[0..MaxRefs - 1] Of String[120];
    Sha : Array[0..MaxRefs - 1] Of TSha;
  End;
  PRefs = ^TRefs;

Procedure RefsAdd(Var R : TRefs; Const Nm : String; Const H : TSha);
Var I : LongInt;
Begin
  For I := 0 To R.N - 1 Do
    If R.Name[I] = Nm Then
    Begin
      R.Sha[I] := H; Exit;
    End;
  If R.N >= MaxRefs Then Exit;
  R.Name[R.N] := Nm; R.Sha[R.N] := H;
  Inc(R.N);
End;

Procedure RefsScanDir(Var R : TRefs; Const Rel : String);
Var B : TBuf; H : TSha; L : TFlat; J : LongInt;
Begin
  FlatInit(L);
  DirList(GitPath(Rel), L, False);
  BufInit(B);
  For J := 0 To L.N - 1 Do
    If L.E^[J].Mode <> 0 Then RefsScanDir(R, Rel + '/' + L.E^[J].Path)
    Else If FileLoad(GitPath(Rel + '/' + L.E^[J].Path), B) Then
      If ShaParse(TrimS(FirstLine(B)), H) Then
        RefsAdd(R, Rel + '/' + L.E^[J].Path, H);
  BufFree(B);
  FlatFree(L);
End;

{ references sous Prefix (refs/heads, refs/remotes/origin, refs/tags) }
Procedure RefsList(Var R : TRefs; Const Prefix : String);
Var B : TBuf; P : LongInt; S : String; H : TSha; I, J : LongInt; T : String;
    TH : TSha;
Begin
  R.N := 0;
  BufInit(B);
  If FileLoad(GitPath('packed-refs'), B) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do
      If (Length(S) > 41) And (S[1] <> '#') And (S[1] <> '^') And
         (Copy(S, 42, Length(Prefix)) = Prefix) Then
        If ShaParse(S, H) Then RefsAdd(R, Copy(S, 42, 255), H);
  End;
  BufFree(B);
  T := Prefix;
  If (T <> '') And (T[Length(T)] = '/') Then Delete(T, Length(T), 1);
  If DirExist(GitPath(T)) Then RefsScanDir(R, T);
  { tri par nom }
  For I := 0 To R.N - 2 Do
    For J := I + 1 To R.N - 1 Do
      If R.Name[J] < R.Name[I] Then
      Begin
        T := R.Name[I]; R.Name[I] := R.Name[J]; R.Name[J] := T;
        TH := R.Sha[I]; R.Sha[I] := R.Sha[J]; R.Sha[J] := TH;
      End;
End;

{ config : [Sect "Sub"] Key = Value }
{ (OS2PC, comme WPC : le resultat d'une fonction String vit dans un anneau de tampons
  temporaires ; il est affecte une seule fois, a la fin) }
Function CfgGet(Const Sect, Sub, Key : String) : String;
Var B : TBuf; P, K : LongInt; S, Cur, W, R : String;
Begin
  R := '';
  BufInit(B);
  If FileLoad(GitPath('config'), B) Then
  Begin
    P := 0; Cur := '';
    W := LowStr(Sect);
    If Sub <> '' Then W := W + ' "' + Sub + '"';
    While BufLine(B, P, S) Do
    Begin
      S := TrimS(S);
      If (S <> '') And (S[1] = '[') Then
      Begin
        Cur := Copy(S, 2, Length(S) - 2);
        K := Pos(' ', Cur);
        If K = 0 Then Cur := LowStr(Cur)
        Else Cur := LowStr(Copy(Cur, 1, K - 1)) + Copy(Cur, K, 255);
      End
      Else If Cur = W Then
      Begin
        K := Pos('=', S);
        If (K > 0) And (LowStr(TrimS(Copy(S, 1, K - 1))) = LowStr(Key)) Then
          R := TrimS(Copy(S, K + 1, 255));
      End;
    End;
  End;
  BufFree(B);
  CfgGet := R;
End;

Procedure CfgSet(Const Sect, Sub, Key, Value : String);
Var B, O : TBuf; P, K : LongInt; S, Cur, W, T : String; Done, InS : Boolean;
Begin
  BufInit(B); BufInit(O);
  If FileLoad(GitPath('config'), B) Then ;
  P := 0; Cur := ''; Done := False; InS := False;
  W := LowStr(Sect);
  If Sub <> '' Then W := W + ' "' + Sub + '"';
  While BufLine(B, P, S) Do
  Begin
    T := TrimS(S);
    If (T <> '') And (T[1] = '[') Then
    Begin
      If InS And Not Done Then
      Begin
        BufStr(O, #9 + Key + ' = ' + Value + #10); Done := True;
      End;
      Cur := Copy(T, 2, Length(T) - 2);
      K := Pos(' ', Cur);
      If K = 0 Then Cur := LowStr(Cur)
      Else Cur := LowStr(Copy(Cur, 1, K - 1)) + Copy(Cur, K, 255);
      InS := Cur = W;
    End
    Else If InS And Not Done Then
    Begin
      K := Pos('=', T);
      If (K > 0) And (LowStr(TrimS(Copy(T, 1, K - 1))) = LowStr(Key)) Then
      Begin
        S := #9 + Key + ' = ' + Value; Done := True;
      End;
    End;
    BufStr(O, S + #10);
  End;
  If Not Done Then
  Begin
    If Not InS Then
      If Sub = '' Then BufStr(O, '[' + Sect + ']' + #10)
      Else BufStr(O, '[' + Sect + ' "' + Sub + '"]' + #10);
    BufStr(O, #9 + Key + ' = ' + Value + #10);
  End;
  If FileSave(GitPath('config'), O, 0, O.N) Then ;
  BufFree(B); BufFree(O);
End;

{ ==================================================================== }
{ Index (.git/index, version 2)                                         }
{ ==================================================================== }

Function IndexRead(Var F : TFlat) : Boolean;
Var B : TBuf; N, I, O, L, K, Ver : LongInt;
Begin
  IndexRead := False;
  F.N := 0;
  BufInit(B);
  If Not FileLoad(GitPath('index'), B) Then
  Begin
    BufFree(B);
    IndexRead := True;                 { pas d'index : vide }
    Exit;
  End;
  If (B.N < 32) Or (BufStrAt(B, 0, 4) <> 'DIRC') Then
  Begin
    GitErr := 'index invalide'; BufFree(B); Exit;
  End;
  Ver := BE32(B, 4);
  If (Ver < 2) Or (Ver > 3) Then
  Begin
    GitErr := 'index version ' + IStr(Ver) + ' non prise en charge';
    BufFree(B); Exit;
  End;
  N := BE32(B, 8);
  O := 12;
  For I := 0 To N - 1 Do
  Begin
    If O + 62 > B.N Then Break;
    L := (B.P^[O + 60] Shl 8) Or B.P^[O + 61];
    K := L And $FFF;
    If (Ver = 3) And ((L And $4000) <> 0) Then
    Begin
      K := FlatAdd(F, BufStrAt(B, O + 64, K));
      L := 64;
    End
    Else
    Begin
      K := FlatAdd(F, BufStrAt(B, O + 62, K));
      L := 62;
    End;
    F.E^[K].MTime := BE32(B, O + 8);
    F.E^[K].Mode := BE32(B, O + 24);
    F.E^[K].Size := BE32(B, O + 36);
    ShaFrom(B, O + 40, F.E^[K].Sha);
    { longueur : multiple de 8 avec au moins un octet nul }
    L := L + Length(F.E^[K].Path);
    O := O + ((L + 8) Div 8) * 8;
  End;
  BufFree(B);
  FlatSort(F);
  IndexRead := True;
End;

Function IndexWrite(Var F : TFlat) : Boolean;
Var B : TBuf; I, J, L : LongInt; C : TSha1; H : TSha;
Begin
  BufInit(B);
  BufStr(B, 'DIRC');
  PutBE32(B, 2);
  PutBE32(B, F.N);
  For I := 0 To F.N - 1 Do
  Begin
    PutBE32(B, F.E^[I].MTime); PutBE32(B, 0);     { ctime }
    PutBE32(B, F.E^[I].MTime); PutBE32(B, 0);     { mtime }
    PutBE32(B, 0); PutBE32(B, 0);                 { dev, ino }
    PutBE32(B, F.E^[I].Mode);
    PutBE32(B, 0); PutBE32(B, 0);                 { uid, gid }
    PutBE32(B, F.E^[I].Size);
    BufMem(B, F.E^[I].Sha, 20);
    L := MinL(Length(F.E^[I].Path), $FFF);
    BufByte(B, L Shr 8); BufByte(B, L And 255);
    BufStr(B, F.E^[I].Path);
    L := 62 + Length(F.E^[I].Path);
    For J := 1 To ((L + 8) Div 8) * 8 - L Do BufByte(B, 0);
  End;
  Sha1Init(C);
  Sha1Mem(C, B, 0, B.N);
  Sha1Final(C, H);
  BufMem(B, H, 20);
  IndexWrite := FileSave(GitPath('index'), B, 0, B.N);
  BufFree(B);
End;

{ ==================================================================== }
{ Arbres et commits                                                     }
{ ==================================================================== }

Function OctVal(Const S : String) : LongInt;
Var V, I : LongInt;
Begin
  V := 0;
  For I := 1 To Length(S) Do V := V * 8 + Ord(S[I]) - 48;
  OctVal := V;
End;

Function OctStr(V : LongInt) : String;
Var S : String;
Begin
  S := '';
  Repeat
    S := Chr(48 + (V And 7)) + S;
    V := V Shr 3;
  Until V = 0;
  OctStr := S;
End;

{ arbre H aplati (fichiers seulement, chemins Prefix + nom) -> F }
Function TreeFlat(Const H : TSha; Const Prefix : String; Var F : TFlat)
  : Boolean;
Var D : TBuf; T, P, Q, M, K : LongInt; Nm, Md : String; S : TSha;
Begin
  TreeFlat := False;
  BufInit(D);
  If Not ReadObject(H, T, D) Or (T <> OtTree) Then
  Begin
    BufFree(D); Exit;
  End;
  P := 0;
  While P < D.N Do
  Begin
    Q := P;
    While (Q < D.N) And (D.P^[Q] <> 32) Do Inc(Q);
    Md := BufStrAt(D, P, Q - P);
    P := Q + 1; Q := P;
    While (Q < D.N) And (D.P^[Q] <> 0) Do Inc(Q);
    Nm := BufStrAt(D, P, Q - P);
    ShaFrom(D, Q + 1, S);
    P := Q + 21;
    M := OctVal(Md);
    If M = $4000 Then
    Begin
      If Not TreeFlat(S, Prefix + Nm + '/', F) Then
      Begin
        BufFree(D); Exit;
      End;
    End
    Else
    Begin
      K := FlatAdd(F, Prefix + Nm);
      F.E^[K].Sha := S; F.E^[K].Mode := M;
    End;
  End;
  BufFree(D);
  TreeFlat := True;
End;

{ ecrit les arbres de la liste triee F (a partir de I, sous Prefix) }
Function TreeBuild(Var F : TFlat; Var I : LongInt; Const Prefix : String;
  Var H : TSha) : Boolean;
Var D : TBuf; R, Dir : String; K : LongInt; Sub : TSha;
Begin
  TreeBuild := False;
  BufInit(D);
  While (I < F.N) And (Copy(F.E^[I].Path, 1, Length(Prefix)) = Prefix) Do
  Begin
    R := Copy(F.E^[I].Path, Length(Prefix) + 1, 255);
    K := Pos('/', R);
    If K > 0 Then
    Begin
      Dir := Copy(R, 1, K - 1);
      If Not TreeBuild(F, I, Prefix + Dir + '/', Sub) Then
      Begin
        BufFree(D); Exit;
      End;
      BufStr(D, '40000 ' + Dir);
      BufByte(D, 0);
      BufMem(D, Sub, 20);
    End
    Else
    Begin
      BufStr(D, OctStr(F.E^[I].Mode) + ' ' + R);
      BufByte(D, 0);
      BufMem(D, F.E^[I].Sha, 20);
      Inc(I);
    End;
  End;
  TreeBuild := WriteObject(OtTree, D, H);
  BufFree(D);
End;

Function TreeFromFlat(Var F : TFlat; Var H : TSha) : Boolean;
Var I : LongInt;
Begin
  I := 0;
  TreeFromFlat := TreeBuild(F, I, '', H);
End;

Const
  MaxParents = 8;

Type
  TCommit = Record
    Tree : TSha;
    Parent : Array[0..MaxParents - 1] Of TSha;
    PN : LongInt;
    Author, Committer : String;        { Nom <courriel> }
    ATime, CTime : LongInt;            { secondes Unix }
    Summary : String;                  { premiere ligne du message }
  End;

Function ParseIdent(Const S : String; Var Who : String; Var Tm : LongInt)
  : Boolean;
Var K, E : LongInt; R : String;
Begin
  K := Pos('>', S);
  Who := Copy(S, 1, K);
  R := TrimS(Copy(S, K + 1, 255));
  K := Pos(' ', R);
  If K > 0 Then R := Copy(R, 1, K - 1);
  Val(R, Tm, E);
  ParseIdent := E = 0;
End;

{ commit H : en-tete et resume ; Msg (si non Nil) recoit le message }
Function CommitRead(Const H : TSha; Var C : TCommit; Msg : Pointer)
  : Boolean;
Var D : TBuf; T, P : LongInt; S : String; M : ^TBuf;
Begin
  CommitRead := False;
  C.PN := 0; C.Author := ''; C.Committer := ''; C.Summary := '';
  C.ATime := 0; C.CTime := 0;
  BufInit(D);
  If Not ReadObject(H, T, D) Or (T <> OtCommit) Then
  Begin
    BufFree(D); Exit;
  End;
  P := 0;
  While BufLine(D, P, S) Do
  Begin
    If S = '' Then Break;
    If Copy(S, 1, 5) = 'tree ' Then
    Begin
      If ShaParse(Copy(S, 6, 40), C.Tree) Then ;
    End
    Else If Copy(S, 1, 7) = 'parent ' Then
    Begin
      If C.PN < MaxParents Then
      Begin
        If ShaParse(Copy(S, 8, 40), C.Parent[C.PN]) Then Inc(C.PN);
      End;
    End
    Else If Copy(S, 1, 7) = 'author ' Then
    Begin
      If ParseIdent(Copy(S, 8, 255), C.Author, C.ATime) Then ;
    End
    Else If Copy(S, 1, 10) = 'committer ' Then
    Begin
      If ParseIdent(Copy(S, 11, 255), C.Committer, C.CTime) Then ;
    End;
  End;
  If Msg <> Nil Then
  Begin
    M := Msg;
    M^.N := 0;
    BufAppend(M^, D, P, D.N - P);
  End;
  While BufLine(D, P, S) Do
    If TrimS(S) <> '' Then
    Begin
      C.Summary := S; Break;
    End;
  BufFree(D);
  CommitRead := True;
End;

Function NowUnix : LongInt; Forward;

Var
  UserName, UserEmail : String;        { auteur des commits }

{ ecrit un commit ; Parents : 0, 1 ou 2 }
Function CommitWrite(Const Tree : TSha; Var Par : Array Of TSha;
  PN : LongInt; Var Msg : TBuf; Var H : TSha) : Boolean;
Var D : TBuf; I : LongInt; Id : String;
Begin
  BufInit(D);
  BufStr(D, 'tree ' + ShaHex(Tree) + #10);
  For I := 0 To PN - 1 Do BufStr(D, 'parent ' + ShaHex(Par[I]) + #10);
  Id := UserName + ' <' + UserEmail + '> ' + IStr(NowUnix) + ' +0000';
  BufStr(D, 'author ' + Id + #10);
  BufStr(D, 'committer ' + Id + #10#10);
  BufAppend(D, Msg, 0, Msg.N);
  If (Msg.N = 0) Or (Msg.P^[Msg.N - 1] <> 10) Then BufByte(D, 10);
  CommitWrite := WriteObject(OtCommit, D, H);
  BufFree(D);
End;

{ arbre aplati d'un commit (vide si H est nul) }
Function CommitFlat(Const H : TSha; Var F : TFlat) : Boolean;
Var C : TCommit;
Begin
  F.N := 0;
  CommitFlat := True;
  If ShaIsZero(H) Then Exit;
  CommitFlat := False;
  If Not CommitRead(H, C, Nil) Then Exit;
  If Not TreeFlat(C.Tree, '', F) Then Exit;
  FlatSort(F);
  CommitFlat := True;
End;

{ ==================================================================== }
{ Ensembles d'empreintes (table de hachage)                             }
{ ==================================================================== }

Type
  TShaSetArr = Array[0..$3FFFFF] Of TSha;
  TShaSet = Record
    H : ^TShaSetArr;
    Cap, N : LongInt;
  End;

Procedure SetInit(Var S : TShaSet; Cap : LongInt);
Var I : LongInt;
Begin
  S.Cap := 1024;
  While S.Cap < Cap * 2 Do S.Cap := S.Cap * 2;
  GetMem(S.H, S.Cap * 20);
  For I := 0 To S.Cap - 1 Do S.H^[I] := ShaZero;
  S.N := 0;
End;

Procedure SetFree(Var S : TShaSet);
Begin
  If S.H <> Nil Then FreeMem(S.H, S.Cap * 20);
  S.H := Nil; S.N := 0;
End;

Function SetSlot(Var S : TShaSet; Const K : TSha) : LongInt;
Var I : LongInt;
Begin
  I := ((K[0] Shl 16) Or (K[1] Shl 8) Or K[2]) And (S.Cap - 1);
  While Not ShaIsZero(S.H^[I]) And Not ShaEq(S.H^[I], K) Do
    I := (I + 1) And (S.Cap - 1);
  SetSlot := I;
End;

Function SetHas(Var S : TShaSet; Const K : TSha) : Boolean;
Begin
  SetHas := ShaEq(S.H^[SetSlot(S, K)], K);
End;

{ ajoute ; faux s'il y etait deja }
Function SetAdd(Var S : TShaSet; Const K : TSha) : Boolean;
Var I, J : LongInt; Old : ^TShaSetArr; OC : LongInt;
Begin
  SetAdd := False;
  I := SetSlot(S, K);
  If ShaEq(S.H^[I], K) Then Exit;
  S.H^[I] := K;
  Inc(S.N);
  SetAdd := True;
  If S.N * 2 > S.Cap Then
  Begin
    Old := S.H; OC := S.Cap;
    S.Cap := S.Cap * 2;
    GetMem(S.H, S.Cap * 20);
    For J := 0 To S.Cap - 1 Do S.H^[J] := ShaZero;
    For J := 0 To OC - 1 Do
      If Not ShaIsZero(Old^[J]) Then S.H^[SetSlot(S, Old^[J])] := Old^[J];
    FreeMem(Old, OC * 20);
  End;
End;

{ ancetres de H (commits) dans S }
Procedure Ancestors(Const H : TSha; Var S : TShaSet);
Var Q : ^TShaSetArr; QN, QCap, I : LongInt; C : TCommit; X : TSha;
    NQ : ^TShaSetArr;
Begin
  If ShaIsZero(H) Then Exit;
  QCap := 256;
  GetMem(Q, QCap * 20);
  QN := 1; Q^[0] := H;
  While QN > 0 Do
  Begin
    Dec(QN);
    X := Q^[QN];
    If Not SetAdd(S, X) Then Continue;
    If Not CommitRead(X, C, Nil) Then Continue;
    For I := 0 To C.PN - 1 Do
    Begin
      If QN >= QCap Then
      Begin
        GetMem(NQ, QCap * 40);
        Move(Q^[0], NQ^[0], QCap * 20);
        FreeMem(Q, QCap * 20);
        Q := NQ; QCap := QCap * 2;
      End;
      Q^[QN] := C.Parent[I]; Inc(QN);
    End;
  End;
  FreeMem(Q, QCap * 20);
End;

{ base de fusion de A et B (premier ancetre commun trouve en largeur
  depuis B) ; faux s'il n'y en a pas }
Function MergeBase(Const A, B : TSha; Var Base : TSha) : Boolean;
Var SA, Seen : TShaSet; Q : ^TShaSetArr; QH, QT, QCap, I : LongInt;
    C : TCommit; X : TSha; NQ : ^TShaSetArr;
Begin
  MergeBase := False;
  SetInit(SA, 1024); SetInit(Seen, 1024);
  Ancestors(A, SA);
  QCap := 4096;
  GetMem(Q, QCap * 20);
  QH := 0; QT := 1; Q^[0] := B;
  While QH < QT Do
  Begin
    X := Q^[QH]; Inc(QH);
    If SetHas(SA, X) Then
    Begin
      Base := X; MergeBase := True; Break;
    End;
    If Not SetAdd(Seen, X) Then Continue;
    If CommitRead(X, C, Nil) Then
      For I := 0 To C.PN - 1 Do
      Begin
        If QT >= QCap Then
        Begin
          GetMem(NQ, QCap * 40);
          Move(Q^[0], NQ^[0], QCap * 20);
          FreeMem(Q, QCap * 20);
          Q := NQ; QCap := QCap * 2;
        End;
        Q^[QT] := C.Parent[I]; Inc(QT);
      End;
  End;
  FreeMem(Q, QCap * 20);
  SetFree(SA); SetFree(Seen);
End;
Type
  PLongArr = ^TLongArr;

{ ==================================================================== }
{ Dates                                                                 }
{ ==================================================================== }

Function CivilToUnix(Y, Mo, D, H, Mi, S : LongInt) : LongInt;
Var Era, Yoe, Doy, Doe : LongInt;
Begin
  If Mo <= 2 Then Dec(Y);
  If Y >= 0 Then Era := Y Div 400 Else Era := (Y - 399) Div 400;
  Yoe := Y - Era * 400;
  If Mo > 2 Then Doy := (153 * (Mo - 3) + 2) Div 5 + D - 1
  Else Doy := (153 * (Mo + 9) + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  CivilToUnix := (Era * 146097 + Doe - 719468) * 86400 + H * 3600 +
    Mi * 60 + S;
End;

{ heure du systeme (DosGetDateTime), tenue pour UTC comme sous
  Pasdows (fuseau +0000 dans les commits) }
Function NowUnix : LongInt;
Var Dt : Array[0..11] Of Byte;
Begin
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy0 := DosGetDateTime(LongInt(@Dt));
  NowUnix := CivilToUnix(Dt[6] Or (Dt[7] Shl 8), Dt[5], Dt[4], Dt[0], Dt[1],
    Dt[2]);
End;

Function Pad2(V : LongInt) : String;
Begin
  If V < 10 Then Pad2 := '0' + IStr(V) Else Pad2 := IStr(V);
End;

{ AAAA-MM-JJ HH:MM }
Function UnixToStr(T : LongInt) : String;
Var Z, Era, Doe, Yoe, Y, Doy, Mp, D, M, Sec : LongInt;
Begin
  Sec := T Mod 86400;
  Z := T Div 86400;
  If Sec < 0 Then
  Begin
    Inc(Sec, 86400); Dec(Z);
  End;
  Z := Z + 719468;
  If Z >= 0 Then Era := Z Div 146097 Else Era := (Z - 146096) Div 146097;
  Doe := Z - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
  UnixToStr := IStr(Y) + '-' + Pad2(M) + '-' + Pad2(D) + ' ' +
    Pad2(Sec Div 3600) + ':' + Pad2((Sec Div 60) Mod 60);
End;

{ ==================================================================== }
{ .gitignore                                                            }
{ ==================================================================== }

Const
  MaxIgn = 1000;

Var
  IgnN : LongInt;
  IgnBase : Array[0..MaxIgn - 1] Of String[80];
  IgnPat : Array[0..MaxIgn - 1] Of String[80];
  IgnFl : Array[0..MaxIgn - 1] Of Byte;  { 1 negation 2 dossier 4 ancre }

Function Glob(Const P : String; PI : LongInt; Const S : String;
  SI : LongInt) : Boolean;
Var K : LongInt; Ok, Neg : Boolean;
Begin
  Glob := False;
  While PI <= Length(P) Do
  Begin
    If P[PI] = '*' Then
    Begin
      If (PI < Length(P)) And (P[PI + 1] = '*') Then
      Begin
        Inc(PI, 2);
        If (PI <= Length(P)) And (P[PI] = '/') Then Inc(PI);
        For K := SI To Length(S) + 1 Do
          If (K = SI) Or (S[K - 1] = '/') Or (PI > Length(P)) Then
            If Glob(P, PI, S, K) Then
            Begin
              Glob := True; Exit;
            End;
        Exit;
      End;
      Inc(PI);
      For K := SI To Length(S) + 1 Do
      Begin
        If Glob(P, PI, S, K) Then
        Begin
          Glob := True; Exit;
        End;
        If (K <= Length(S)) And (S[K] = '/') Then Exit;
      End;
      Exit;
    End;
    If SI > Length(S) Then Exit;
    If P[PI] = '?' Then
    Begin
      If S[SI] = '/' Then Exit;
    End
    Else If P[PI] = '[' Then
    Begin
      Inc(PI);
      Neg := (PI <= Length(P)) And ((P[PI] = '!') Or (P[PI] = '^'));
      If Neg Then Inc(PI);
      Ok := False;
      While (PI <= Length(P)) And (P[PI] <> ']') Do
      Begin
        If (PI + 2 <= Length(P)) And (P[PI + 1] = '-') And
           (P[PI + 2] <> ']') Then
        Begin
          If (S[SI] >= P[PI]) And (S[SI] <= P[PI + 2]) Then Ok := True;
          Inc(PI, 3);
        End
        Else
        Begin
          If S[SI] = P[PI] Then Ok := True;
          Inc(PI);
        End;
      End;
      If Ok = Neg Then Exit;
    End
    Else
    Begin
      If P[PI] = '\' Then Inc(PI);
      If (PI > Length(P)) Or (P[PI] <> S[SI]) Then Exit;
    End;
    Inc(PI); Inc(SI);
  End;
  Glob := SI > Length(S);
End;

Procedure IgnAdd(Const Base : String; S : String);
Var F : Byte;
Begin
  S := TrimS(S);
  If (S = '') Or (S[1] = '#') Or (IgnN >= MaxIgn) Then Exit;
  F := 0;
  If S[1] = '!' Then
  Begin
    F := 1; Delete(S, 1, 1);
  End;
  If (S <> '') And (S[Length(S)] = '/') Then
  Begin
    F := F Or 2; Delete(S, Length(S), 1);
  End;
  If Pos('/', S) > 0 Then F := F Or 4;
  If (S <> '') And (S[1] = '/') Then Delete(S, 1, 1);
  If S = '' Then Exit;
  IgnBase[IgnN] := Base; IgnPat[IgnN] := S; IgnFl[IgnN] := F;
  Inc(IgnN);
End;

Procedure IgnLoad(Const Path, Base : String);
Var B : TBuf; P : LongInt; S : String;
Begin
  BufInit(B);
  If FileLoad(Path, B) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do IgnAdd(Base, S);
  End;
  BufFree(B);
End;

Function Ignored(Const Path : String; IsDir : Boolean) : Boolean;
Var I : LongInt; R : String; Res : Boolean;
Begin
  Res := False;
  For I := 0 To IgnN - 1 Do
  Begin
    If Copy(Path, 1, Length(IgnBase[I])) <> IgnBase[I] Then Continue;
    If ((IgnFl[I] And 2) <> 0) And Not IsDir Then Continue;
    If ((IgnFl[I] And 1) <> 0) = Res Then
    Begin
      R := Copy(Path, Length(IgnBase[I]) + 1, 255);
      If (IgnFl[I] And 4) = 0 Then R := NameOf(R);
      If Glob(IgnPat[I], 1, R, 1) Then Res := Not Res;
    End;
  End;
  Ignored := Res;
End;

{ ==================================================================== }
{ Etat du depot                                                         }
{ ==================================================================== }

Const
  StNew = 1;
  StMod = 2;
  StDel = 3;
  StConf = 4;
  FlSel = $100;                        { fichier coche }

Var
  HeadSha : TSha;
  HeadF, IdxF, WorkF, Chg : TFlat;
  InMerge : Boolean;

{ UTF-8 (Git) <-> ANSI (fenetres) }
Function Utf8ToAnsi(Const S : String) : String;
Var I, C, V : LongInt; R : String;
Begin
  R := '';
  I := 1;
  While I <= Length(S) Do
  Begin
    C := Ord(S[I]);
    If C < 128 Then R := R + Chr(C)
    Else If (C >= $C0) And (C < $E0) And (I < Length(S)) Then
    Begin
      V := ((C And 31) Shl 6) Or (Ord(S[I + 1]) And 63);
      Inc(I);
      If V < 256 Then R := R + Chr(V) Else R := R + '?';
    End
    Else If (C >= $E0) And (C < $F0) And (I + 1 < Length(S)) Then
    Begin
      V := ((C And 15) Shl 12) Or ((Ord(S[I + 1]) And 63) Shl 6) Or
        (Ord(S[I + 2]) And 63);
      Inc(I, 2);
      Case V Of
        $2018, $2019 : R := R + '''';
        $201C, $201D : R := R + '"';
        $2013, $2014 : R := R + '-';
        $2026 : R := R + '...';
        $20AC : R := R + #128;
        Else R := R + '?';
      End;
    End
    Else If C >= $F0 Then
    Begin
      Inc(I, 3); R := R + '?';
    End
    Else R := R + Chr(C);              { octet isole : Latin-1 }
    Inc(I);
  End;
  Utf8ToAnsi := R;
End;

Function AnsiToUtf8(Const S : String) : String;
Var I, C : LongInt; R : String;
Begin
  R := '';
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    If C < 128 Then R := R + S[I]
    Else If C = 128 Then R := R + #226#130#172
    Else R := R + Chr($C0 Or (C Shr 6)) + Chr($80 Or (C And 63));
  End;
  AnsiToUtf8 := R;
End;

Var
  FsAnsi : Boolean;                    { noms de fichiers en page 850 }

Function WorkPath(Const Rel : String) : String;
Begin
  If FsAnsi Then WorkPath := WorkDir + PS + OsPath(AnsiToOem(Utf8ToAnsi(Rel)))
  Else WorkPath := WorkDir + PS + OsPath(Rel);
End;

Function FsName(Const S : String) : String;
Begin
  If FsAnsi Then FsName := AnsiToUtf8(OemToAnsi(S)) Else FsName := S;
End;

{ vrai si un fichier suivi est sous le dossier Rel/ }
Function TrackedUnder(Const Rel : String) : Boolean;
Var K : LongInt;
Begin
  K := FlatLower(HeadF, Rel + '/');
  TrackedUnder := (K < HeadF.N) And
    (Copy(HeadF.E^[K].Path, 1, Length(Rel) + 1) = Rel + '/');
End;

{ le dossier est lu en entier (DirList) avant de descendre dans ses
  sous-dossiers }
Procedure ScanDir(Const Rel : String; Ign : Boolean);
Var P, D : String; K, J : LongInt; I : Boolean; L : TFlat;
Begin
  If Rel = '' Then D := WorkDir Else D := WorkPath(Rel);
  If Not Ign And (Rel <> '') Then IgnLoad(D + PS + '.gitignore', Rel + '/');
  FlatInit(L);
  DirList(D, L, Rel = '');
  For J := 0 To L.N - 1 Do
  Begin
    If Rel = '' Then P := FsName(L.E^[J].Path)
    Else P := Rel + '/' + FsName(L.E^[J].Path);
    If L.E^[J].Mode <> 0 Then
    Begin
      I := Ign Or Ignored(P, True);
      If Not I Or TrackedUnder(P) Then ScanDir(P, I);
    End
    Else
    Begin
      I := Ign Or Ignored(P, False);
      If Not I Or (FlatFind(HeadF, P) >= 0) Then
      Begin
        K := FlatAdd(WorkF, P);
        WorkF.E^[K].Size := L.E^[J].Size;
        WorkF.E^[K].MTime := L.E^[J].MTime;
      End;
    End;
  End;
  FlatFree(L);
End;

{ empreinte d'un fichier de travail (lu par morceaux) }
Function BlobOfFile(Const Rel : String; Var H : TSha) : Boolean;
Begin
  BlobOfFile := HashFile(WorkPath(Rel), OtBlob, H);
End;

Function HasConflictMark(Const Rel : String) : Boolean;
Var B : TBuf; P : LongInt; S : String;
Begin
  HasConflictMark := False;
  BufInit(B);
  If FileLoad(WorkPath(Rel), B) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do
      If Copy(S, 1, 8) = '<<<<<<< ' Then
      Begin
        HasConflictMark := True; Break;
      End;
  End;
  BufFree(B);
End;

{ index = arbre F, avec les informations de fichier quand le contenu du
  dossier de travail correspond }
Function IndexFrom(Var F : TFlat) : Boolean;
Var X : TFlat; I, K : LongInt;
Begin
  FlatInit(X);
  FlatCopy(X, F);
  For I := 0 To X.N - 1 Do
  Begin
    X.E^[I].Size := 0; X.E^[I].MTime := 0;
    K := FlatFind(WorkF, X.E^[I].Path);
    If (K >= 0) And ShaEq(WorkF.E^[K].Sha, X.E^[I].Sha) Then
    Begin
      X.E^[I].Size := WorkF.E^[K].Size;
      X.E^[I].MTime := WorkF.E^[K].MTime;
    End;
  End;
  IndexFrom := IndexWrite(X);
  FlatFree(X);
End;

Procedure ChgAdd(Const P : String; St : LongInt; Const Old, New : TSha;
  Mode : LongInt);
Var K : LongInt;
Begin
  K := FlatAdd(Chg, P);
  Chg.E^[K].Flag := St Or FlSel;
  Chg.E^[K].Old := Old; Chg.E^[K].Sha := New;
  Chg.E^[K].Mode := Mode;
End;

{ calcule HeadF, IdxF, WorkF et Chg (modifications par rapport a HEAD) }
Function RepoStatus : Boolean;
Var I, K, Hashed : LongInt; Same : Boolean; T : TSha;
Begin
  RepoStatus := False;
  PacksScan;
  If Not RefRead('HEAD', HeadSha) Then HeadSha := ShaZero;
  If Not CommitFlat(HeadSha, HeadF) Then
  Begin
    GitErr := 'commit HEAD illisible'; Exit;
  End;
  If Not IndexRead(IdxF) Then IdxF.N := 0;
  Same := IdxF.N = HeadF.N;
  If Same Then
    For I := 0 To HeadF.N - 1 Do
      If (IdxF.E^[I].Path <> HeadF.E^[I].Path) Or
         Not ShaEq(IdxF.E^[I].Sha, HeadF.E^[I].Sha) Then
      Begin
        Same := False; Break;
      End;
  IgnN := 0;
  IgnLoad(WorkDir + PS + '.gitignore', '');
  IgnLoad(GitPath('info/exclude'), '');
  WorkF.N := 0;
  ScanDir('', False);
  FlatSort(WorkF);
  InMerge := FileExist(GitPath('MERGE_HEAD'));
  Chg.N := 0;
  Hashed := 0;
  For I := 0 To WorkF.N - 1 Do
  Begin
    K := FlatFind(IdxF, WorkF.E^[I].Path);
    If (K >= 0) And (IdxF.E^[K].MTime <> 0) And
       (IdxF.E^[K].MTime = WorkF.E^[I].MTime) And
       (IdxF.E^[K].Size = WorkF.E^[I].Size) Then
      WorkF.E^[I].Sha := IdxF.E^[K].Sha
    Else
    Begin
      If (Hashed And 15) = 0 Then
        GitProgress('Analyse des fichiers', I, WorkF.N);
      If BlobOfFile(WorkF.E^[I].Path, T) Then WorkF.E^[I].Sha := T;
      Inc(Hashed);
    End;
    K := FlatFind(HeadF, WorkF.E^[I].Path);
    If K < 0 Then
      ChgAdd(WorkF.E^[I].Path, StNew, ShaZero, WorkF.E^[I].Sha, $81A4)
    Else If Not ShaEq(HeadF.E^[K].Sha, WorkF.E^[I].Sha) Then
    Begin
      If InMerge And HasConflictMark(WorkF.E^[I].Path) Then
        ChgAdd(WorkF.E^[I].Path, StConf, HeadF.E^[K].Sha,
          WorkF.E^[I].Sha, HeadF.E^[K].Mode)
      Else
        ChgAdd(WorkF.E^[I].Path, StMod, HeadF.E^[K].Sha,
          WorkF.E^[I].Sha, HeadF.E^[K].Mode);
    End;
  End;
  For I := 0 To HeadF.N - 1 Do
    If (HeadF.E^[I].Mode <> $E000) And
       (FlatFind(WorkF, HeadF.E^[I].Path) < 0) Then
      ChgAdd(HeadF.E^[I].Path, StDel, HeadF.E^[I].Sha, ShaZero,
        HeadF.E^[I].Mode);
  FlatSort(Chg);
  { met a jour le cache de l'index s'il ne contient rien d'indexe }
  If Same And (Hashed > 0) Then
  Begin
    If IndexFrom(HeadF) Then ;
  End;
  RepoStatus := True;
End;

{ blob du fichier de travail Rel (ecrit dans la base d'objets) }
Function StoreFile(Const Rel : String; Var H : TSha) : Boolean;
Var B : TBuf; Sz, Tm : LongInt;
Begin
  StoreFile := False;
  If Not FileStat(WorkPath(Rel), Sz, Tm) Then Exit;
  { gros fichier : objet ecrit par morceaux }
  If Sz > BigObj Then
  Begin
    StoreFile := WriteObjectFile(OtBlob, WorkPath(Rel), H); Exit;
  End;
  BufInit(B);
  StoreFile := FileLoad(WorkPath(Rel), B) And WriteObject(OtBlob, B, H);
  BufFree(B);
End;

Procedure ClearMerge;
Begin
  FileDel(GitPath('MERGE_HEAD'));
  FileDel(GitPath('MERGE_MSG'));
  FileDel(GitPath('MERGE_MODE'));
End;

{ met a jour la branche courante (ou HEAD detachee) }
Function HeadSet(Const H : TSha) : Boolean;
Var R : String;
Begin
  R := HeadRef;
  If R = '' Then R := 'HEAD';
  HeadSet := RefWrite(R, H);
  HeadSha := H;
End;

{ valide les modifications cochees de Chg (apres RepoStatus) }
Function DoCommit(Var Msg : TBuf; Var NewSha : TSha) : Boolean;
Var N : TFlat; I, K, St, PN : LongInt; Tree, H : TSha;
    Par : Array[0..1] Of TSha; B : TBuf; Any : Boolean;
Begin
  DoCommit := False;
  FlatInit(N);
  FlatCopy(N, HeadF);
  Any := False;
  For I := 0 To Chg.N - 1 Do
  Begin
    If (Chg.E^[I].Flag And FlSel) = 0 Then Continue;
    Any := True;
    St := Chg.E^[I].Flag And $FF;
    K := FlatFind(N, Chg.E^[I].Path);
    If St = StDel Then
    Begin
      If K >= 0 Then N.E^[K].Path := '';
    End
    Else
    Begin
      If Not StoreFile(Chg.E^[I].Path, H) Then
      Begin
        GitErr := 'lecture impossible : ' + Chg.E^[I].Path;
        FlatFree(N); Exit;
      End;
      If K < 0 Then
      Begin
        K := FlatAdd(N, Chg.E^[I].Path);
        N.E^[K].Mode := $81A4;
      End;
      N.E^[K].Sha := H;
    End;
  End;
  If Not Any And Not InMerge Then
  Begin
    GitErr := 'aucune modification coch'#130'e'; FlatFree(N); Exit;
  End;
  { retire les chemins effaces }
  K := 0;
  For I := 0 To N.N - 1 Do
    If N.E^[I].Path <> '' Then
    Begin
      N.E^[K] := N.E^[I]; Inc(K);
    End;
  N.N := K;
  FlatSort(N);
  If Not TreeFromFlat(N, Tree) Then
  Begin
    FlatFree(N); Exit;
  End;
  PN := 0;
  If Not ShaIsZero(HeadSha) Then
  Begin
    Par[0] := HeadSha; PN := 1;
  End;
  If InMerge Then
  Begin
    BufInit(B);
    If FileLoad(GitPath('MERGE_HEAD'), B) Then
      If ShaParse(FirstLine(B), Par[PN]) Then Inc(PN);
    BufFree(B);
  End;
  If Not CommitWrite(Tree, Par, PN, Msg, NewSha) Then
  Begin
    FlatFree(N); Exit;
  End;
  If Not HeadSet(NewSha) Then
  Begin
    GitErr := 'mise '#133' jour de la branche impossible'; FlatFree(N); Exit;
  End;
  ClearMerge;
  InMerge := False;
  { contenu de travail des fichiers valides = blob ecrit }
  For I := 0 To N.N - 1 Do
  Begin
    K := FlatFind(WorkF, N.E^[I].Path);
    If K >= 0 Then
    Begin
      St := FlatFind(Chg, N.E^[I].Path);
      If (St >= 0) And ((Chg.E^[St].Flag And FlSel) <> 0) Then
        WorkF.E^[K].Sha := N.E^[I].Sha;
    End;
  End;
  If IndexFrom(N) Then ;
  FlatFree(N);
  DoCommit := True;
End;

Procedure RmEmptyDirs(Rel : String);
Var K : LongInt;
Begin
  Repeat
    K := Length(Rel);
    While (K > 0) And (Rel[K] <> '/') Do Dec(K);
    If K = 0 Then Exit;
    Rel := Copy(Rel, 1, K - 1);
    If Not FRmDir(WorkPath(Rel)) Then Exit;
  Until False;
End;

Function WriteWorkFile(Const Rel : String; Const H : TSha; Mode : LongInt)
  : Boolean;
Var T : LongInt; P : String;
Begin
  WriteWorkFile := False;
  P := WorkPath(Rel);
  MkDirs(ParentOf(P));
  If Mode = $E000 Then
  Begin
    MkDirs(P); WriteWorkFile := True; Exit;
  End;
  If ObjToFile(H, P, T) And (T = OtBlob) Then WriteWorkFile := True
  Else If GitErr = '' Then GitErr := 'objet manquant ' + ShaHex(H);
End;

{ fait passer le dossier de travail de Cur a Tgt et reecrit l'index }
Function WorkUpdate(Var Cur, Tgt : TFlat) : Boolean;
Var I, K, Sz, Tm : LongInt;
Begin
  WorkUpdate := False;
  For I := 0 To Cur.N - 1 Do
    If FlatFind(Tgt, Cur.E^[I].Path) < 0 Then
    Begin
      FileDel(WorkPath(Cur.E^[I].Path));
      RmEmptyDirs(Cur.E^[I].Path);
    End;
  For I := 0 To Tgt.N - 1 Do
  Begin
    K := FlatFind(Cur, Tgt.E^[I].Path);
    If (K < 0) Or Not ShaEq(Cur.E^[K].Sha, Tgt.E^[I].Sha) Or
       Not FileExist(WorkPath(Tgt.E^[I].Path)) Then
    Begin
      If (I And 7) = 0 Then
        GitProgress('Extraction des fichiers', I, Tgt.N);
      If Not WriteWorkFile(Tgt.E^[I].Path, Tgt.E^[I].Sha, Tgt.E^[I].Mode)
      Then Exit;
    End;
  End;
  { index avec informations de fichier }
  WorkF.N := 0;
  For I := 0 To Tgt.N - 1 Do
  Begin
    K := FlatAdd(WorkF, Tgt.E^[I].Path);
    WorkF.E^[K].Sha := Tgt.E^[I].Sha;
    If FileStat(WorkPath(Tgt.E^[I].Path), Sz, Tm) Then
    Begin
      WorkF.E^[K].Size := Sz; WorkF.E^[K].MTime := Tm;
    End;
  End;
  WorkUpdate := IndexFrom(Tgt);
  BigClear;
End;

{ change de commit (branche deja choisie par l'appelant) ; exige un
  dossier de travail propre }
Function CheckoutTo(Const H : TSha) : Boolean;
Var T : TFlat; I : LongInt;
Begin
  CheckoutTo := False;
  For I := 0 To Chg.N - 1 Do
    If (Chg.E^[I].Flag And $FF) <> StNew Then
    Begin
      GitErr := 'des modifications ne sont pas valid'#130'es'; Exit;
    End;
  FlatInit(T);
  If Not CommitFlat(H, T) Then
  Begin
    GitErr := 'commit illisible'; FlatFree(T); Exit;
  End;
  For I := 0 To Chg.N - 1 Do
    If FlatFind(T, Chg.E^[I].Path) >= 0 Then
    Begin
      GitErr := 'le fichier non suivi ' + Chg.E^[I].Path +
        ' serait '#130'cras'#130;
      FlatFree(T); Exit;
    End;
  CheckoutTo := WorkUpdate(HeadF, T);
  FlatCopy(HeadF, T);
  HeadSha := H;
  FlatFree(T);
End;

Function SwitchBranch(Const Name : String) : Boolean;
Var H : TSha;
Begin
  SwitchBranch := False;
  If Not RefRead('refs/heads/' + Name, H) Then
  Begin
    GitErr := 'branche inconnue : ' + Name; Exit;
  End;
  If Not CheckoutTo(H) Then Exit;
  SetHead('refs/heads/' + Name);
  SwitchBranch := True;
End;

{ annule les modifications cochees (retour au contenu de HEAD) }
Function DiscardSel : Boolean;
Var I, St : LongInt;
Begin
  DiscardSel := True;
  For I := 0 To Chg.N - 1 Do
  Begin
    If (Chg.E^[I].Flag And FlSel) = 0 Then Continue;
    St := Chg.E^[I].Flag And $FF;
    If St = StNew Then
    Begin
      FileDel(WorkPath(Chg.E^[I].Path));
      RmEmptyDirs(Chg.E^[I].Path);
    End
    Else If Not WriteWorkFile(Chg.E^[I].Path, Chg.E^[I].Old,
      Chg.E^[I].Mode) Then DiscardSel := False;
  End;
End;

{ ==================================================================== }
{ Comparaison de lignes                                                 }
{ ==================================================================== }

Type
  TLines = Record
    N : LongInt;
    St : ^TLongArr;                    { N + 1 debuts de ligne }
    Hs : ^TLongArr;
  End;

Procedure LinesFree(Var L : TLines);
Begin
  If L.St <> Nil Then FreeMem(L.St, (L.N + 1) * 4);
  If L.Hs <> Nil Then FreeMem(L.Hs, (L.N + 1) * 4);
  L.St := Nil; L.Hs := Nil; L.N := 0;
End;

Procedure LinesOf(Var B : TBuf; Var L : TLines);
Var I, K, H : LongInt;
Begin
  L.N := 0;
  For I := 0 To B.N - 1 Do
    If B.P^[I] = 10 Then Inc(L.N);
  If (B.N > 0) And (B.P^[B.N - 1] <> 10) Then Inc(L.N);
  GetMem(L.St, (L.N + 1) * 4);
  GetMem(L.Hs, (L.N + 1) * 4);
  K := 0; H := 5381;
  L.St^[0] := 0;
  For I := 0 To B.N - 1 Do
  Begin
    If B.P^[I] = 10 Then
    Begin
      L.Hs^[K] := H; Inc(K);
      L.St^[K] := I + 1;
      H := 5381;
    End
    Else If B.P^[I] <> 13 Then H := (H * 33) Xor B.P^[I];
  End;
  If K < L.N Then
  Begin
    L.Hs^[K] := H; L.St^[L.N] := B.N;
  End;
End;

Function LineEq(Var A : TBuf; Var LA : TLines; I : LongInt; Var B : TBuf;
  Var LB : TLines; J : LongInt) : Boolean;
Var N, M, K : LongInt;
Begin
  LineEq := False;
  If LA.Hs^[I] <> LB.Hs^[J] Then Exit;
  N := LA.St^[I + 1] - LA.St^[I];
  M := LB.St^[J + 1] - LB.St^[J];
  { ignore la difference CR/LF de fin de ligne }
  If (N > 1) And (A.P^[LA.St^[I] + N - 2] = 13) Then Dec(N);
  If (M > 1) And (B.P^[LB.St^[J] + M - 2] = 13) Then Dec(M);
  If N <> M Then Exit;
  For K := 0 To N - 2 Do
    If A.P^[LA.St^[I] + K] <> B.P^[LB.St^[J] + K] Then Exit;
  LineEq := True;
End;

Function LineText(Var B : TBuf; Var L : TLines; I : LongInt) : String;
Var N : LongInt;
Begin
  N := L.St^[I + 1] - L.St^[I];
  While (N > 0) And ((B.P^[L.St^[I] + N - 1] = 10) Or
    (B.P^[L.St^[I] + N - 1] = 13)) Do Dec(N);
  LineText := BufStrAt(B, L.St^[I], MinL(N, 250));
End;

Function IsBinary(Var B : TBuf) : Boolean;
Var I : LongInt;
Begin
  IsBinary := False;
  For I := 0 To MinL(B.N, 8000) - 1 Do
    If B.P^[I] = 0 Then
    Begin
      IsBinary := True; Exit;
    End;
End;

Const
  MaxCells = 2000000;

{ correspondance par plus longue sous-suite commune sur [A0,A1) x [B0,B1) }
Procedure MatchDP(Var A : TBuf; Var LA : TLines; Var B : TBuf;
  Var LB : TLines; A0, A1, B0, B1 : LongInt; M : PLongArr);
Type TW = Array[0..$3FFFFFF] Of Word;
Var T : ^TW; N, W, I, J, X, Y : LongInt;
Begin
  N := A1 - A0; W := B1 - B0;
  If (N = 0) Or (W = 0) Then Exit;
  GetMem(T, (N + 1) * (W + 1) * 2);
  { T[i, j] = LCS des suffixes A[A0 + i..], B[B0 + j..] }
  For I := N DownTo 0 Do
    For J := W DownTo 0 Do
      If (I = N) Or (J = W) Then T^[I * (W + 1) + J] := 0
      Else If LineEq(A, LA, A0 + I, B, LB, B0 + J) Then
        T^[I * (W + 1) + J] := T^[(I + 1) * (W + 1) + J + 1] + 1
      Else
      Begin
        X := T^[(I + 1) * (W + 1) + J];
        Y := T^[I * (W + 1) + J + 1];
        If X >= Y Then T^[I * (W + 1) + J] := X
        Else T^[I * (W + 1) + J] := Y;
      End;
  I := 0; J := 0;
  While (I < N) And (J < W) Do
    If LineEq(A, LA, A0 + I, B, LB, B0 + J) Then
    Begin
      M^[A0 + I] := B0 + J; Inc(I); Inc(J);
    End
    Else If T^[(I + 1) * (W + 1) + J] >= T^[I * (W + 1) + J + 1] Then Inc(I)
    Else Inc(J);
  FreeMem(T, (N + 1) * (W + 1) * 2);
End;

{ lignes uniques dans les deux plages, reliees par plus longue suite
  croissante (algorithme de patience), puis comparaison des intervalles }
Procedure MatchRange(Var A : TBuf; Var LA : TLines; Var B : TBuf;
  Var LB : TLines; A0, A1, B0, B1 : LongInt; M : PLongArr; Depth : LongInt);
Var PA, PB, Tl, Pv : ^TLongArr; I, J, K, Cnt, Na, Lo, Hi, Md, Len,
    CA, CB : LongInt;
Begin
  { prefixe et suffixe communs }
  While (A0 < A1) And (B0 < B1) And LineEq(A, LA, A0, B, LB, B0) Do
  Begin
    M^[A0] := B0; Inc(A0); Inc(B0);
  End;
  While (A0 < A1) And (B0 < B1) And LineEq(A, LA, A1 - 1, B, LB, B1 - 1) Do
  Begin
    Dec(A1); Dec(B1); M^[A1] := B1;
  End;
  If (A0 = A1) Or (B0 = B1) Then Exit;
  If (A1 - A0) * (B1 - B0) <= MaxCells Then
  Begin
    MatchDP(A, LA, B, LB, A0, A1, B0, B1, M); Exit;
  End;
  If Depth > 8 Then Exit;
  { couples de lignes uniques (recherche quadratique bornee) }
  Na := A1 - A0;
  GetMem(PA, Na * 4); GetMem(PB, Na * 4);
  Cnt := 0;
  For I := A0 To A1 - 1 Do
  Begin
    CA := 0; CB := 0; K := -1;
    For J := A0 To A1 - 1 Do
      If (LA.Hs^[J] = LA.Hs^[I]) Then Inc(CA);
    If CA <> 1 Then Continue;
    For J := B0 To B1 - 1 Do
      If (LB.Hs^[J] = LA.Hs^[I]) Then
      Begin
        Inc(CB); K := J;
      End;
    If (CB = 1) And LineEq(A, LA, I, B, LB, K) Then
    Begin
      PA^[Cnt] := I; PB^[Cnt] := K; Inc(Cnt);
    End;
  End;
  If Cnt = 0 Then
  Begin
    FreeMem(PA, Na * 4); FreeMem(PB, Na * 4); Exit;
  End;
  { plus longue suite croissante sur PB }
  GetMem(Tl, Cnt * 4); GetMem(Pv, Cnt * 4);
  Len := 0;
  For I := 0 To Cnt - 1 Do
  Begin
    Lo := 0; Hi := Len;
    While Lo < Hi Do
    Begin
      Md := (Lo + Hi) Div 2;
      If PB^[Tl^[Md]] < PB^[I] Then Lo := Md + 1 Else Hi := Md;
    End;
    If Lo > 0 Then Pv^[I] := Tl^[Lo - 1] Else Pv^[I] := -1;
    Tl^[Lo] := I;
    If Lo = Len Then Inc(Len);
  End;
  { remonte la suite dans Tl (ordre croissant) }
  K := Tl^[Len - 1];
  For I := Len - 1 DownTo 0 Do
  Begin
    Tl^[I] := K; K := Pv^[K];
  End;
  CA := A0; CB := B0;
  For I := 0 To Len - 1 Do
  Begin
    J := Tl^[I];
    MatchRange(A, LA, B, LB, CA, PA^[J], CB, PB^[J], M, Depth + 1);
    M^[PA^[J]] := PB^[J];
    CA := PA^[J] + 1; CB := PB^[J] + 1;
  End;
  MatchRange(A, LA, B, LB, CA, A1, CB, B1, M, Depth + 1);
  FreeMem(Tl, Cnt * 4); FreeMem(Pv, Cnt * 4);
  FreeMem(PA, Na * 4); FreeMem(PB, Na * 4);
End;

{ M^[i] = ligne de B correspondant a la ligne i de A, ou -1 }
Procedure LineMatch(Var A : TBuf; Var LA : TLines; Var B : TBuf;
  Var LB : TLines; Var M : PLongArr);
Var I : LongInt;
Begin
  GetMem(M, (LA.N + 1) * 4);
  For I := 0 To LA.N Do M^[I] := -1;
  MatchRange(A, LA, B, LB, 0, LA.N, 0, LB.N, M, 0);
End;

{ Diff affichable : lignes de contexte, ajouts, suppressions, en-tetes }
Const
  DkCtx = 0;
  DkAdd = 1;
  DkDel = 2;
  DkHunk = 3;

Type
  TDiffL = Record
    K : Byte;
    LA, LB : LongInt;                  { numeros de ligne (0...) }
    CA, CB : LongInt;                  { en-tete : nombres de lignes }
  End;
  TDiffArr = Array[0..$FFFFF] Of TDiffL;

Var
  DfA, DfB : TBuf;                     { ancien et nouveau contenu }
  DfLA, DfLB : TLines;
  Df : ^TDiffArr;
  DfN, DfCap : LongInt;
  DfBin : Boolean;
  DfAdd, DfDel : LongInt;
  DfCtxN : LongInt;                    { lignes de contexte (3) }

Procedure DfPush(K : Byte; LA, LB : LongInt);
Var Q : ^TDiffArr; C : LongInt;
Begin
  If DfN >= DfCap Then
  Begin
    C := DfCap * 2;
    If C < 256 Then C := 256;
    GetMem(Q, C * SizeOf(TDiffL));
    If DfN > 0 Then Move(Df^[0], Q^[0], DfN * SizeOf(TDiffL));
    If Df <> Nil Then FreeMem(Df, DfCap * SizeOf(TDiffL));
    Df := Q; DfCap := C;
  End;
  Df^[DfN].K := K; Df^[DfN].LA := LA; Df^[DfN].LB := LB;
  Df^[DfN].CA := 0; Df^[DfN].CB := 0;
  Inc(DfN);
End;

{ calcule le diff de DfA vers DfB (a remplir par l'appelant) }
Procedure DiffBuild;
Type TOp = Array[0..$FFFFFF] Of Byte;
Var M, MB : PLongArr; Ops : ^TOp; OI, OJ : ^TLongArr; N, I, J, K, S,
    E, H, Last : LongInt;
Begin
  DfN := 0; DfAdd := 0; DfDel := 0;
  LinesFree(DfLA); LinesFree(DfLB);
  DfBin := IsBinary(DfA) Or IsBinary(DfB);
  If DfBin Then Exit;
  LinesOf(DfA, DfLA); LinesOf(DfB, DfLB);
  LineMatch(DfA, DfLA, DfB, DfLB, M);
  GetMem(MB, (DfLB.N + 1) * 4);
  For J := 0 To DfLB.N Do MB^[J] := -1;
  For I := 0 To DfLA.N - 1 Do
    If M^[I] >= 0 Then MB^[M^[I]] := I;
  { suite d'operations }
  N := DfLA.N + DfLB.N;
  GetMem(Ops, N + 1); GetMem(OI, (N + 1) * 4); GetMem(OJ, (N + 1) * 4);
  I := 0; J := 0; K := 0;
  While (I < DfLA.N) Or (J < DfLB.N) Do
  Begin
    If (I < DfLA.N) And (J < DfLB.N) And (M^[I] = J) Then
    Begin
      Ops^[K] := DkCtx; OI^[K] := I; OJ^[K] := J; Inc(I); Inc(J);
    End
    Else If (I < DfLA.N) And (M^[I] < 0) Then
    Begin
      Ops^[K] := DkDel; OI^[K] := I; OJ^[K] := J; Inc(I); Inc(DfDel);
    End
    Else
    Begin
      Ops^[K] := DkAdd; OI^[K] := I; OJ^[K] := J; Inc(J); Inc(DfAdd);
    End;
    Inc(K);
  End;
  N := K;
  { blocs avec 3 lignes de contexte }
  I := 0; Last := 0;
  While I < N Do
  Begin
    If Ops^[I] = DkCtx Then
    Begin
      Inc(I); Continue;
    End;
    S := MaxL(I - DfCtxN, Last);
    E := I;
    { etend tant que deux changements sont separes de <= 6 lignes }
    Repeat
      While (E < N) And (Ops^[E] <> DkCtx) Do Inc(E);
      J := E;
      While (J < N) And (Ops^[J] = DkCtx) And (J - E < 2 * DfCtxN + 1) Do Inc(J);
      If (J < N) And (Ops^[J] <> DkCtx) Then E := J Else Break;
    Until False;
    E := MinL(E + DfCtxN, N);
    H := DfN;
    DfPush(DkHunk, OI^[S], OJ^[S]);
    For J := S To E - 1 Do
    Begin
      DfPush(Ops^[J], OI^[J], OJ^[J]);
      If Ops^[J] <> DkAdd Then Inc(Df^[H].CA);
      If Ops^[J] <> DkDel Then Inc(Df^[H].CB);
    End;
    I := E; Last := E;
  End;
  FreeMem(Ops, DfLA.N + DfLB.N + 1);
  FreeMem(OI, (DfLA.N + DfLB.N + 1) * 4);
  FreeMem(OJ, (DfLA.N + DfLB.N + 1) * 4);
  FreeMem(M, (DfLA.N + 1) * 4);
  FreeMem(MB, (DfLB.N + 1) * 4);
End;

Function DiffText(I : LongInt) : String;
Var S : String;
Begin
  Case Df^[I].K Of
    DkHunk :
    Begin
      If Df^[I].CA = 0 Then S := '@@ -' + IStr(Df^[I].LA)
      Else S := '@@ -' + IStr(Df^[I].LA + 1);
      If Df^[I].CA <> 1 Then S := S + ',' + IStr(Df^[I].CA);
      If Df^[I].CB = 0 Then S := S + ' +' + IStr(Df^[I].LB)
      Else S := S + ' +' + IStr(Df^[I].LB + 1);
      If Df^[I].CB <> 1 Then S := S + ',' + IStr(Df^[I].CB);
      DiffText := S + ' @@';
    End;
    DkDel : DiffText := LineText(DfA, DfLA, Df^[I].LA);
    Else DiffText := LineText(DfB, DfLB, Df^[I].LB);
  End;
End;

{ ==================================================================== }
{ Fusion                                                                }
{ ==================================================================== }

Procedure PutLines(Var O, B : TBuf; Var L : TLines; I0, I1 : LongInt);
Var K : LongInt;
Begin
  If I1 <= I0 Then Exit;
  K := L.St^[I1] - L.St^[I0];
  BufAppend(O, B, L.St^[I0], K);
  If (L.St^[I1] = B.N) And (B.N > 0) And (B.P^[B.N - 1] <> 10) Then
    BufByte(O, 10);
End;

Function RangeEq(Var A : TBuf; Var LA : TLines; A0, A1 : LongInt;
  Var B : TBuf; Var LB : TLines; B0, B1 : LongInt) : Boolean;
Var I : LongInt;
Begin
  RangeEq := False;
  If A1 - A0 <> B1 - B0 Then Exit;
  For I := 0 To A1 - A0 - 1 Do
    If Not LineEq(A, LA, A0 + I, B, LB, B0 + I) Then Exit;
  RangeEq := True;
End;

{ fusion a trois voies ligne par ligne ; faux s'il y a des conflits (R
  recoit alors le texte avec marqueurs) }
Var
  MergeOurName : String;               { etiquette de la version locale (HEAD) }

Function Merge3(Var Bs, Ou, Th, R : TBuf; Const NameT : String) : Boolean;
Var LB, LO, LT : TLines; MO, MT : PLongArr; I, O, T, J, OE, TE : LongInt;
    Clean : Boolean;
Begin
  R.N := 0;
  LinesOf(Bs, LB); LinesOf(Ou, LO); LinesOf(Th, LT);
  LineMatch(Bs, LB, Ou, LO, MO);
  LineMatch(Bs, LB, Th, LT, MT);
  Clean := True;
  I := 0; O := 0; T := 0;
  While (I < LB.N) Or (O < LO.N) Or (T < LT.N) Do
  Begin
    If (I < LB.N) And (MO^[I] = O) And (MT^[I] = T) Then
    Begin
      PutLines(R, Bs, LB, I, I + 1);
      Inc(I); Inc(O); Inc(T); Continue;
    End;
    { prochain point de synchronisation : ligne de base commune aux
      trois versions }
    J := I;
    While (J < LB.N) And ((MO^[J] < 0) Or (MT^[J] < 0)) Do Inc(J);
    If J < LB.N Then
    Begin
      OE := MO^[J]; TE := MT^[J];
    End
    Else
    Begin
      OE := LO.N; TE := LT.N;
    End;
    If RangeEq(Bs, LB, I, J, Ou, LO, O, OE) Then
      PutLines(R, Th, LT, T, TE)
    Else If RangeEq(Bs, LB, I, J, Th, LT, T, TE) Or
      RangeEq(Ou, LO, O, OE, Th, LT, T, TE) Then
      PutLines(R, Ou, LO, O, OE)
    Else
    Begin
      Clean := False;
      BufStr(R, '<<<<<<< ' + MergeOurName + #10);
      PutLines(R, Ou, LO, O, OE);
      BufStr(R, '=======' + #10);
      PutLines(R, Th, LT, T, TE);
      BufStr(R, '>>>>>>> ' + NameT + #10);
    End;
    I := J; O := OE; T := TE;
  End;
  FreeMem(MO, (LB.N + 1) * 4); FreeMem(MT, (LB.N + 1) * 4);
  LinesFree(LB); LinesFree(LO); LinesFree(LT);
  Merge3 := Clean;
End;

{ comme Merge3, mais un cote l'emporte dans les blocs en conflit (-X ours/theirs) }
Procedure MergeFavor(Var Bs, Ou, Th, R : TBuf; Ours : Boolean);
Var LB, LO, LT : TLines; MO, MT : PLongArr; I, O, T, J, OE, TE : LongInt;
    Clean : Boolean;
Begin
  R.N := 0;
  LinesOf(Bs, LB); LinesOf(Ou, LO); LinesOf(Th, LT);
  LineMatch(Bs, LB, Ou, LO, MO);
  LineMatch(Bs, LB, Th, LT, MT);
  Clean := True;
  I := 0; O := 0; T := 0;
  While (I < LB.N) Or (O < LO.N) Or (T < LT.N) Do
  Begin
    If (I < LB.N) And (MO^[I] = O) And (MT^[I] = T) Then
    Begin
      PutLines(R, Bs, LB, I, I + 1);
      Inc(I); Inc(O); Inc(T); Continue;
    End;
    { prochain point de synchronisation : ligne de base commune aux
      trois versions }
    J := I;
    While (J < LB.N) And ((MO^[J] < 0) Or (MT^[J] < 0)) Do Inc(J);
    If J < LB.N Then
    Begin
      OE := MO^[J]; TE := MT^[J];
    End
    Else
    Begin
      OE := LO.N; TE := LT.N;
    End;
    If RangeEq(Bs, LB, I, J, Ou, LO, O, OE) Then
      PutLines(R, Th, LT, T, TE)
    Else If RangeEq(Bs, LB, I, J, Th, LT, T, TE) Or
      RangeEq(Ou, LO, O, OE, Th, LT, T, TE) Then
      PutLines(R, Ou, LO, O, OE)
    Else
    Begin
      Clean := False;
      If Ours Then PutLines(R, Ou, LO, O, OE) Else PutLines(R, Th, LT, T, TE);
    End;
    I := J; O := OE; T := TE;
  End;
  FreeMem(MO, (LB.N + 1) * 4); FreeMem(MT, (LB.N + 1) * 4);
  LinesFree(LB); LinesFree(LO); LinesFree(LT);
  If Clean Then ;
End;

Var
  MergeConf : LongInt;                 { nombre de conflits }

{ objet trop grand pour etre fusionne ou compare en memoire }
Function BigBlob(Const H : TSha) : Boolean;
Var T, Sz : LongInt;
Begin
  BigBlob := False;
  If ShaIsZero(H) Then Exit;
  If ObjInfo(H, T, Sz) Then BigBlob := Sz > BigObj;
End;

Function BlobLoad(Const H : TSha; Var B : TBuf) : Boolean;
Var T : LongInt;
Begin
  B.N := 0;
  If ShaIsZero(H) Then
  Begin
    BlobLoad := True; Exit;
  End;
  BlobLoad := ReadObject(H, T, B) And (T = OtBlob);
End;

{ fusionne le commit Th dans HEAD ; 0 erreur, 1 deja a jour, 2 avance
  rapide, 3 commit de fusion, 4 conflits }
Function DoMerge(Const Th : TSha; Const Name : String) : LongInt;
Var Base, H : TSha; BF, TF, U, RF : TFlat; I, K, KB, KO, KT : LongInt;
    SB, SO, ST : TSha; MB, MOu, MT : LongInt; XB, XO, XT, R : TBuf;
    Par : Array[0..1] Of TSha; Msg : TBuf; Tree : TSha; Fail : Boolean;
Begin
  DoMerge := 0;
  MergeConf := 0;
  For I := 0 To Chg.N - 1 Do
    If (Chg.E^[I].Flag And $FF) <> StNew Then
    Begin
      GitErr := 'validez ou annulez d''abord vos modifications'; Exit;
    End;
  If ShaEq(Th, HeadSha) Then
  Begin
    DoMerge := 1; Exit;
  End;
  If ShaIsZero(HeadSha) Then Base := ShaZero
  Else If Not MergeBase(HeadSha, Th, Base) Then Base := ShaZero;
  If ShaEq(Base, Th) Then
  Begin
    DoMerge := 1; Exit;
  End;
  FlatInit(TF);
  If Not CommitFlat(Th, TF) Then
  Begin
    GitErr := 'commit illisible'; FlatFree(TF); Exit;
  End;
  If ShaEq(Base, HeadSha) Then
  Begin
    { avance rapide }
    If WorkUpdate(HeadF, TF) And HeadSet(Th) Then DoMerge := 2;
    FlatCopy(HeadF, TF);
    FlatFree(TF); Exit;
  End;
  FlatInit(BF); FlatInit(U); FlatInit(RF);
  If Not CommitFlat(Base, BF) Then BF.N := 0;
  { union des chemins }
  For I := 0 To HeadF.N - 1 Do K := FlatAdd(U, HeadF.E^[I].Path);
  For I := 0 To BF.N - 1 Do
    If FlatFind(HeadF, BF.E^[I].Path) < 0 Then K := FlatAdd(U, BF.E^[I].Path);
  FlatSort(U);
  For I := 0 To TF.N - 1 Do
    If (FlatFind(U, TF.E^[I].Path) < 0) Then K := FlatAdd(U, TF.E^[I].Path);
  FlatSort(U);
  BufInit(XB); BufInit(XO); BufInit(XT); BufInit(R);
  Fail := False;
  For I := 0 To U.N - 1 Do
  Begin
    KB := FlatFind(BF, U.E^[I].Path);
    KO := FlatFind(HeadF, U.E^[I].Path);
    KT := FlatFind(TF, U.E^[I].Path);
    SB := ShaZero; SO := ShaZero; ST := ShaZero;
    MB := $81A4; MOu := $81A4; MT := $81A4;
    If KB >= 0 Then Begin SB := BF.E^[KB].Sha; MB := BF.E^[KB].Mode; End;
    If KO >= 0 Then Begin SO := HeadF.E^[KO].Sha; MOu := HeadF.E^[KO].Mode;
      End;
    If KT >= 0 Then Begin ST := TF.E^[KT].Sha; MT := TF.E^[KT].Mode; End;
    If ShaEq(SO, ST) Or ShaEq(ST, SB) Then
    Begin
      { garde la version locale }
      If KO >= 0 Then
      Begin
        K := FlatAdd(RF, U.E^[I].Path);
        RF.E^[K].Sha := SO; RF.E^[K].Mode := MOu;
      End;
    End
    Else If ShaEq(SO, SB) Then
    Begin
      { prend la version de l'autre branche }
      If KT >= 0 Then
      Begin
        K := FlatAdd(RF, U.E^[I].Path);
        RF.E^[K].Sha := ST; RF.E^[K].Mode := MT;
        If Not WriteWorkFile(U.E^[I].Path, ST, MT) Then
        Begin
          Fail := True; Break;
        End;
      End
      Else
      Begin
        FileDel(WorkPath(U.E^[I].Path));
        RmEmptyDirs(U.E^[I].Path);
      End;
    End
    Else
    Begin
      { modifie des deux cotes }

      { gros fichiers : conflit sans fusion ligne par ligne (la version
        locale est gardee) }
      If BigBlob(SB) Or BigBlob(SO) Or BigBlob(ST) Then
      Begin
        Inc(MergeConf);
        If KO >= 0 Then
        Begin
          K := FlatAdd(RF, U.E^[I].Path);
          RF.E^[K].Sha := SO; RF.E^[K].Mode := MOu;
        End
        Else
        Begin
          K := FlatAdd(RF, U.E^[I].Path);
          RF.E^[K].Sha := ST; RF.E^[K].Mode := MT;
          If Not WriteWorkFile(U.E^[I].Path, ST, MT) Then
          Begin
            Fail := True; Break;
          End;
        End;
      End
      Else If BlobLoad(SB, XB) And BlobLoad(SO, XO) And BlobLoad(ST, XT) Then
      Begin
        If (KO < 0) Or (KT < 0) Then
        Begin
          { supprime d'un cote, modifie de l'autre : conflit }
          Inc(MergeConf);
          If KO < 0 Then BufCopy(R, XT) Else BufCopy(R, XO);
        End
        Else If IsBinary(XO) Or IsBinary(XT) Then
        Begin
          Inc(MergeConf);
          BufCopy(R, XO);
        End
        Else If Not Merge3(XB, XO, XT, R, Name) Then Inc(MergeConf);
        If Not WriteObject(OtBlob, R, H) Then
        Begin
          Fail := True; Break;
        End;
        K := FlatAdd(RF, U.E^[I].Path);
        RF.E^[K].Sha := H; RF.E^[K].Mode := MOu;
        If KO < 0 Then RF.E^[K].Mode := MT;
        If Not FileSave(WorkPath(U.E^[I].Path), R, 0, R.N) Then
        Begin
          MkDirs(ParentOf(WorkPath(U.E^[I].Path)));
          If FileSave(WorkPath(U.E^[I].Path), R, 0, R.N) Then ;
        End;
      End
      Else
      Begin
        Fail := True; Break;
      End;
    End;
  End;
  If Fail Then
  Begin
    GitErr := 'fusion interrompue : ' + U.E^[I].Path;
  End
  Else
  Begin
    BufInit(Msg);
    BufStr(Msg, 'Merge ' + Name + #10);
    FlatSort(RF);
    If MergeConf > 0 Then
    Begin
      If FileSaveStr(GitPath('MERGE_HEAD'), ShaHex(Th) + #10) Then ;
      If FileSave(GitPath('MERGE_MSG'), Msg, 0, Msg.N) Then ;
      If FileSaveStr(GitPath('MERGE_MODE'), '') Then ;
      InMerge := True;
      DoMerge := 4;
    End
    Else If TreeFromFlat(RF, Tree) Then
    Begin
      Par[0] := HeadSha; Par[1] := Th;
      If CommitWrite(Tree, Par, 2, Msg, H) And HeadSet(H) Then
      Begin
        WorkF.N := 0;
        For I := 0 To RF.N - 1 Do
        Begin
          K := FlatAdd(WorkF, RF.E^[I].Path);
          WorkF.E^[K].Sha := RF.E^[I].Sha;
          If FileStat(WorkPath(RF.E^[I].Path), MB, MT) Then
          Begin
            WorkF.E^[K].Size := MB; WorkF.E^[K].MTime := MT;
          End;
        End;
        If IndexFrom(RF) Then ;
        FlatCopy(HeadF, RF);
        DoMerge := 3;
      End;
    End;
    BufFree(Msg);
  End;
  BufFree(XB); BufFree(XO); BufFree(XT); BufFree(R);
  FlatFree(BF); FlatFree(TF); FlatFree(U); FlatFree(RF);
End;

{ ==================================================================== }
{ Historique                                                            }
{ ==================================================================== }

Type
  THist = Record
    Sha : TSha;
    Summary : String[120];
    Author : String[60];
    Time : LongInt;
  End;
  THistArr = Array[0..20000] Of THist;

Var
  Hist : ^THistArr;
  HistN, HistCap : LongInt;

Procedure HistLoad(Const Start : TSha; Max : LongInt);
Var Q : ^TShaSetArr; QT : ^TLongArr; QN, QCap, I, B : LongInt;
    Seen : TShaSet; C : TCommit; X : TSha; K : LongInt;
Begin
  If Hist <> Nil Then FreeMem(Hist, HistCap * SizeOf(THist));
  HistCap := Max;
  GetMem(Hist, HistCap * SizeOf(THist));
  HistN := 0;
  If ShaIsZero(Start) Then Exit;
  QCap := 1024;
  GetMem(Q, QCap * 20); GetMem(QT, QCap * 4);
  SetInit(Seen, 1024);
  QN := 1; Q^[0] := Start; QT^[0] := 0;
  If SetAdd(Seen, Start) Then ;
  While (QN > 0) And (HistN < Max) Do
  Begin
    { le plus recent d'abord }
    B := 0;
    For I := 1 To QN - 1 Do
      If QT^[I] > QT^[B] Then B := I;
    X := Q^[B];
    Dec(QN);
    Q^[B] := Q^[QN]; QT^[B] := QT^[QN];
    If Not CommitRead(X, C, Nil) Then Continue;
    Hist^[HistN].Sha := X;
    Hist^[HistN].Summary := Copy(C.Summary, 1, 120);
    K := Pos(' <', C.Author);
    If K > 0 Then Hist^[HistN].Author := Copy(C.Author, 1, MinL(K - 1, 60))
    Else Hist^[HistN].Author := Copy(C.Author, 1, 60);
    Hist^[HistN].Time := C.CTime;
    Inc(HistN);
    For I := 0 To C.PN - 1 Do
      If SetAdd(Seen, C.Parent[I]) And (QN < QCap) Then
      Begin
        Q^[QN] := C.Parent[I];
        QT^[QN] := C.CTime;            { approximation : date de l'enfant }
        Inc(QN);
      End;
  End;
  FreeMem(Q, QCap * 20); FreeMem(QT, QCap * 4);
  SetFree(Seen);
End;

{ fichiers modifies par le commit H (par rapport a son premier parent) }
Function CommitChanges(Const H : TSha; Var Out : TFlat) : Boolean;
Var C : TCommit; A, B : TFlat; I, K : LongInt;
Begin
  CommitChanges := False;
  Out.N := 0;
  If Not CommitRead(H, C, Nil) Then Exit;
  FlatInit(A); FlatInit(B);
  If C.PN > 0 Then
    If Not CommitFlat(C.Parent[0], A) Then A.N := 0;
  If Not TreeFlat(C.Tree, '', B) Then B.N := 0;
  FlatSort(B);
  For I := 0 To B.N - 1 Do
  Begin
    K := FlatFind(A, B.E^[I].Path);
    If K < 0 Then
    Begin
      K := FlatAdd(Out, B.E^[I].Path);
      Out.E^[K].Flag := StNew; Out.E^[K].Sha := B.E^[I].Sha;
    End
    Else If Not ShaEq(A.E^[K].Sha, B.E^[I].Sha) Then
    Begin
      K := FlatAdd(Out, B.E^[I].Path);
      Out.E^[K].Flag := StMod; Out.E^[K].Sha := B.E^[I].Sha;
      Out.E^[K].Old := A.E^[FlatFind(A, B.E^[I].Path)].Sha;
    End;
  End;
  For I := 0 To A.N - 1 Do
    If FlatFind(B, A.E^[I].Path) < 0 Then
    Begin
      K := FlatAdd(Out, A.E^[I].Path);
      Out.E^[K].Flag := StDel; Out.E^[K].Old := A.E^[I].Sha;
    End;
  FlatSort(Out);
  FlatFree(A); FlatFree(B);
  CommitChanges := True;
End;
{ ==================================================================== }
{ Transport (implante plus bas : TCPIP32, TLS32)                       }
{ ==================================================================== }

{ requete HTTP(S) ; Hdr : en-tetes supplementaires separes par #13#10 }
Function HttpReq(Const Method, Url, Hdr : String; Var Body, Resp : TBuf;
  Var Status : LongInt) : Boolean; Forward;
Function TcpOpen(Const Host : String; Port : LongInt) : LongInt; Forward;
Function TcpSend(H : LongInt; Var B : TBuf; Ofs, N : LongInt) : Boolean;
  Forward;
{ ajoute a B ce qui est recu ; 0 : connexion fermee, -1 : erreur }
Function TcpRecv(H : LongInt; Var B : TBuf) : LongInt; Forward;
Procedure TcpClose(H : LongInt); Forward;

{ ==================================================================== }
{ Base64, URL, pkt-line                                                 }
{ ==================================================================== }

Const
  B64 : String[64] =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

Function Base64(Const S : String) : String;
Var I, V, N : LongInt; R : String;
Begin
  R := '';
  I := 1;
  While I <= Length(S) Do
  Begin
    N := MinL(3, Length(S) - I + 1);
    V := Ord(S[I]) Shl 16;
    If N > 1 Then V := V Or (Ord(S[I + 1]) Shl 8);
    If N > 2 Then V := V Or Ord(S[I + 2]);
    R := R + B64[(V Shr 18) + 1] + B64[((V Shr 12) And 63) + 1];
    If N > 1 Then R := R + B64[((V Shr 6) And 63) + 1] Else R := R + '=';
    If N > 2 Then R := R + B64[(V And 63) + 1] Else R := R + '=';
    Inc(I, 3);
  End;
  Base64 := R;
End;

Var
  UrlScheme, UrlHost, UrlPath : String;
  UrlPort : LongInt;

{ decoupe http[s]://hote[:port]/chemin ou git://hote[:port]/chemin }
Function UrlSplit(U : String) : Boolean;
Var K, E : LongInt;
Begin
  UrlSplit := False;
  K := Pos('://', U);
  If K = 0 Then Exit;
  UrlScheme := LowStr(Copy(U, 1, K - 1));
  Delete(U, 1, K + 2);
  K := Pos('@', U);
  If (K > 0) And (K < Pos('/', U)) Then Delete(U, 1, K);
  K := Pos('/', U);
  If K = 0 Then
  Begin
    UrlHost := U; UrlPath := '/';
  End
  Else
  Begin
    UrlHost := Copy(U, 1, K - 1); UrlPath := Copy(U, K, 255);
  End;
  If UrlScheme = 'https' Then UrlPort := 443
  Else If UrlScheme = 'git' Then UrlPort := 9418
  Else UrlPort := 80;
  K := Pos(':', UrlHost);
  If K > 0 Then
  Begin
    Val(Copy(UrlHost, K + 1, 10), UrlPort, E);
    UrlHost := Copy(UrlHost, 1, K - 1);
  End;
  UrlSplit := (UrlHost <> '') And ((UrlScheme = 'http') Or
    (UrlScheme = 'https') Or (UrlScheme = 'git'));
End;

Procedure PktStr(Var B : TBuf; Const S : String);
Var L : LongInt;
Begin
  L := Length(S) + 4;
  BufStr(B, HexB(L Shr 8) + HexB(L And 255));
  BufStr(B, S);
End;

{ ligne pkt "A NUL C" (OS2PC et WPC perdent #0 dans les concatenations) ;
  Nul2 : NUL final }
Procedure PktStr0(Var B : TBuf; Const A, C : String; Nul2 : Boolean);
Var L : LongInt;
Begin
  L := Length(A) + 1 + Length(C) + 4;
  If Nul2 Then Inc(L);
  BufStr(B, HexB(L Shr 8) + HexB(L And 255));
  BufStr(B, A);
  BufByte(B, 0);
  BufStr(B, C);
  If Nul2 Then BufByte(B, 0);
End;

Procedure PktFlush(Var B : TBuf);
Begin
  BufStr(B, '0000');
End;

{ ligne pkt a Pp : Ofs/Len du contenu (Len = -1 : vidage) ; faux si
  la ligne est incomplete }
Function PktNext(Var B : TBuf; Var Pp, Ofs, Len : LongInt) : Boolean;
Var I, V : LongInt;
Begin
  PktNext := False;
  If Pp + 4 > B.N Then Exit;
  V := 0;
  For I := 0 To 3 Do V := V * 16 + HexVal(Chr(B.P^[Pp + I]));
  If V < 4 Then
  Begin
    Ofs := Pp + 4; Len := -1; Inc(Pp, 4);
    PktNext := True; Exit;
  End;
  If Pp + V > B.N Then Exit;
  Ofs := Pp + 4; Len := V - 4;
  Inc(Pp, V);
  { retire le saut de ligne final }
  If (Len > 0) And (B.P^[Ofs + Len - 1] = 10) Then Dec(Len);
  PktNext := True;
End;

Function BufFind(Var B : TBuf; Ofs, N : LongInt; Const S : String)
  : LongInt;
Var I, J : LongInt; Ok : Boolean;
Begin
  BufFind := -1;
  For I := Ofs To Ofs + N - Length(S) Do
  Begin
    Ok := True;
    For J := 1 To Length(S) Do
      If B.P^[I + J - 1] <> Ord(S[J]) Then
      Begin
        Ok := False; Break;
      End;
    If Ok Then
    Begin
      BufFind := I; Exit;
    End;
  End;
End;

{ ==================================================================== }
{ Session distante                                                      }
{ ==================================================================== }

Var
  RemUrl : String;                     { URL du depot distant }
  RemUser, RemPass : String;           { authentification HTTP }
  RemRefs : TRefs;                     { references annoncees }
  RemHead : String;                    { branche par defaut distante }
  RemSock : LongInt;
  RemCaps : String;                    { capacites utiles }
  AgentName : String;
  LocRefs : TRefs;

Function AuthHdr : String;
Begin
  If (RemUser = '') And (RemPass = '') Then AuthHdr := ''
  Else AuthHdr := 'Authorization: Basic ' + Base64(RemUser + ':' + RemPass)
    + #13#10;
End;

Function HttpErr(St : LongInt) : String;
Begin
  Case St Of
    401 : HttpErr := 'authentification requise ou refus'#130'e (401)';
    403 : HttpErr := 'acc'#138's refus'#130' (403)';
    404 : HttpErr := 'd'#130'p'#147't introuvable (404)';
    Else HttpErr := 'erreur HTTP ' + IStr(St);
  End;
End;

{ analyse l'annonce des references a partir de Pp }
Function ParseAdvert(Var B : TBuf; Pp : LongInt) : Boolean;
Var Ofs, Len, K, E : LongInt; H : TSha; Nm : String; First : Boolean;
Begin
  ParseAdvert := False;
  RemRefs.N := 0; RemHead := ''; RemCaps := '';
  First := True;
  While PktNext(B, Pp, Ofs, Len) Do
  Begin
    If Len < 0 Then
    Begin
      ParseAdvert := True; Exit;
    End;
    If (Len >= 4) And (BufStrAt(B, Ofs, 4) = 'ERR ') Then
    Begin
      GitErr := 'serveur : ' + BufStrAt(B, Ofs + 4, MinL(Len - 4, 200));
      Exit;
    End;
    If Len < 41 Then Continue;
    If Not ShaParse(BufStrAt(B, Ofs, 40), H) Then Continue;
    E := Ofs + Len;
    K := Ofs + 41;
    While (K < E) And (B.P^[K] <> 0) Do Inc(K);
    Nm := BufStrAt(B, Ofs + 41, MinL(K - Ofs - 41, 200));
    If First Then
    Begin
      First := False;
      If K < E Then
      Begin
        If BufFind(B, K, E - K, ' ofs-delta') >= 0 Then
          RemCaps := RemCaps + ' ofs-delta';
        If BufFind(B, K, E - K, 'report-status') >= 0 Then
          RemCaps := RemCaps + ' report-status';
        Len := BufFind(B, K, E - K, 'symref=HEAD:');
        If Len >= 0 Then
        Begin
          Len := Len + 12;
          Ofs := Len;
          While (Ofs < E) And (B.P^[Ofs] <> 32) Do Inc(Ofs);
          RemHead := BufStrAt(B, Len, Ofs - Len);
        End;
      End;
      If Nm = 'capabilities^{}' Then Continue;
    End;
    If (Copy(Nm, 1, 11) = 'refs/heads/') Or
       ((Copy(Nm, 1, 10) = 'refs/tags/') And (Pos('^{}', Nm) = 0)) Then
      RefsAdd(RemRefs, Nm, H)
    Else If (Nm = 'HEAD') And (RemHead = '') Then
      RefsAdd(RemRefs, Nm, H);
  End;
  GitErr := 'annonce des r'#130'f'#130'rences tronqu'#130'e';
End;

Procedure RemClose;
Begin
  If RemSock > 0 Then TcpClose(RemSock);
  RemSock := 0;
End;

{ lit sur la socket jusqu'a un paquet de vidage (annonce) }
Function SockAdvert(Var B : TBuf) : Boolean;
Var P, O, L, R : LongInt; Done : Boolean;
Begin
  SockAdvert := False;
  B.N := 0;
  Repeat
    P := 0; Done := False;
    While PktNext(B, P, O, L) Do
      If L < 0 Then
      Begin
        Done := True; Break;
      End;
    If Done Then Break;
    R := TcpRecv(RemSock, B);
    If R <= 0 Then
    Begin
      If B.N = 0 Then GitErr := 'le serveur a ferm'#130' la connexion'
      Else Done := True;
      If Not Done Then Exit;
      Break;
    End;
  Until False;
  SockAdvert := True;
End;

{ decouvre les references ; Service = git-upload-pack ou
  git-receive-pack ; garde la connexion git:// ouverte }
Function RemDiscover(Const Service : String) : Boolean;
Var B, E : TBuf; St, Pp, Ofs, Len : LongInt; U : String;
Begin
  RemDiscover := False;
  RemClose;
  If Not UrlSplit(RemUrl) Then
  Begin
    GitErr := 'URL non prise en charge : ' + RemUrl; Exit;
  End;
  BufInit(B); BufInit(E);
  If UrlScheme = 'git' Then
  Begin
    GitProgress('Connexion '#133' ' + UrlHost, 0, 0);
    RemSock := TcpOpen(UrlHost, UrlPort);
    If RemSock <= 0 Then
    Begin
      RemSock := 0;
      GitErr := 'connexion impossible '#133' ' + UrlHost; BufFree(B); Exit;
    End;
    E.N := 0;
    PktStr0(E, Service + ' ' + UrlPath, 'host=' + UrlHost, True);
    If Not TcpSend(RemSock, E, 0, E.N) Or Not SockAdvert(B) Then
    Begin
      If GitErr = '' Then GitErr := ''#130'chec de l''envoi';
      RemClose; BufFree(B); BufFree(E); Exit;
    End;
    RemDiscover := ParseAdvert(B, 0);
  End
  Else
  Begin
    U := RemUrl;
    If (U <> '') And (U[Length(U)] = '/') Then Delete(U, Length(U), 1);
    GitProgress('Connexion '#133' ' + UrlHost, 0, 0);
    If Not HttpReq('GET', U + '/info/refs?service=' + Service,
      AuthHdr, E, B, St) Then
    Begin
      If GitErr = '' Then GitErr := 'connexion impossible '#133' ' + UrlHost;
      BufFree(B); BufFree(E); Exit;
    End;
    If St <> 200 Then
    Begin
      GitErr := HttpErr(St); BufFree(B); BufFree(E); Exit;
    End;
    Pp := 0;
    If Not PktNext(B, Pp, Ofs, Len) Or (Len < 0) Or
       (BufFind(B, Ofs, Len, '# service=') <> Ofs) Then
    Begin
      GitErr := 'le serveur ne parle pas le protocole Git intelligent';
      BufFree(B); BufFree(E); Exit;
    End;
    { vidage apres la ligne de service }
    Len := -1;
    If Not PktNext(B, Pp, Ofs, Len) Then Pp := B.N;
    If Len >= 0 Then Pp := Ofs - 4;
    RemDiscover := ParseAdvert(B, Pp);
  End;
  BufFree(B); BufFree(E);
End;

{ reception du pack directement dans un fichier (RecvOn) : les lignes
  ACK/NAK du debut sont lues, puis tout est ecrit a partir de 'PACK' ; le
  tampon de reception reste petit, quelle que soit la taille du pack }
Var
  RecvOn, RecvStarted : Boolean;
  RecvH, RecvTot, RecvLast : LongInt;
  RecvErr : String;

Procedure RecvFeed(Var B : TBuf);
Var Pp, P2, Ofs, Len : LongInt;
Begin
  If Not RecvOn Then Exit;
  RecvTot := RecvTot + B.N;
  If RecvTot - RecvLast >= 65536 Then
  Begin
    GitProgress('R'#130'ception des objets', RecvTot, 0);
    RecvLast := RecvTot;
  End;
  If Not RecvStarted Then
  Begin
    Pp := 0;
    Repeat
      If (Pp + 4 <= B.N) And (BufStrAt(B, Pp, 4) = 'PACK') Then
      Begin
        RecvStarted := True;
        Break;
      End;
      P2 := Pp;
      If (Pp + 4 > B.N) Or Not PktNext(B, P2, Ofs, Len) Then Break;
      If (Len >= 4) And (BufStrAt(B, Ofs, 4) = 'ERR ') Then
        RecvErr := 'serveur : ' + BufStrAt(B, Ofs + 4, MinL(Len - 4, 200));
      Pp := P2;
    Until False;
    { garde la ligne incomplete pour la suite }
    If Pp > 0 Then
    Begin
      Move(B.P^[Pp], B.P^[0], B.N - Pp);
      B.N := B.N - Pp;
    End;
    If Not RecvStarted Then Exit;
  End;
  If B.N > 0 Then
    If Not FWrite(RecvH, B.P, B.N) Then
      RecvErr := ''#130'criture du pack impossible (disque plein ?)';
  B.N := 0;
End;

{ envoie la requete Req et recoit toute la reponse }
Function RemRpc(Const Service : String; Var Req, Resp : TBuf) : Boolean;
Var St, R, Last : LongInt; U : String; E : TBuf;
Begin
  RemRpc := False;
  Resp.N := 0;
  If UrlScheme = 'git' Then
  Begin
    If Not TcpSend(RemSock, Req, 0, Req.N) Then
    Begin
      GitErr := ''#130'chec de l''envoi'; RemClose; Exit;
    End;
    Last := 0;
    Repeat
      R := TcpRecv(RemSock, Resp);
      If RecvOn Then RecvFeed(Resp)
      Else If Resp.N - Last >= 65536 Then
      Begin
        GitProgress('R'#130'ception', Resp.N, 0);
        Last := Resp.N;
      End;
    Until (R <= 0) Or GitOom;
    RemClose;
    RemRpc := R = 0;
    If R < 0 Then GitErr := 'erreur de r'#130'ception';
  End
  Else
  Begin
    U := RemUrl;
    If (U <> '') And (U[Length(U)] = '/') Then Delete(U, Length(U), 1);
    If Not HttpReq('POST', U + '/' + Service, AuthHdr +
      'Content-Type: application/x-' + Service + '-request' + #13#10 +
      'Accept: application/x-' + Service + '-result' + #13#10,
      Req, Resp, St) Then
    Begin
      If GitErr = '' Then GitErr := 'connexion impossible';
      Exit;
    End;
    If St <> 200 Then
    Begin
      GitErr := HttpErr(St); Exit;
    End;
    RemRpc := True;
  End;
End;

{ ==================================================================== }
{ Recuperation (fetch / clone)                                          }
{ ==================================================================== }

{ ajoute les commits recents de H (au plus Max) a la liste des "have" }
Procedure AddHaves(Var Req : TBuf; Const H : TSha; Var Seen : TShaSet;
  Var Cnt : LongInt; Max : LongInt);
Var C : TCommit; X : TSha; Q : Array[0..63] Of TSha; QN, I : LongInt;
Begin
  QN := 1; Q[0] := H;
  While (QN > 0) And (Cnt < Max) Do
  Begin
    Dec(QN);
    X := Q[QN];
    If ShaIsZero(X) Or Not SetAdd(Seen, X) Then Continue;
    If Not HasObject(X) Then Continue;
    PktStr(Req, 'have ' + ShaHex(X) + #10);
    Inc(Cnt);
    If CommitRead(X, C, Nil) Then
      For I := C.PN - 1 DownTo 0 Do
        If QN < 64 Then
        Begin
          Q[QN] := C.Parent[I]; Inc(QN);
        End;
  End;
End;

{ recupere les branches distantes dans refs/remotes/<Remote>/ }
Function DoFetch(Const Remote : String) : Boolean;
Var Req, Resp : TBuf; I, Pp, Ofs, Len, Cnt, Wants : LongInt;
    Seen : TShaSet; Nm : String; First, Ok : Boolean;
Begin
  GitOom := False;
  DoFetch := False;
  If Not RemDiscover('git-upload-pack') Then Exit;
  BufInit(Req); BufInit(Resp);
  First := True; Wants := 0;
  SetInit(Seen, 256);
  For I := 0 To RemRefs.N - 1 Do
    If (RemRefs.Name[I] <> 'HEAD') And Not HasObject(RemRefs.Sha[I]) And
       SetAdd(Seen, RemRefs.Sha[I]) Then
    Begin
      If First Then
      Begin
        PktStr(Req, 'want ' + ShaHex(RemRefs.Sha[I]) + Copy(RemCaps,
          Pos(' ofs', RemCaps), 10) + ' agent=' + AgentName + #10);
        First := False;
      End
      Else PktStr(Req, 'want ' + ShaHex(RemRefs.Sha[I]) + #10);
      Inc(Wants);
    End;
  SetFree(Seen);
  If Wants > 0 Then
  Begin
    PktFlush(Req);
    { "have" : branches locales et distantes connues }
    SetInit(Seen, 1024);
    Cnt := 0;
    RefsList(LocRefs, 'refs/');
    For I := 0 To LocRefs.N - 1 Do
      AddHaves(Req, LocRefs.Sha[I], Seen, Cnt, 256);
    SetFree(Seen);
    PktStr(Req, 'done' + #10);
    GitProgress('N'#130'gociation', 0, 0);
    { le pack est recu dans un fichier, puis indexe depuis le disque }
    Nm := TmpPath('recv.pack');
    RecvH := FCreate(Nm);
    If RecvH < 0 Then
    Begin
      GitErr := 'cr'#130'ation de ' + Nm + ' impossible';
      BufFree(Req); BufFree(Resp); Exit;
    End;
    RecvOn := True; RecvStarted := False; RecvErr := '';
    RecvTot := 0; RecvLast := 0;
    Ok := RemRpc('git-upload-pack', Req, Resp);
    RecvOn := False;
    FClose(RecvH);
    If Ok And (RecvErr <> '') Then
    Begin
      GitErr := RecvErr; Ok := False;
    End;
    If Ok And Not RecvStarted Then
    Begin
      GitErr := 'pas de pack dans la r'#130'ponse du serveur'; Ok := False;
    End;
    If Ok And GitOom Then Ok := False;
    If Ok Then Ok := IndexPackFile(Nm);
    FileDel(Nm);
    If Not Ok Then
    Begin
      BufFree(Req); BufFree(Resp); Exit;
    End;
  End;
  { met a jour les references de suivi }
  For I := 0 To RemRefs.N - 1 Do
  Begin
    Nm := RemRefs.Name[I];
    If Copy(Nm, 1, 11) = 'refs/heads/' Then
    Begin
      If Not RefWrite('refs/remotes/' + Remote + '/' + Copy(Nm, 12, 255),
        RemRefs.Sha[I]) Then ;
    End
    Else If (Copy(Nm, 1, 10) = 'refs/tags/') And HasObject(RemRefs.Sha[I])
    Then
      If Not FileExist(GitPath(Nm)) Then
        If RefWrite(Nm, RemRefs.Sha[I]) Then ;
  End;
  { branches distantes supprimees }
  RefsList(LocRefs, 'refs/remotes/' + Remote + '/');
  For I := 0 To LocRefs.N - 1 Do
  Begin
    Nm := 'refs/heads/' + Copy(LocRefs.Name[I], Length(Remote) + 15, 255);
    If Nm = 'refs/heads/HEAD' Then Continue;
    First := False;
    For Cnt := 0 To RemRefs.N - 1 Do
      If RemRefs.Name[Cnt] = Nm Then First := True;
    If Not First Then RefDelete(LocRefs.Name[I]);
  End;
  If RemHead <> '' Then
    If FileSaveStr(GitPath('refs/remotes/' + Remote + '/HEAD'),
      'ref: refs/remotes/' + Remote + '/' + Copy(RemHead, 12, 255) + #10)
    Then ;
  BufFree(Req); BufFree(Resp);
  PacksScan;
  DoFetch := True;
End;

{ ==================================================================== }
{ Envoi (push)                                                          }
{ ==================================================================== }

Type
  TShaList = Record
    H : ^TShaSetArr;
    N, Cap : LongInt;
  End;

Procedure ListAdd(Var L : TShaList; Const H : TSha);
Var Q : ^TShaSetArr; C : LongInt;
Begin
  If L.N >= L.Cap Then
  Begin
    C := L.Cap * 2;
    If C < 256 Then C := 256;
    GetMem(Q, C * 20);
    If L.N > 0 Then Move(L.H^[0], Q^[0], L.N * 20);
    If L.H <> Nil Then FreeMem(L.H, L.Cap * 20);
    L.H := Q; L.Cap := C;
  End;
  L.H^[L.N] := H;
  Inc(L.N);
End;

Procedure ListFree(Var L : TShaList);
Begin
  If L.H <> Nil Then FreeMem(L.H, L.Cap * 20);
  L.H := Nil; L.N := 0; L.Cap := 0;
End;

{ objets de l'arbre H : dans Excl (Add = Faux) ou a envoyer (Add = Vrai)
  s'ils ne sont ni exclus ni deja ajoutes }
Procedure TreeObjs(Const H : TSha; Var Excl, Added : TShaSet;
  Var L : TShaList; Add : Boolean);
Var D : TBuf; T, P, Q : LongInt; S : TSha; Md : String;
Begin
  If Add Then
  Begin
    If SetHas(Excl, H) Or Not SetAdd(Added, H) Then Exit;
    ListAdd(L, H);
  End
  Else If Not SetAdd(Excl, H) Then Exit;
  BufInit(D);
  If ReadObject(H, T, D) And (T = OtTree) Then
  Begin
    P := 0;
    While P < D.N Do
    Begin
      Q := P;
      While (Q < D.N) And (D.P^[Q] <> 32) Do Inc(Q);
      Md := BufStrAt(D, P, Q - P);
      While (Q < D.N) And (D.P^[Q] <> 0) Do Inc(Q);
      ShaFrom(D, Q + 1, S);
      P := Q + 21;
      If Md = '160000' Then Continue;
      If Md = '40000' Then TreeObjs(S, Excl, Added, L, Add)
      Else If Add Then
      Begin
        If Not SetHas(Excl, S) And SetAdd(Added, S) Then ListAdd(L, S);
      End
      Else If SetAdd(Excl, S) Then ;
    End;
  End;
  BufFree(D);
End;

Var
  PushMsg : String;                    { compte rendu du serveur }

{ envoie la branche locale Branch vers Remote ; Force : sans verifier
  l'avance rapide }
Function DoPush(Const Remote, Branch : String; Force : Boolean) : Boolean;
Var Local, Old, X : TSha; Known, Excl, Added : TShaSet; L : TShaList;
    Q : TShaList; I, J, T, Pp, Ofs, Len, Sz : LongInt; C : TCommit;
    Req, Resp, D, Pk : TBuf; Ref, S, Fn : String; Ok : Boolean;
Begin
  DoPush := False;
  PushMsg := '';
  Ref := 'refs/heads/' + Branch;
  If Not RefRead(Ref, Local) Then
  Begin
    GitErr := 'la branche ' + Branch + ' n''a aucun commit'; Exit;
  End;
  If Not RemDiscover('git-receive-pack') Then Exit;
  Old := ShaZero;
  For I := 0 To RemRefs.N - 1 Do
    If RemRefs.Name[I] = Ref Then Old := RemRefs.Sha[I];
  If ShaEq(Old, Local) Then
  Begin
    RemClose;
    PushMsg := 'deja a jour';
    DoPush := True; Exit;
  End;
  SetInit(Known, 4096);
  For I := 0 To RemRefs.N - 1 Do
    If HasObject(RemRefs.Sha[I]) Then Ancestors(RemRefs.Sha[I], Known);
  If Not ShaIsZero(Old) And Not Force Then
  Begin
    If Not HasObject(Old) Or Not SetHas(Known, Old) Then
    Begin
      GitErr := 'le d'#130'p'#147't distant contient des commits absents : ' +
        'tirez (pull) d''abord';
      SetFree(Known); RemClose; Exit;
    End;
    SetInit(Excl, 1024);
    Ancestors(Local, Excl);
    Ok := SetHas(Excl, Old);
    SetFree(Excl);
    If Not Ok Then
    Begin
      GitErr := 'envoi refus'#130' : ce n''est pas une avance rapide, ' +
        'tirez (pull) d''abord';
      SetFree(Known); RemClose; Exit;
    End;
  End;
  { nouveaux commits et frontiere }
  SetInit(Excl, 4096); SetInit(Added, 4096);
  FillChar(L, SizeOf(L), 0); FillChar(Q, SizeOf(Q), 0);
  ListAdd(Q, Local);
  I := 0;
  While I < Q.N Do
  Begin
    X := Q.H^[I]; Inc(I);
    If SetHas(Known, X) Or Not SetAdd(Added, X) Then Continue;
    ListAdd(L, X);
    If CommitRead(X, C, Nil) Then
      For J := 0 To C.PN - 1 Do
        If SetHas(Known, C.Parent[J]) Then
        Begin
          If CommitRead(C.Parent[J], C, Nil) Then
            TreeObjs(C.Tree, Excl, Added, L, False);
          If CommitRead(X, C, Nil) Then ;
        End
        Else ListAdd(Q, C.Parent[J]);
  End;
  { arbres et fichiers des nouveaux commits }
  J := L.N;
  For I := 0 To J - 1 Do
    If CommitRead(L.H^[I], C, Nil) Then
      TreeObjs(C.Tree, Excl, Added, L, True);
  SetFree(Known); SetFree(Excl); SetFree(Added); ListFree(Q);
  { pack }
  BufInit(Req); BufInit(Resp); BufInit(D); BufInit(Pk);
  PackBegin(Pk, L.N);
  Ok := True;
  For I := 0 To L.N - 1 Do
  Begin
    If (I And 15) = 0 Then GitProgress('Compression des objets', I, L.N);
    If Not ObjGet(L.H^[I], T, Sz, D, Fn) Then
    Begin
      GitErr := 'objet manquant ' + ShaHex(L.H^[I]); Ok := False; Break;
    End;
    If Fn <> '' Then Ok := PackAddFile(Pk, T, Fn)
    Else PackAdd(Pk, T, D);
    If GitOom Then
    Begin
      GitErr := 'm'#130'moire insuffisante pour envoyer les objets';
      Ok := False;
    End;
    If Not Ok Then Break;
  End;
  ListFree(L);
  If Ok Then
  Begin
    PackEnd(Pk);
    PktStr0(Req, ShaHex(Old) + ' ' + ShaHex(Local) + ' ' + Ref,
      'report-status agent=' + AgentName + #10, False);
    PktFlush(Req);
    BufAppend(Req, Pk, 0, Pk.N);
    GitProgress('Envoi des objets', 0, 0);
    Ok := RemRpc('git-receive-pack', Req, Resp);
  End;
  If Ok Then
  Begin
    Ok := False;
    Pp := 0;
    While PktNext(Resp, Pp, Ofs, Len) Do
    Begin
      If Len < 0 Then Break;
      S := BufStrAt(Resp, Ofs, MinL(Len, 200));
      If S = 'unpack ok' Then Continue;
      If Copy(S, 1, 7) = 'unpack ' Then PushMsg := S
      Else If Copy(S, 1, 3) = 'ok ' Then Ok := True
      Else If Copy(S, 1, 3) = 'ng ' Then
        PushMsg := Copy(S, 4 + Length(Ref) + 1, 200)
      Else If Copy(S, 1, 4) = 'ERR ' Then PushMsg := Copy(S, 5, 200);
    End;
    If Not Ok Then
    Begin
      If PushMsg = '' Then PushMsg := 'reponse du serveur invalide';
      GitErr := 'refus du serveur : ' + PushMsg;
    End
    Else If RefWrite('refs/remotes/' + Remote + '/' + Branch, Local) Then ;
  End;
  BufFree(Req); BufFree(Resp); BufFree(D); BufFree(Pk);
  RemClose;
  DoPush := Ok;
End;

{ ==================================================================== }
{ Creation, clonage                                                     }
{ ==================================================================== }

Function SetRepo(Const Dir : String) : Boolean;
Begin
  WorkDir := Dir;
  If (WorkDir <> '') And (WorkDir[Length(WorkDir)] = PS) Then
    Delete(WorkDir, Length(WorkDir), 1);
  GitDir := WorkDir + PS + '.git';
  PacksRead := False;
  PackN := 0;
  SetRepo := DirExist(GitDir) And FileExist(GitPath('HEAD'));
End;

Function InitRepo(Const Dir, Branch : String) : Boolean;
Begin
  InitRepo := False;
  MkDirs(Dir);
  If SetRepo(Dir) Then
  Begin
    GitErr := 'ce dossier contient d'#130'j'#133' un d'#130'p'#147't Git'; Exit;
  End;
  MkDirs(GitPath('objects/pack'));
  MkDirs(GitPath('objects/info'));
  MkDirs(GitPath('refs/heads'));
  MkDirs(GitPath('refs/tags'));
  MkDirs(GitPath('info'));
  If Not FileSaveStr(GitPath('config'), '[core]' + #10 +
    #9'repositoryformatversion = 0' + #10 + #9'filemode = false' + #10 +
    #9'bare = false' + #10 + #9'logallrefupdates = true' + #10 +
    #9'symlinks = false' + #10 + #9'ignorecase = true' + #10) Then
  Begin
    GitErr := ''#130'criture impossible dans ' + Dir; Exit;
  End;
  If FileSaveStr(GitPath('description'), 'Unnamed repository' + #10) Then;
  SetHead('refs/heads/' + Branch);
  InitRepo := True;
End;

Procedure SetRemote(Const Name, Url : String);
Begin
  CfgSet('remote', Name, 'url', Url);
  CfgSet('remote', Name, 'fetch', '+refs/heads/*:refs/remotes/' + Name +
    '/*');
End;

Procedure SetUpstream(Const Branch, Remote : String);
Begin
  CfgSet('branch', Branch, 'remote', Remote);
  CfgSet('branch', Branch, 'merge', 'refs/heads/' + Branch);
End;

Function DoClone(Const Url, Dir : String) : Boolean;
Var B : String; H : TSha; I : LongInt; T : TFlat;
Begin
  DoClone := False;
  If Not InitRepo(Dir, 'main') Then Exit;
  SetRemote('origin', Url);
  RemUrl := Url;
  If Not DoFetch('origin') Then Exit;
  B := RemHead;
  If B = '' Then
    For I := 0 To RemRefs.N - 1 Do
      If (RemRefs.Name[I] = 'refs/heads/main') Or
         ((B = '') And (RemRefs.Name[I] = 'refs/heads/master')) Then
        B := RemRefs.Name[I];
  If B = '' Then
    For I := 0 To RemRefs.N - 1 Do
      If (B = '') And (Copy(RemRefs.Name[I], 1, 11) = 'refs/heads/') Then
        B := RemRefs.Name[I];
  If B = '' Then
  Begin
    { depot distant vide }
    DoClone := True; Exit;
  End;
  Delete(B, 1, 11);
  SetHead('refs/heads/' + B);
  If Not RefRead('refs/remotes/origin/' + B, H) Then
  Begin
    GitErr := 'branche distante introuvable'; Exit;
  End;
  If Not RefWrite('refs/heads/' + B, H) Then Exit;
  SetUpstream(B, 'origin');
  HeadSha := H;
  FlatInit(T);
  HeadF.N := 0; Chg.N := 0;
  If CommitFlat(H, T) Then DoClone := WorkUpdate(HeadF, T);
  FlatCopy(HeadF, T);
  FlatFree(T);
End;

{ ==================================================================== }
{ Transport d'OS/2 : verrou (DOSCALLS), sockets (TCPIP32), HTTP/1.1     }
{ ecrit ici (remplace WININET), https (TLS32.DLL), proxy                }
{ ==================================================================== }

Var
  LockSem : LongInt;                   { semaphore d'exclusion }
  LockOn : Boolean;
  LockDepth : LongInt;
  NetReady : Boolean;
  ProxyStr : String;                   { hote:port des Options, ou '' }
  EnvProxy : String;                   { SET HTTP_PROXY= de CONFIG.SYS }
  NetZ : Array[0..1023] Of Byte;
  NetAbort : Boolean;
  HRaw : Array[0..16383] Of Byte;      { octets recus (une requete a la fois) }

Procedure BigLock;
Begin
  If Not LockOn Then Exit;
  Dummy0 := DosRequestMutexSem(LockSem, -1);
  Inc(LockDepth);
End;

Procedure BigUnlock;
Begin
  If Not LockOn Then Exit;
  Dec(LockDepth);
  Dummy0 := DosReleaseMutexSem(LockSem);
End;

Function MemL4(A : LongInt) : LongInt;
Begin
  MemL4 := PLng(A)^;
End;

{ variable d'environnement (DosScanEnv) }
Function GetEnvS(Const Name : String) : String;
Var P : LongInt; S : String; Nm : Array[0..63] Of Byte;
Begin
  S := '';
  P := 0;
  PutZA(LongInt(@Nm), Name);
  If DosScanEnv(LongInt(@Nm), LongInt(@P)) = 0 Then
    If P <> 0 Then
      While (PByt(P)^ <> 0) And (Length(S) < 250) Do
      Begin
        S := S + Chr(PByt(P)^);
        Inc(P);
      End;
  GetEnvS := S;
End;

{ connexion TCP (git://, http, proxy) ; -1 si impossible }
Function TcpOpen(Const Host : String; Port : LongInt) : LongInt;
Var A : Array[0..15] Of Byte; S, IP, H, I, R : LongInt;
Begin
  TcpOpen := -1;
  If Not NetReady Then
  Begin
    Dummy0 := sock_init;
    NetReady := True;
  End;
  PutZA(LongInt(@NetZ), Host);
  IP := inet_addr(LongInt(@NetZ[0]));
  If (IP = -1) Or (IP = 0) Then
  Begin
    BigUnlock;
    H := gethostbyname(LongInt(@NetZ[0]));
    BigLock;
    If H = 0 Then
    Begin
      GitErr := 'ordinateur introuvable : ' + Host; Exit;
    End;
    { hostent d'OS/2 : h_addr_list en +16 }
    IP := MemL4(MemL4(MemL4(H + 16)));
  End;
  S := socket(2, 1, 6);
  If S = -1 Then
  Begin
    GitErr := 'impossible de cr'#130'er un socket'; Exit;
  End;
  For I := 0 To 15 Do A[I] := 0;
  A[0] := 16; A[1] := 2; A[2] := (Port Shr 8) And 255; A[3] := Port And 255;
  A[4] := IP And 255; A[5] := (IP Shr 8) And 255;
  A[6] := (IP Shr 16) And 255; A[7] := (IP Shr 24) And 255;
  BigUnlock;
  R := connect(S, LongInt(@A[0]), 16);
  BigLock;
  If R <> 0 Then
  Begin
    GitErr := 'connexion refus'#130'e : ' + Host + ':' + IStr(Port);
    Dummy0 := soclose(S); Exit;
  End;
  TcpOpen := S;
End;

Function TcpSend(H : LongInt; Var B : TBuf; Ofs, N : LongInt) : Boolean;
Var R : LongInt;
Begin
  TcpSend := False;
  While N > 0 Do
  Begin
    BigUnlock;
    R := send(H, LongInt(@B.P^[Ofs]), MinL(N, 16384), 0);
    BigLock;
    If R <= 0 Then Exit;
    Inc(Ofs, R); Dec(N, R);
  End;
  TcpSend := True;
End;

Function TcpRecv(H : LongInt; Var B : TBuf) : LongInt;
Var R : LongInt;
Begin
  If NetAbort Then
  Begin
    GitErr := 'op'#130'ration annul'#130'e'; TcpRecv := -1; Exit;
  End;
  BufNeed(B, B.N + 65536);
  If B.N + 65536 > B.Cap Then
  Begin
    GitErr := 'm'#130'moire insuffisante'; TcpRecv := -1; Exit;
  End;
  BigUnlock;
  R := recv(H, LongInt(@B.P^[B.N]), 65536, 0);
  BigLock;
  If R > 0 Then Inc(B.N, R);
  TcpRecv := R;
End;

Procedure TcpClose(H : LongInt);
Begin
  Dummy0 := shutdown(H, 2);
  Dummy0 := soclose(H);
End;

{ ---- HTTP/1.1 ----
  Une requete par connexion (Connection: close) ; reponse lue jusqu'a
  Content-Length, la fin du codage "chunked" ou la fermeture. Les
  octets du corps vont dans Resp, ou au pack recu (RecvFeed) pendant
  un fetch. }

Var
  HSock : LongInt;                     { socket de la requete }
  HTls : Boolean;                      { TLS32 sur HSock }

{ envoi sur la connexion (TLS ou non) ; verrou libre pendant l'appel }
Function HSendRaw(A, N : LongInt) : Boolean;
Var R, K : LongInt;
Begin
  HSendRaw := False;
  K := 0;
  While K < N Do
  Begin
    BigUnlock;
    If HTls Then R := TlsSend(1, A + K, MinL(N - K, 16384))
    Else R := send(HSock, A + K, MinL(N - K, 16384), 0);
    BigLock;
    If R <= 0 Then Exit;
    K := K + R;
  End;
  HSendRaw := True;
End;

Function HSendStr(Const S : String) : Boolean;
Var B : Array[0..259] Of Byte; I : LongInt;
Begin
  For I := 1 To Length(S) Do B[I - 1] := Ord(S[I]);
  HSendStr := HSendRaw(LongInt(@B), Length(S));
End;

{ recoit dans HRaw ; 0 : fin, -1 : erreur }
Function HRecvRaw : LongInt;
Var R : LongInt;
Begin
  BigUnlock;
  If HTls Then R := TlsRecv(1, LongInt(@HRaw), SizeOf(HRaw))
  Else R := recv(HSock, LongInt(@HRaw), SizeOf(HRaw), 0);
  BigLock;
  HRecvRaw := R;
End;

Procedure HClose;
Begin
  If HSock > 0 Then
  Begin
    If HTls Then Dummy0 := TlsClose(1);
    Dummy0 := shutdown(HSock, 2);
    Dummy0 := soclose(HSock);
  End;
  HSock := 0; HTls := False;
End;

{ hote du reseau local (sans proxy) }
Function LocalHost(Const H : String) : Boolean;
Var S : String;
Begin
  S := LowStr(H);
  LocalHost := (S = 'localhost') Or (Copy(S, 1, 4) = '127.') Or
    (Copy(S, 1, 3) = '10.') Or (Copy(S, 1, 8) = '192.168.');
End;

{ proxy a utiliser : Options, sinon HTTP_PROXY ; "hote:port" }
Procedure ProxyOf(Var PHost : String; Var PPort : LongInt);
Var S : String; K, E : LongInt;
Begin
  PHost := ''; PPort := 0;
  S := TrimS(ProxyStr);
  If S = '' Then S := TrimS(EnvProxy);
  If S = '' Then Exit;
  K := Pos('://', S);
  If K > 0 Then Delete(S, 1, K + 2);
  K := Pos('@', S);
  If K > 0 Then Delete(S, 1, K);
  K := Pos('/', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  K := Pos(':', S);
  If K = 0 Then
  Begin
    PHost := S; PPort := 80;
  End
  Else
  Begin
    PHost := Copy(S, 1, K - 1);
    Val(Copy(S, K + 1, 8), PPort, E);
    If (E <> 0) Or (PPort <= 0) Then PHost := '';
  End;
End;

{ en-tete de reponse : lit jusqu'a la ligne vide ; Hd recoit les
  en-tetes, Rest (dans HRaw a partir de RestOfs) le debut du corps }
Function HReadHead(Var Hd : TBuf; Var RestOfs, RestN : LongInt) : Boolean;
Var N, I, Start : LongInt;
Begin
  HReadHead := False;
  Hd.N := 0;
  Repeat
    If NetAbort Then
    Begin
      GitErr := 'op'#130'ration annul'#130'e'; Exit;
    End;
    N := HRecvRaw;
    If N <= 0 Then
    Begin
      GitErr := 'le serveur ' + UrlHost + ' a ferm'#130' la connexion';
      Exit;
    End;
    Start := Hd.N;
    BufMem(Hd, HRaw[0], N);
    { fin de l'en-tete (CR LF CR LF) }
    I := MaxL(0, Start - 3);
    While I + 3 < Hd.N Do
    Begin
      If (Hd.P^[I] = 13) And (Hd.P^[I + 1] = 10) And (Hd.P^[I + 2] = 13) And
         (Hd.P^[I + 3] = 10) Then
      Begin
        RestOfs := I + 4 - Start;
        RestN := N - RestOfs;
        Hd.N := I + 2;
        HReadHead := True;
        Exit;
      End;
      Inc(I);
    End;
  Until Hd.N > 65536;
  GitErr := 'en-t'#136'te HTTP trop long';
End;

{ valeur de l'en-tete Name (minuscules) dans Hd ; '' s'il est absent }
Function HHeader(Var Hd : TBuf; Const Name : String) : String;
Var I, J, E : LongInt; L, V : String;
Begin
  HHeader := '';
  I := 0;
  While I < Hd.N Do
  Begin
    E := I;
    While (E < Hd.N) And (Hd.P^[E] <> 10) Do Inc(E);
    J := I;
    While (J < E) And (Hd.P^[J] <> Ord(':')) Do Inc(J);
    If J < E Then
    Begin
      L := LowStr(BufStrAt(Hd, I, J - I));
      If L = Name Then
      Begin
        V := TrimS(BufStrAt(Hd, J + 1, E - J - 1));
        HHeader := V;
        Exit;
      End;
    End;
    I := E + 1;
  End;
End;

{ ajoute N octets de HRaw (a partir de Ofs) au corps de la reponse }
Procedure HBody(Var Resp : TBuf; Ofs, N : LongInt);
Begin
  If N <= 0 Then Exit;
  BufMem(Resp, HRaw[Ofs], N);
  If RecvOn Then RecvFeed(Resp);
End;

Var
  HChState, HChLeft : LongInt;         { decodage "chunked" }
  HChLine : String;

{ decode N octets du flux "chunked" ; vrai a la fin du dernier bloc }
Function HChunked(Var Resp : TBuf; Ofs, N : LongInt) : Boolean;
Var E, K, V, C : LongInt;
Begin
  HChunked := False;
  E := Ofs + N;
  While Ofs < E Do
  Begin
    Case HChState Of
      0 :                              { ligne de taille }
      Begin
        C := HRaw[Ofs]; Inc(Ofs);
        If C = 10 Then
        Begin
          V := 0;
          For K := 1 To Length(HChLine) Do
            If HexVal(HChLine[K]) >= 0 Then V := V * 16 + HexVal(HChLine[K])
            Else Break;
          HChLine := '';
          If V = 0 Then
          Begin
            HChState := 3;
            HChunked := True;
            Exit;
          End;
          HChLeft := V; HChState := 1;
        End
        Else If (C <> 13) And (Length(HChLine) < 60) Then
          HChLine := HChLine + Chr(C);
      End;
      1 :                              { donnees du bloc }
      Begin
        K := MinL(HChLeft, E - Ofs);
        HBody(Resp, Ofs, K);
        Ofs := Ofs + K;
        HChLeft := HChLeft - K;
        If HChLeft = 0 Then HChState := 2;
      End;
      2 :                              { CR LF apres le bloc }
      Begin
        If HRaw[Ofs] = 10 Then HChState := 0;
        Inc(Ofs);
      End;
    Else
      Begin
        HChunked := True; Exit;
      End;
    End;
  End;
End;

{ requete HTTP(S) ; Hdr : en-tetes supplementaires separes par #13#10 ;
  Body : corps envoye (POST) ; Resp : corps recu ; Status : code HTTP }
Function HttpReq(Const Method, Url, Hdr : String; Var Body, Resp : TBuf;
  Var Status : LongInt) : Boolean;
Var PHost, Path, Req, Loc, CurUrl, Meth, S : String; PPort, Port, N, Ofs,
    Redir, K, Len, Last, Got : LongInt; Hd : TBuf; Ok, Chunk, Done,
    UseProxy : Boolean; Eb : Array[0..255] Of Byte; Hb : Array[0..299] Of
    Byte;
Begin
  HttpReq := False;
  Status := 0;
  Resp.N := 0;
  CurUrl := Url; Meth := Method;
  BufInit(Hd);
  Redir := 0;
  Repeat
    Status := 0;
    Resp.N := 0;
    If Not UrlSplit(CurUrl) Or (UrlScheme = 'git') Then
    Begin
      GitErr := 'URL non valable : ' + CurUrl; BufFree(Hd); Exit;
    End;
    ProxyOf(PHost, PPort);
    UseProxy := (PHost <> '') And Not LocalHost(UrlHost);
    { connexion (au proxy ou au serveur) }
    If UseProxy Then HSock := TcpOpen(PHost, PPort)
    Else HSock := TcpOpen(UrlHost, UrlPort);
    If HSock <= 0 Then
    Begin
      HSock := 0;
      If UseProxy Then GitErr := 'proxy ' + PHost + ':' + IStr(PPort) +
        ' injoignable'
      Else GitErr := 'connexion impossible '#133' ' + UrlHost + ':' +
        IStr(UrlPort);
      BufFree(Hd); Exit;
    End;
    HTls := False;
    Port := UrlPort;
    { https par un proxy : tunnel CONNECT }
    If UseProxy And (UrlScheme = 'https') Then
    Begin
      Ok := HSendStr('CONNECT ' + UrlHost + ':' + IStr(Port) +
        ' HTTP/1.1'#13#10'Host: ' + UrlHost + ':' + IStr(Port) + #13#10 +
        'User-Agent: ' + AgentName + #13#10#13#10);
      If Ok Then Ok := HReadHead(Hd, Ofs, N);
      If Ok Then
      Begin
        S := BufStrAt(Hd, 0, 40);
        K := Pos(' ', S);
        Val(Copy(S, K + 1, 3), Status, Len);
        If Status <> 200 Then
        Begin
          GitErr := 'le proxy refuse le tunnel vers ' + UrlHost + ' (' +
            IStr(Status) + ')';
          Ok := False;
        End;
        Status := 0;
      End;
      If Not Ok Then
      Begin
        HClose; BufFree(Hd); Exit;
      End;
    End;
    If UrlScheme = 'https' Then
    Begin
      GitProgress('Connexion s'#130'curis'#130'e '#133' ' + UrlHost, 0, 0);
      PutZA(LongInt(@Hb), UrlHost);
      BigUnlock;
      K := TlsOpen(HSock, LongInt(@Hb));
      BigLock;
      If K <> 1 Then
      Begin
        Eb[0] := 0;
        Dummy0 := TlsError(LongInt(@Eb), 250);
        S := '';
        K := 0;
        While (Eb[K] <> 0) And (K < 250) Do
        Begin
          S := S + Chr(Eb[K]); Inc(K);
        End;
        GitErr := 'connexion s'#130'curis'#130'e impossible '#133' ' + UrlHost +
          ' (TLS : ' + S + ')';
        HClose; BufFree(Hd); Exit;
      End;
      HTls := True;
    End;
    { requete }
    If UseProxy And (UrlScheme = 'http') Then Path := CurUrl
    Else Path := UrlPath;
    Req := Meth + ' ' + Path + ' HTTP/1.1'#13#10;
    If ((UrlScheme = 'https') And (Port = 443)) Or
       ((UrlScheme = 'http') And (Port = 80)) Then S := UrlHost
    Else S := UrlHost + ':' + IStr(Port);
    Ok := HSendStr(Req) And HSendStr('Host: ' + S + #13#10) And
      HSendStr('User-Agent: ' + AgentName + #13#10) And
      HSendStr('Accept-Encoding: identity'#13#10'Connection: close'#13#10);
    If Ok And ((Body.N > 0) Or (Meth = 'POST')) Then
      Ok := HSendStr('Content-Length: ' + IStr(Body.N) + #13#10);
    If Ok And (Pos('accept:', LowStr(Hdr)) = 0) Then
      Ok := HSendStr('Accept: */*'#13#10);
    { en-tetes supplementaires (Hdr peut depasser 255 : par morceaux) }
    K := 1;
    While Ok And (K <= Length(Hdr)) Do
    Begin
      Ok := HSendStr(Copy(Hdr, K, 200));
      K := K + 200;
    End;
    If Ok Then Ok := HSendStr(#13#10);
    If Ok And (Body.N > 0) Then
    Begin
      GitProgress('Envoi', 0, 0);
      Ok := HSendRaw(LongInt(@Body.P^[0]), Body.N);
    End;
    If Not Ok Then
    Begin
      GitErr := 'envoi impossible vers ' + UrlHost;
      HClose; BufFree(Hd); Exit;
    End;
    { reponse : ligne d'etat et en-tetes }
    If Not HReadHead(Hd, Ofs, N) Then
    Begin
      HClose; BufFree(Hd); Exit;
    End;
    S := BufStrAt(Hd, 0, 60);
    K := Pos(' ', S);
    Val(Copy(S, K + 1, 3), Status, Len);
    If Len <> 0 Then Status := 0;
    If Status = 0 Then
    Begin
      GitErr := 'r'#130'ponse HTTP non valable de ' + UrlHost;
      HClose; BufFree(Hd); Exit;
    End;
    { redirection }
    Loc := HHeader(Hd, 'location');
    If ((Status = 301) Or (Status = 302) Or (Status = 303) Or
        (Status = 307) Or (Status = 308)) And (Loc <> '') And (Redir < 5) Then
    Begin
      HClose;
      If Copy(Loc, 1, 1) = '/' Then
      Begin
        If ((UrlScheme = 'https') And (Port = 443)) Or
           ((UrlScheme = 'http') And (Port = 80)) Then
          Loc := UrlScheme + '://' + UrlHost + Loc
        Else Loc := UrlScheme + '://' + UrlHost + ':' + IStr(Port) + Loc;
      End;
      CurUrl := Loc;
      If (Status = 303) Or ((Status <= 302) And (Meth <> 'POST')) Then
        Meth := 'GET';
      Inc(Redir);
      Continue;
    End;
    Break;
  Until False;
  { corps }
  Chunk := Pos('chunked', LowStr(HHeader(Hd, 'transfer-encoding'))) > 0;
  S := HHeader(Hd, 'content-length');
  Len := -1;
  If (S <> '') And Not Chunk Then
  Begin
    Val(S, Len, K);
    If K <> 0 Then Len := -1;
  End;
  If Meth = 'HEAD' Then Len := 0;
  HChState := 0; HChLeft := 0; HChLine := '';
  Got := 0; Last := 0;
  Done := Len = 0;
  If (N > 0) And Not Done Then
  Begin
    If Chunk Then Done := HChunked(Resp, Ofs, N)
    Else
    Begin
      If (Len >= 0) And (N > Len) Then N := Len;
      HBody(Resp, Ofs, N);
      Got := N;
      Done := (Len >= 0) And (Got >= Len);
    End;
  End;
  While Not Done Do
  Begin
    If NetAbort Then
    Begin
      GitErr := 'op'#130'ration annul'#130'e'; Status := 0; Break;
    End;
    If GitOom Then
    Begin
      GitErr := 'm'#130'moire insuffisante'; Status := 0; Break;
    End;
    N := HRecvRaw;
    If N <= 0 Then
    Begin
      { fin de connexion : normale sans longueur annoncee }
      If (Len >= 0) Or Chunk Then
      Begin
        GitErr := 'r'#130'ponse de ' + UrlHost + ' tronqu'#130'e';
        Status := 0;
      End;
      Break;
    End;
    If Chunk Then Done := HChunked(Resp, 0, N)
    Else
    Begin
      If (Len >= 0) And (Got + N > Len) Then N := Len - Got;
      HBody(Resp, 0, N);
      Got := Got + N;
      Done := (Len >= 0) And (Got >= Len);
    End;
    If Not RecvOn And (Resp.N - Last >= 65536) Then
    Begin
      GitProgress('R'#130'ception', Resp.N, 0);
      Last := Resp.N;
    End;
  End;
  HClose;
  BufFree(Hd);
  HttpReq := Status > 0;
End;

{ ==================================================================== }
{ Fichiers d'OS/2 (poignees de DosOpen)                                 }
{ ==================================================================== }

Function FOpenR(Const P : String) : LongInt;
Var H, Act : LongInt;
Begin
  H := 0; Act := 0;
  { ouvrir s'il existe ; lecture seule, partage permis }
  If DosOpen(FZa(P), LongInt(@H), LongInt(@Act), 0, 0, $01, $40, 0) <> 0 Then
    H := -1;
  FOpenR := H;
End;

Function FCreate(Const P : String) : LongInt;
Var H, Act : LongInt;
Begin
  H := 0; Act := 0;
  { creer ou remplacer ; lecture et ecriture }
  If DosOpen(FZa(P), LongInt(@H), LongInt(@Act), 0, 0, $12, $42, 0) <> 0 Then
    H := -1;
  FCreate := H;
End;

Function FReadAt(H, Pos : LongInt; Q : PBytes; N : LongInt) : LongInt;
Var R, NP : LongInt;
Begin
  FReadAt := 0;
  NP := 0;
  Breathe(N + 1024);
  If DosSetFilePtr(H, Pos, 0, LongInt(@NP)) <> 0 Then Exit;
  R := 0;
  If DosRead(H, LongInt(Q), N, LongInt(@R)) <> 0 Then Exit;
  FReadAt := R;
End;

Function FWrite(H : LongInt; Q : PBytes; N : LongInt) : Boolean;
Var W : LongInt;
Begin
  W := 0;
  If N <= 0 Then
  Begin
    FWrite := True; Exit;
  End;
  Breathe(N + 1024);
  FWrite := (DosWrite(H, LongInt(Q), N, LongInt(@W)) = 0) And (W = N);
End;

{ taille (FILESTATUS3 de DosQueryFileInfo) }
Function FSize(H : LongInt) : LongInt;
Var B : Array[0..31] Of Byte;
Begin
  FSize := 0;
  If DosQueryFileInfo(H, 1, LongInt(@B), 24) = 0 Then
    FSize := PLng(LongInt(@B) + 12)^;
End;

Procedure FClose(H : LongInt);
Begin
  If H >= 0 Then Dummy0 := DosClose(H);
End;

Function FRmDir(Const P : String) : Boolean;
Begin
  FRmDir := DosDeleteDir(FZa(P)) = 0;
End;

{ ==================================================================== }
{ Zero Git : ligne de commande                                          }
{ ==================================================================== }

Function DosQueryHType(H, PType, PAttr : LongInt) : LongInt; External 'DOSCALLS';
Function KbdCharIn(PKey, Wait, H : LongInt) : LongInt; External 'KBDCALLS';
Function KGetCommandLine : LongInt; External 'DOSCALLS' Name 'GetCommandLineA';
Function KCreateFile(PName, Access, Share, Sec, Disp, Flags, Templ : LongInt) : LongInt; External 'DOSCALLS' Name 'CreateFileA';
Function KCloseHandle(H : LongInt) : LongInt; External 'DOSCALLS' Name 'CloseHandle';
Function KGetStdHandle(N : LongInt) : LongInt; External 'DOSCALLS' Name 'GetStdHandle';
Function KSetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS' Name 'SetStdHandle';
Function KCreateProcess(App, Cmd, PAttr, TAttr, Inherit, Flags, Env, Dir, SInfo, PInfo : LongInt) : LongInt; External 'DOSCALLS' Name 'CreateProcessA';
Function KWaitForSingleObject(H, Ms : LongInt) : LongInt; External 'DOSCALLS' Name 'WaitForSingleObject';
Function KGetExitCodeProcess(H, PCode : LongInt) : LongInt; External 'DOSCALLS' Name 'GetExitCodeProcess';
Function KGetCurrentDirectory(N, Buf : LongInt) : LongInt; External 'DOSCALLS' Name 'GetCurrentDirectoryA';
Function KSetCurrentDirectory(PName : LongInt) : LongInt; External 'DOSCALLS' Name 'SetCurrentDirectoryA';
Function KSetEnvironmentVariable(N, V : LongInt) : LongInt; External 'DOSCALLS' Name 'SetEnvironmentVariableA';

Const
  ZgVersion = '2.47.0';
  MaxArg = 200;

Var
  Arg : Array[0..MaxArg] Of String;    { arguments de la commande Git }
  NArg : LongInt;
  OutBuf : Array[0..8191] Of Byte;
  OutN : LongInt;
  OutTty, ErrTty, InTty : Boolean;     { console (et non fichier/tuyau) }
  ErrToOut : Boolean;                  { --stderr-to-stdout (Zero Lazygit) }
  UseColor : Boolean;
  ColorMode : LongInt;                 { -1 auto, 0 jamais, 1 toujours }
  Quiet : Boolean;
  ExitCode : LongInt;
  CwdAbs : String;                     { dossier courant }
  Prefix : String;                     { dossier courant dans le depot (a/b/) }
  IsBare, HaveRepo : Boolean;
  CmdName : String;
  ZBufA, ZBufB : Array[0..511] Of Byte;
  CapOn : Boolean;                     { sortie capturee dans CapBuf }
  CapBuf : TBuf;

{ ---- sortie standard (tamponnee) et sortie d'erreur ---- }

Procedure OutFlush;
Var W : LongInt;
Begin
  If OutN > 0 Then
  Begin
    W := 0;
    If CapOn Then BufMem(CapBuf, OutBuf, OutN)
    Else Dummy0 := DosWrite(1, LongInt(@OutBuf), OutN, LongInt(@W));
  End;
  OutN := 0;
End;

Procedure OutCh(C : Char);
Begin
  If OutN >= SizeOf(OutBuf) - 2 Then OutFlush;
  If (C = #10) And OutTty And Not CapOn Then
  Begin
    OutBuf[OutN] := 13; Inc(OutN);
  End;
  OutBuf[OutN] := Ord(C); Inc(OutN);
End;

Procedure OutS(Const S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do OutCh(S[I]);
End;

Procedure OutLn(Const S : String);
Begin
  OutS(S); OutCh(#10);
End;

{ octets d'un tampon (contenu binaire possible) }
Procedure OutMem(Var B : TBuf; Ofs, N : LongInt);
Var I : LongInt;
Begin
  For I := Ofs To Ofs + N - 1 Do OutCh(Chr(B.P^[I]));
End;

Procedure ErrS(Const S : String);
Var B : Array[0..519] Of Byte; I, W : LongInt;
Begin
  If ErrToOut Then
  Begin
    { --stderr-to-stdout : dans la sortie standard (fichier du lanceur) }
    OutS(S);
    OutFlush;
    Exit;
  End;
  OutFlush;
  W := 0;
  For I := 1 To Length(S) Do
  Begin
    If (S[I] = #10) And ErrTty Then
    Begin
      B[W] := 13; Inc(W);
    End;
    B[W] := Ord(S[I]); Inc(W);
  End;
  I := 0;
  Dummy0 := DosWrite(2, LongInt(@B), W, LongInt(@I));
End;

Procedure ErrLn(Const S : String);
Begin
  ErrS(S + #10);
End;

Procedure Quit(Code : LongInt);
Begin
  OutFlush;
  BigClear;
  Halt(Code);
End;

Procedure Die(Const S : String);
Begin
  ErrLn('fatal: ' + S);
  Quit(128);
End;

Procedure ErrorMsg(Const S : String);
Begin
  ErrLn('error: ' + S);
End;

Procedure Warn(Const S : String);
Begin
  ErrLn('warning: ' + S);
End;

Procedure Hint(Const S : String);
Begin
  ErrLn('hint: ' + S);
End;

{ ---- couleurs ANSI (comme git) ---- }

Const
  CReset = #27'[m';
  CRed = #27'[31m';
  CGreen = #27'[32m';
  CYellow = #27'[33m';
  CBlue = #27'[34m';
  CMagenta = #27'[35m';
  CCyan = #27'[36m';
  CBold = #27'[1m';
  CBRed = #27'[1;31m';
  CBGreen = #27'[1;32m';
  CBYellow = #27'[1;33m';
  CBBlue = #27'[1;34m';
  CBMagenta = #27'[1;35m';
  CBCyan = #27'[1;36m';

Function Clr(Const C, S : String) : String;
Var R : String;
Begin
  If UseColor And (S <> '') Then R := C + S + CReset Else R := S;
  Clr := R;
End;

Function CS(Const C : String) : String;
Var R : String;
Begin
  If UseColor Then R := C Else R := '';
  CS := R;
End;

{ ---- texte UTF-8 (contenu du depot) vers la console (page 850) ---- }
Function U(Const S : String) : String;
Var R : String; I : LongInt;
Begin
  R := S;
  If OutTty Then
  Begin
    For I := 1 To Length(S) Do
      If Ord(S[I]) >= 128 Then
      Begin
        R := AnsiToOem(Utf8ToAnsi(S));
        Break;
      End;
  End;
  U := R;
End;

{ texte tape a la console (page 850) vers UTF-8 }
Function ToUtf8(Const S : String) : String;
Var R : String; I : LongInt;
Begin
  R := S;
  For I := 1 To Length(S) Do
    If Ord(S[I]) >= 128 Then
    Begin
      R := AnsiToUtf8(OemToAnsi(S));
      Break;
    End;
  ToUtf8 := R;
End;

{ chemin cite comme git (core.quotePath) : "a\303\251" }
Function QPath(Const S : String) : String;
Var R : String; I, C : LongInt; Need : Boolean;
Begin
  Need := False;
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    If (C < 32) Or (C >= 127) Or (S[I] = '"') Or (S[I] = '\') Then Need := True;
  End;
  If Not Need Then
  Begin
    QPath := S; Exit;
  End;
  R := '"';
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    If S[I] = '"' Then R := R + '\"'
    Else If S[I] = '\' Then R := R + '\\'
    Else If C = 9 Then R := R + '\t'
    Else If C = 10 Then R := R + '\n'
    Else If (C < 32) Or (C >= 127) Then
      R := R + '\' + Chr(48 + (C Shr 6)) + Chr(48 + ((C Shr 3) And 7)) + Chr(48 + (C And 7))
    Else R := R + S[I];
  End;
  QPath := R + '"';
End;

{ ---- chaines ---- }

Function StartsWith(Const S, P : String) : Boolean;
Begin
  StartsWith := Copy(S, 1, Length(P)) = P;
End;

Function EndsWith(Const S, P : String) : Boolean;
Begin
  EndsWith := (Length(S) >= Length(P)) And (Copy(S, Length(S) - Length(P) + 1, Length(P)) = P);
End;

Function PadR(Const S : String; N : LongInt) : String;
Var R : String;
Begin
  R := S;
  While Length(R) < N Do R := R + ' ';
  PadR := R;
End;

Function PadL(Const S : String; N : LongInt) : String;
Var R : String;
Begin
  R := S;
  While Length(R) < N Do R := ' ' + R;
  PadL := R;
End;

Function Spaces(N : LongInt) : String;
Var R : String;
Begin
  R := '';
  While Length(R) < N Do R := R + ' ';
  Spaces := R;
End;

Function StrToIntDef(Const S : String; D : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  Val(S, V, E);
  If (E <> 0) Or (S = '') Then V := D;
  StrToIntDef := V;
End;

Function IsDigits(Const S : String) : Boolean;
Var I : LongInt;
Begin
  IsDigits := False;
  If S = '' Then Exit;
  For I := 1 To Length(S) Do If (S[I] < '0') Or (S[I] > '9') Then Exit;
  IsDigits := True;
End;

Function IsHex(Const S : String) : Boolean;
Var I : LongInt;
Begin
  IsHex := False;
  If S = '' Then Exit;
  For I := 1 To Length(S) Do If HexVal(S[I]) < 0 Then Exit;
  IsHex := True;
End;

Function ReplaceAll(Const S, A, B : String) : String;
Var R, T : String; K : LongInt;
Begin
  R := ''; T := S;
  K := Pos(A, T);
  While (K > 0) And (A <> '') Do
  Begin
    R := R + Copy(T, 1, K - 1) + B;
    Delete(T, 1, K + Length(A) - 1);
    K := Pos(A, T);
  End;
  ReplaceAll := R + T;
End;

{ ShaHex abrege }
Var
  AbbrevLen : LongInt;

Function Short(Const H : TSha) : String;
Var R : String;
Begin
  R := Copy(ShaHex(H), 1, AbbrevLen);
  Short := R;
End;

Function Plural(N : LongInt; Const One, Many : String) : String;
Var R : String;
Begin
  If N = 1 Then R := IStr(N) + ' ' + One Else R := IStr(N) + ' ' + Many;
  Plural := R;
End;

{ ---- motifs (fnmatch) : * ? [..] ; Slash : * traverse / ---- }
Function WildM(Const P : String; PI : LongInt; Const S : String; SI : LongInt; Slash, NoCase : Boolean) : Boolean;
Var K : LongInt; Ok, Neg : Boolean; A, B, C : Char;
Begin
  WildM := False;
  While PI <= Length(P) Do
  Begin
    If P[PI] = '*' Then
    Begin
      While (PI <= Length(P)) And (P[PI] = '*') Do Inc(PI);
      If PI > Length(P) Then
      Begin
        If Slash Then WildM := True
        Else WildM := Pos('/', Copy(S, SI, 255)) = 0;
        Exit;
      End;
      For K := SI To Length(S) + 1 Do
      Begin
        If WildM(P, PI, S, K, Slash, NoCase) Then
        Begin
          WildM := True; Exit;
        End;
        If (K <= Length(S)) And (S[K] = '/') And Not Slash Then Exit;
      End;
      Exit;
    End;
    If SI > Length(S) Then Exit;
    C := S[SI];
    If NoCase Then C := UpCase(C);
    If P[PI] = '?' Then
    Begin
      If (S[SI] = '/') And Not Slash Then Exit;
    End
    Else If P[PI] = '[' Then
    Begin
      Inc(PI);
      Neg := (PI <= Length(P)) And ((P[PI] = '!') Or (P[PI] = '^'));
      If Neg Then Inc(PI);
      Ok := False;
      While (PI <= Length(P)) And (P[PI] <> ']') Do
      Begin
        A := P[PI]; If NoCase Then A := UpCase(A);
        If (PI + 2 <= Length(P)) And (P[PI + 1] = '-') And (P[PI + 2] <> ']') Then
        Begin
          B := P[PI + 2]; If NoCase Then B := UpCase(B);
          If (C >= A) And (C <= B) Then Ok := True;
          Inc(PI, 3);
        End
        Else
        Begin
          If C = A Then Ok := True;
          Inc(PI);
        End;
      End;
      If Ok = Neg Then Exit;
    End
    Else
    Begin
      If (P[PI] = '\') And (PI < Length(P)) Then Inc(PI);
      A := P[PI]; If NoCase Then A := UpCase(A);
      If A <> C Then Exit;
    End;
    Inc(PI); Inc(SI);
  End;
  WildM := SI > Length(S);
End;

Function Wild(Const P, S : String) : Boolean;
Begin
  Wild := WildM(P, 1, S, 1, True, False);
End;

Function HasWild(Const S : String) : Boolean;
Begin
  HasWild := (Pos('*', S) > 0) Or (Pos('?', S) > 0) Or (Pos('[', S) > 0);
End;

{ ---- arguments : ligne de commande decoupee comme le fait git pour
  Windows (guillemets doubles, \" dans les guillemets) ---- }

Procedure ParseCmdLine;
Var P, C, Q : LongInt; S : String; InQ, Any, First : Boolean;
Begin
  NArg := 0;
  P := KGetCommandLine;
  If P = 0 Then
  Begin
    For C := 1 To ParamCount Do
      If NArg < MaxArg Then
      Begin
        Arg[NArg] := ParamStr(C); Inc(NArg);
      End;
    Exit;
  End;
  First := True;
  Repeat
    While (PByt(P)^ = 32) Or (PByt(P)^ = 9) Do Inc(P);
    If PByt(P)^ = 0 Then Break;
    S := ''; InQ := False; Any := False;
    While PByt(P)^ <> 0 Do
    Begin
      C := PByt(P)^;
      If ((C = 32) Or (C = 9)) And Not InQ Then Break;
      If C = 92 Then
      Begin
        { barres obliques inverses suivies d'un guillemet }
        Q := 0;
        While PByt(P)^ = 92 Do
        Begin
          Inc(Q); Inc(P);
        End;
        If PByt(P)^ = 34 Then
        Begin
          While Q >= 2 Do
          Begin
            If Length(S) < 255 Then S := S + '\';
            Dec(Q, 2);
          End;
          If Q = 1 Then
          Begin
            If Length(S) < 255 Then S := S + '"';
            Inc(P);
          End;
        End
        Else
          While Q > 0 Do
          Begin
            If Length(S) < 255 Then S := S + '\';
            Dec(Q);
          End;
        Any := True;
        Continue;
      End;
      If C = 34 Then
      Begin
        InQ := Not InQ; Any := True; Inc(P); Continue;
      End;
      If Length(S) < 255 Then S := S + Chr(C);
      Any := True;
      Inc(P);
    End;
    If First Then First := False
    Else If (Any Or (S <> '')) And (NArg < MaxArg) Then
    Begin
      Arg[NArg] := S; Inc(NArg);
    End;
  Until False;
End;

Procedure ArgDel(I : LongInt);
Var K : LongInt;
Begin
  For K := I To NArg - 2 Do Arg[K] := Arg[K + 1];
  Dec(NArg);
End;

{ ---- environnement ---- }

Procedure SetEnvS(Const Name, V : String);
Begin
  PutZA(LongInt(@ZBufA), Name);
  PutZA(LongInt(@ZBufB), V);
  Dummy0 := KSetEnvironmentVariable(LongInt(@ZBufA), LongInt(@ZBufB));
End;

{ ---- chemins ---- }

Function GetCwd : String;
Var B : Array[0..299] Of Byte; N, I : LongInt; S : String;
Begin
  FillChar(B, SizeOf(B), 0);
  N := KGetCurrentDirectory(280, LongInt(@B));
  S := '';
  I := 0;
  While (I < 280) And (B[I] <> 0) Do
  Begin
    S := S + Chr(B[I]); Inc(I);
  End;
  If N <= 0 Then S := 'C:\';
  For I := 1 To Length(S) Do If S[I] = '/' Then S[I] := '\';
  If (Length(S) > 3) And (S[Length(S)] = '\') Then Delete(S, Length(S), 1);
  GetCwd := S;
End;

Function ChDirTo(Const D : String) : Boolean;
Begin
  PutZA(LongInt(@ZBufA), D);
  ChDirTo := KSetCurrentDirectory(LongInt(@ZBufA)) <> 0;
End;

{ chemin absolu du systeme (lettre:\...) sans . ni .. }
Function AbsPath(P : String) : String;
Var R, Part, Res : String; K, I : LongInt;
Begin
  For I := 1 To Length(P) Do If P[I] = '/' Then P[I] := '\';
  If (Length(P) >= 2) And (P[2] = ':') Then
  Begin
    R := UpCase(P[1]) + ':';
    Delete(P, 1, 2);
    If (P = '') Or (P[1] <> '\') Then
    Begin
      If UpCase(CwdAbs[1]) = R[1] Then P := Copy(CwdAbs, 3, 255) + '\' + P
      Else P := '\' + P;
    End;
  End
  Else If (P <> '') And (P[1] = '\') Then R := Copy(CwdAbs, 1, 2)
  Else
  Begin
    R := Copy(CwdAbs, 1, 2);
    P := Copy(CwdAbs, 3, 255) + '\' + P;
  End;
  { normalise }
  Res := '';
  While P <> '' Do
  Begin
    While (P <> '') And (P[1] = '\') Do Delete(P, 1, 1);
    K := Pos('\', P);
    If K = 0 Then
    Begin
      Part := P; P := '';
    End
    Else
    Begin
      Part := Copy(P, 1, K - 1); Delete(P, 1, K);
    End;
    If (Part = '') Or (Part = '.') Then Continue;
    If Part = '..' Then
    Begin
      K := Length(Res);
      While (K > 0) And (Res[K] <> '\') Do Dec(K);
      If K > 0 Then Res := Copy(Res, 1, K - 1) Else Res := '';
    End
    Else Res := Res + '\' + Part;
  End;
  If Res = '' Then Res := '\';
  AbsPath := R + Res;
End;

{ chemin du depot (a/b) d'un chemin donne par l'utilisateur ; '' : la
  racine ; '?' : hors du depot }
Function RepoRel(P : String) : String;
Var A, W, R : String; I : LongInt;
Begin
  If P = '' Then P := '.';
  A := AbsPath(P);
  W := WorkDir;
  If UpStr(A) = UpStr(W) Then R := ''
  Else If UpStr(Copy(A, 1, Length(W) + 1)) = UpStr(W + '\') Then
  Begin
    R := Copy(A, Length(W) + 2, 255);
    For I := 1 To Length(R) Do If R[I] = '\' Then R[I] := '/';
  End
  Else If (Length(W) = 3) And (UpStr(Copy(A, 1, 3)) = UpStr(W)) Then
  Begin
    R := Copy(A, 4, 255);
    For I := 1 To Length(R) Do If R[I] = '\' Then R[I] := '/';
  End
  Else R := '?';
  RepoRel := R;
End;

{ chemin du depot -> chemin affiche relatif au dossier courant (comme
  git status) }
Function RelShow(Const P : String) : String;
Var A, B, R : String; K : LongInt;
Begin
  If Prefix = '' Then
  Begin
    RelShow := P; Exit;
  End;
  A := Prefix; B := P; R := '';
  { partie commune }
  While True Do
  Begin
    K := Pos('/', A);
    If K = 0 Then Break;
    If Copy(B, 1, K) = Copy(A, 1, K) Then
    Begin
      Delete(A, 1, K); Delete(B, 1, K);
    End
    Else Break;
  End;
  While A <> '' Do
  Begin
    K := Pos('/', A);
    If K = 0 Then Break;
    R := R + '../';
    Delete(A, 1, K);
  End;
  RelShow := R + B;
End;

{ ---- lancement de programmes ---- }

{ ligne de commande executee (programme .EXE ou CMD /C) ; OutFile :
  sortie standard redirigee ; rend le code de sortie (-1 : impossible) }
Function RunCmd(Const Line, OutFile : String) : LongInt;
Var PInfo : Array[0..3] Of LongInt; SInfo : Array[0..16] Of LongInt;
    Code, H, R : LongInt; L : Array[0..299] Of Byte;
Begin
  RunCmd := -1;
  OutFlush;
  FillChar(PInfo, SizeOf(PInfo), 0);
  FillChar(SInfo, SizeOf(SInfo), 0);
  SInfo[0] := 68;
  H := -1;
  If OutFile <> '' Then
  Begin
    PutZA(LongInt(@ZBufA), OutFile);
    H := KCreateFile(LongInt(@ZBufA), LongInt($40000000), 0, 0, 2, $80, 0);
    If H <> -1 Then Dummy0 := KSetStdHandle(-11, H);
  End;
  PutZA(LongInt(@L), Line);
  R := KCreateProcess(0, LongInt(@L), 0, 0, 1, 0, 0, 0, LongInt(@SInfo[0]), LongInt(@PInfo[0]));
  If R <> 0 Then
  Begin
    Dummy0 := KWaitForSingleObject(PInfo[0], -1);
    Code := 0;
    Dummy0 := KGetExitCodeProcess(PInfo[0], LongInt(@Code));
    Dummy0 := KCloseHandle(PInfo[0]);
    RunCmd := Code;
  End;
  If H <> -1 Then
  Begin
    Dummy0 := KSetStdHandle(-11, 1);
    Dummy0 := KCloseHandle(H);
  End;
End;

{ commande de l'interpreteur (COMSPEC, sinon C:\CMD.EXE) }
Function RunShell(Const Cmd : String) : LongInt;
Var Sh : String;
Begin
  Sh := GetEnvS('COMSPEC');
  If Sh = '' Then Sh := 'C:\CMD.EXE';
  RunShell := RunCmd(Sh + ' /C ' + Cmd, '');
End;

{ chemin de ce programme (pour se relancer : sous-modules) }
Function SelfExe : String;
Var S : String;
Begin
  S := 'C:\GIT.EXE';
  If Not FileExist(S) Then S := 'GIT.EXE';
  SelfExe := S;
End;

{ ---- saisie a la console ---- }

Function ReadLineCon(Const Prompt : String; Echo : Boolean) : String;
Var K : Array[0..9] Of Byte; S : String; C : LongInt; B : Array[0..0] Of Byte; R : LongInt;
Begin
  ErrS(Prompt);
  S := '';
  If Not InTty Then
  Begin
    Repeat
      R := 0;
      If (DosRead(0, LongInt(@B), 1, LongInt(@R)) <> 0) Or (R <= 0) Then Break;
      C := B[0];
      If C = 10 Then Break;
      If (C <> 13) And (Length(S) < 255) Then S := S + Chr(C);
    Until False;
    ReadLineCon := S;
    Exit;
  End;
  Repeat
    FillChar(K, 10, 0);
    Dummy0 := KbdCharIn(LongInt(@K), 0, 0);
    C := K[0];
    If (C = 8) And (S <> '') Then
    Begin
      Delete(S, Length(S), 1);
      If Echo Then ErrS(#8' '#8);
    End
    Else If (C >= 32) And (Length(S) < 255) Then
    Begin
      S := S + Chr(C);
      If Echo Then ErrS(Chr(C));
    End;
  Until (C = 13) Or (C = 10);
  ErrS(#10);
  ReadLineCon := S;
End;

{ ---- progression (operations reseau, gc) : sur la sortie d'erreur ---- }
Var
  ProgLast : String;
  ProgTick0 : LongInt;
  ProgOn : Boolean;

Procedure GitProgress(Const What : String; Done, Total : LongInt);
Var S : String; T : LongInt;
Begin
  If Quiet Or Not ErrTty Or Not ProgOn Then Exit;
  T := MsTick;
  If (What = ProgLast) And (T - ProgTick0 < 200) And ((Total = 0) Or (Done < Total)) Then Exit;
  ProgTick0 := T;
  ProgLast := What;
  S := What;                          { chaines deja en page 850 }
  If Total > 0 Then S := S + ': ' + IStr((Done * 100) Div Total) + '% (' + IStr(Done) + '/' + IStr(Total) + ')'
  Else If Done > 0 Then S := S + ': ' + IStr(Done Div 1024) + ' Kio';
  ErrS(#13 + PadR(S, 70) + #13);
End;

Procedure ProgEnd;
Begin
  If ProgOn And ErrTty And Not Quiet And (ProgLast <> '') Then ErrS(#13 + Spaces(70) + #13);
  ProgLast := '';
End;

{ ==================================================================== }
{ Configuration (systeme, globale, locale, -c)                          }
{ ==================================================================== }

Const
  MaxCfg = 600;
  SrcGlobal = 1;
  SrcLocal = 2;
  SrcCmd = 3;

Var
  CfgN : LongInt;
  CfgK : Array[0..MaxCfg - 1] Of String[100];
  CfgV : Array[0..MaxCfg - 1] Of String;
  CfgSrc : Array[0..MaxCfg - 1] Of Byte;
  CfgCmdN : LongInt;
  CfgCmdK : Array[0..19] Of String[100];
  CfgCmdV : Array[0..19] Of String;
  GlobalCfgPath : String;

{ cle canonique : section et nom en minuscules, sous-section gardee }
Function CfgCanon(Const K : String) : String;
Var A, B, R : LongInt; S : String;
Begin
  A := Pos('.', K);
  B := Length(K);
  While (B > 0) And (K[B] <> '.') Do Dec(B);
  If (A = 0) Or (A = B) Then S := LowStr(K)
  Else S := LowStr(Copy(K, 1, A)) + Copy(K, A + 1, B - A - 1) + LowStr(Copy(K, B, 255));
  R := 0;
  CfgCanon := S;
End;

{ valeur d'une ligne de config (guillemets, \ et commentaires) }
Function CfgParseVal(Const S : String) : String;
Var I, LastKeep : LongInt; R : String; InQ : Boolean; C : Char;
Begin
  R := ''; InQ := False; LastKeep := 0;
  I := 1;
  While (I <= Length(S)) And ((S[I] = ' ') Or (S[I] = #9)) Do Inc(I);
  While I <= Length(S) Do
  Begin
    C := S[I];
    If C = '"' Then
    Begin
      InQ := Not InQ; LastKeep := Length(R);
    End
    Else If (C = '\') And (I < Length(S)) Then
    Begin
      Inc(I);
      Case S[I] Of
        'n' : R := R + #10;
        't' : R := R + #9;
        'b' : R := R + #8;
      Else
        R := R + S[I];
      End;
      LastKeep := Length(R);
    End
    Else If ((C = '#') Or (C = ';')) And Not InQ Then Break
    Else
    Begin
      R := R + C;
      If InQ Or ((C <> ' ') And (C <> #9)) Then LastKeep := Length(R);
    End;
    Inc(I);
  End;
  CfgParseVal := Copy(R, 1, LastKeep);
End;

{ en-tete de section -> prefixe de cle ('remote.origin') }
Function CfgSectKey(Const T : String) : String;
Var S, Sub, R : String; K, E : LongInt;
Begin
  S := Copy(T, 2, 255);
  E := Pos(']', S);
  If E > 0 Then S := Copy(S, 1, E - 1);
  K := Pos('"', S);
  If K > 0 Then
  Begin
    Sub := Copy(S, K + 1, 255);
    E := Length(Sub);
    While (E > 0) And (Sub[E] <> '"') Do Dec(E);
    If E > 0 Then Sub := Copy(Sub, 1, E - 1);
    Sub := ReplaceAll(Sub, '\"', '"');
    Sub := ReplaceAll(Sub, '\\', '\');
    R := LowStr(TrimS(Copy(S, 1, K - 1))) + '.' + Sub;
  End
  Else R := LowStr(TrimS(S));
  CfgSectKey := R;
End;

Procedure CfgAddE(Const K, V : String; Src : LongInt);
Begin
  If CfgN >= MaxCfg Then Exit;
  CfgK[CfgN] := K; CfgV[CfgN] := V; CfgSrc[CfgN] := Src;
  Inc(CfgN);
End;

Procedure CfgLoadFile(Const Path : String; Src : LongInt);
Var B : TBuf; P, K : LongInt; S, Sect, Nm, T : String;
Begin
  BufInit(B);
  If FileLoad(Path, B) Then
  Begin
    P := 0; Sect := '';
    While BufLine(B, P, S) Do
    Begin
      T := TrimS(S);
      If (T = '') Or (T[1] = '#') Or (T[1] = ';') Then Continue;
      If T[1] = '[' Then
      Begin
        Sect := CfgSectKey(T);
        { [section] key = value sur la meme ligne }
        K := Pos(']', T);
        T := TrimS(Copy(T, K + 1, 255));
        If T = '' Then Continue;
      End;
      K := Pos('=', T);
      If K = 0 Then
      Begin
        Nm := LowStr(TrimS(T));
        CfgAddE(Sect + '.' + Nm, 'true', Src);
      End
      Else
      Begin
        Nm := LowStr(TrimS(Copy(T, 1, K - 1)));
        CfgAddE(Sect + '.' + Nm, CfgParseVal(Copy(S, Pos('=', S) + 1, 255)), Src);
      End;
    End;
  End;
  BufFree(B);
End;

Function HomeDir : String;
Var S : String;
Begin
  S := GetEnvS('HOME');
  If S = '' Then S := GetEnvS('USERPROFILE');
  If (S <> '') And (S[Length(S)] = '\') Then Delete(S, Length(S), 1);
  HomeDir := S;
End;

{ fichier de config globale : %HOME%\.gitconfig, sinon C:\.gitconfig (D:
  quand C: est le CD en lecture seule) }
Function GlobalCfg(ForWrite : Boolean) : String;
Var S : String; H : LongInt;
Begin
  S := GetEnvS('GIT_CONFIG_GLOBAL');
  If S = '' Then
  Begin
    S := HomeDir;
    If S <> '' Then S := S + '\.gitconfig'
    Else If FileExist('C:\.gitconfig') Then S := 'C:\.gitconfig'
    Else If FileExist('D:\.gitconfig') Then S := 'D:\.gitconfig'
    Else If ForWrite Then
    Begin
      H := FCreate('C:\.gitconfig');
      If H >= 0 Then
      Begin
        FClose(H); S := 'C:\.gitconfig';
      End
      Else S := 'D:\.gitconfig';
    End
    Else S := 'C:\.gitconfig';
  End;
  GlobalCfg := S;
End;

Procedure CfgReload;
Var I : LongInt;
Begin
  CfgN := 0;
  GlobalCfgPath := GlobalCfg(False);
  CfgLoadFile(GlobalCfgPath, SrcGlobal);
  If HaveRepo Then CfgLoadFile(ComDir + '\config', SrcLocal);
  For I := 0 To CfgCmdN - 1 Do CfgAddE(CfgCmdK[I], CfgCmdV[I], SrcCmd);
End;

Function CfgFind(Const Key : String) : LongInt;
Var I : LongInt; K : String;
Begin
  K := CfgCanon(Key);
  CfgFind := -1;
  For I := CfgN - 1 DownTo 0 Do
    If CfgK[I] = K Then
    Begin
      CfgFind := I; Exit;
    End;
End;

Function CfgS(Const Key, Def : String) : String;
Var I : LongInt; R : String;
Begin
  I := CfgFind(Key);
  If I < 0 Then R := Def Else R := CfgV[I];
  CfgS := R;
End;

Function CfgHas(Const Key : String) : Boolean;
Begin
  CfgHas := CfgFind(Key) >= 0;
End;

Function StrBool(Const S : String; Def : Boolean) : Boolean;
Var L : String;
Begin
  L := LowStr(S);
  If (L = 'true') Or (L = 'yes') Or (L = 'on') Or (L = '1') Then StrBool := True
  Else If (L = 'false') Or (L = 'no') Or (L = 'off') Or (L = '0') Or (L = '') Then StrBool := False
  Else StrBool := Def;
End;

Function CfgB(Const Key : String; Def : Boolean) : Boolean;
Var I : LongInt;
Begin
  I := CfgFind(Key);
  If I < 0 Then CfgB := Def Else CfgB := StrBool(CfgV[I], Def);
End;

Function CfgI(Const Key : String; Def : LongInt) : LongInt;
Var I, V, E : LongInt; S : String; M : LongInt;
Begin
  I := CfgFind(Key);
  If I < 0 Then
  Begin
    CfgI := Def; Exit;
  End;
  S := LowStr(CfgV[I]); M := 1;
  If S <> '' Then
    Case S[Length(S)] Of
      'k' : M := 1024;
      'm' : M := 1048576;
      'g' : M := 1073741824;
    End;
  If M > 1 Then Delete(S, Length(S), 1);
  Val(S, V, E);
  If E <> 0 Then V := Def Else V := V * M;
  CfgI := V;
End;

{ ecriture : Mode 0 remplacer (ou ajouter), 1 ajouter, 2 supprimer, 3
  supprimer toutes, 4 remplacer toutes ; rend le nombre de lignes
  touchees (-1 erreur d'ecriture) }
Function CfgEdit(Const Path, Key, Value : String; Mode : LongInt) : LongInt;
Var B, O : TBuf; P, K, A, Z, Hit, LastHit, N, Line : LongInt; S, T, Cur, W,
    Sect, Sub, Nm, V, NmL : String; InS, Done, Skip : Boolean;
Begin
  CfgEdit := -1;
  W := CfgCanon(Key);
  A := Pos('.', Key);
  Z := Length(Key);
  While (Z > 0) And (Key[Z] <> '.') Do Dec(Z);
  If (A = 0) Or (Z = Length(Key)) Then
  Begin
    ErrorMsg('key does not contain a section: ' + Key);
    CfgEdit := -2; Exit;
  End;
  Sect := Copy(Key, 1, A - 1);
  If Z > A Then Sub := Copy(Key, A + 1, Z - A - 1) Else Sub := '';
  Nm := Copy(Key, Z + 1, 255);
  NmL := LowStr(Nm);
  { valeur ecrite : guillemets si necessaire }
  V := Value;
  If (V <> '') And ((V[1] = ' ') Or (V[Length(V)] = ' ') Or (Pos('#', V) > 0) Or
     (Pos(';', V) > 0) Or (Pos('"', V) > 0) Or (Pos('\', V) > 0)) Then
  Begin
    V := ReplaceAll(V, '\', '\\');
    V := ReplaceAll(V, '"', '\"');
    V := '"' + V + '"';
  End;
  BufInit(B); BufInit(O);
  If FileLoad(Path, B) Then ;
  { derniere ligne correspondante (mode 0) }
  LastHit := -1;
  P := 0; Cur := ''; Line := 0;
  While BufLine(B, P, S) Do
  Begin
    T := TrimS(S);
    If (T <> '') And (T[1] = '[') Then Cur := CfgSectKey(T)
    Else If (T <> '') And (T[1] <> '#') And (T[1] <> ';') Then
    Begin
      K := Pos('=', T);
      If K = 0 Then K := Length(T) + 1;
      If Cur + '.' + LowStr(TrimS(Copy(T, 1, K - 1))) = W Then LastHit := Line;
    End;
    Inc(Line);
  End;
  P := 0; Cur := ''; Done := False; InS := False; Hit := 0; Line := 0;
  While BufLine(B, P, S) Do
  Begin
    T := TrimS(S);
    Skip := False;
    If (T <> '') And (T[1] = '[') Then
    Begin
      If InS And Not Done And ((Mode = 0) Or (Mode = 1) Or (Mode = 4)) And ((LastHit < 0) Or (Mode = 1)) Then
      Begin
        BufStr(O, #9 + Nm + ' = ' + V + #10); Done := True; Inc(Hit);
      End;
      Cur := CfgSectKey(T);
      InS := Copy(W, 1, Length(Cur) + 1) = Cur + '.';
      InS := InS And (Cur + '.' + NmL = W);
    End
    Else If (T <> '') And (T[1] <> '#') And (T[1] <> ';') Then
    Begin
      K := Pos('=', T);
      If K = 0 Then K := Length(T) + 1;
      If Cur + '.' + LowStr(TrimS(Copy(T, 1, K - 1))) = W Then
      Begin
        Case Mode Of
          0 : If Line = LastHit Then
              Begin
                S := #9 + Nm + ' = ' + V; Done := True; Inc(Hit);
              End;
          2 : If Line = LastHit Then
              Begin
                Skip := True; Inc(Hit);
              End;
          3 : Begin
                Skip := True; Inc(Hit);
              End;
          4 : Begin
                If Not Done Then
                Begin
                  S := #9 + Nm + ' = ' + V; Done := True;
                End
                Else Skip := True;
                Inc(Hit);
              End;
        End;
      End;
    End;
    If Not Skip Then BufStr(O, S + #10);
    Inc(Line);
  End;
  If Not Done And ((Mode = 0) Or (Mode = 1) Or (Mode = 4)) Then
  Begin
    If Not InS Then
    Begin
      If (O.N > 0) And (O.P^[O.N - 1] <> 10) Then BufByte(O, 10);
      If Sub = '' Then BufStr(O, '[' + Sect + ']' + #10)
      Else BufStr(O, '[' + Sect + ' "' + ReplaceAll(ReplaceAll(Sub, '\', '\\'), '"', '\"') + '"]' + #10);
    End;
    BufStr(O, #9 + Nm + ' = ' + V + #10);
    Inc(Hit);
  End;
  N := Hit;
  If (Hit > 0) Or (Mode <= 1) Then
  Begin
    MkDirs(ParentOf(Path));
    If Not FileSave(Path, O, 0, O.N) Then N := -1;
  End;
  BufFree(B); BufFree(O);
  CfgEdit := N;
End;

{ supprime ([section "sub"]) ou renomme une section ; vrai si trouvee }
Function CfgSection(Const Path, Old, New : String) : Boolean;
Var B, O : TBuf; P, K : LongInt; S, T, W, Sect, Sub : String; Drop, Found : Boolean;
Begin
  W := Old;
  K := Pos('.', W);
  If K > 0 Then W := LowStr(Copy(W, 1, K)) + Copy(W, K + 1, 255) Else W := LowStr(W);
  BufInit(B); BufInit(O);
  Found := False; Drop := False;
  If FileLoad(Path, B) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do
    Begin
      T := TrimS(S);
      If (T <> '') And (T[1] = '[') Then
      Begin
        Drop := False;
        If CfgSectKey(T) = W Then
        Begin
          Found := True;
          If New = '' Then Drop := True
          Else
          Begin
            K := Pos('.', New);
            If K = 0 Then S := '[' + New + ']'
            Else
            Begin
              Sect := Copy(New, 1, K - 1); Sub := Copy(New, K + 1, 255);
              S := '[' + Sect + ' "' + Sub + '"]';
            End;
          End;
        End;
      End;
      If Not Drop Then BufStr(O, S + #10);
    End;
    If Found Then
      If FileSave(Path, O, 0, O.N) Then ;
  End;
  BufFree(B); BufFree(O);
  CfgSection := Found;
End;

{ config locale du depot }
Function LocalCfg : String;
Begin
  LocalCfg := ComDir + '\config';
End;

Procedure CfgSetLocal(Const Key, Value : String);
Begin
  If CfgEdit(LocalCfg, Key, Value, 0) < 0 Then Die('could not write config file ' + LocalCfg);
  CfgReload;
End;

Procedure CfgUnsetLocal(Const Key : String);
Begin
  If CfgEdit(LocalCfg, Key, '', 3) < -1 Then ;
  CfgReload;
End;

{ ==================================================================== }
{ Depot : recherche de .git                                             }
{ ==================================================================== }

{ lit "gitdir: chemin" d'un fichier .git }
Function ReadGitFile(Const F, Base : String) : String;
Var B : TBuf; S, R : String; I : LongInt;
Begin
  R := '';
  BufInit(B);
  If FileLoad(F, B) Then
  Begin
    S := TrimS(FirstLine(B));
    If Copy(S, 1, 7) = 'gitdir:' Then
    Begin
      S := TrimS(Copy(S, 8, 255));
      For I := 1 To Length(S) Do If S[I] = '/' Then S[I] := '\';
      If (Length(S) >= 2) And (S[2] = ':') Then R := AbsPath(S)
      Else R := AbsPath(Base + '\' + S);
    End;
  End;
  BufFree(B);
  ReadGitFile := R;
End;

Function LooksBare(Const D : String) : Boolean;
Begin
  LooksBare := FileExist(D + '\HEAD') And DirExist(D + '\objects') And DirExist(D + '\refs');
End;

Procedure SetComDir;
Var B : TBuf; S : String; I : LongInt;
Begin
  ComDir := GitDir;
  BufInit(B);
  If FileLoad(GitDir + '\commondir', B) Then
  Begin
    S := TrimS(FirstLine(B));
    For I := 1 To Length(S) Do If S[I] = '/' Then S[I] := '\';
    If (Length(S) >= 2) And (S[2] = ':') Then ComDir := AbsPath(S)
    Else ComDir := AbsPath(GitDir + '\' + S);
  End;
  BufFree(B);
  PacksRead := False;
  PackN := 0;
End;

Procedure ComputePrefix;
Var R : String;
Begin
  Prefix := '';
  If IsBare Or (WorkDir = '') Then Exit;
  R := RepoRel(CwdAbs);
  If (R <> '') And (R <> '?') Then Prefix := R + '/';
End;

Function DiscoverRepo : Boolean;
Var D, S, G : String; K : LongInt;
Begin
  DiscoverRepo := False;
  HaveRepo := False; IsBare := False;
  S := GetEnvS('GIT_DIR');
  If S <> '' Then
  Begin
    GitDir := AbsPath(S);
    S := GetEnvS('GIT_WORK_TREE');
    If S <> '' Then WorkDir := AbsPath(S) Else WorkDir := CwdAbs;
    If Not FileExist(GitDir + '\HEAD') Then Exit;
    SetComDir;
    HaveRepo := True;
    ComputePrefix;
    DiscoverRepo := True;
    Exit;
  End;
  D := CwdAbs;
  Repeat
    If Length(D) = 3 Then G := D + '.git' Else G := D + '\.git';
    If DirExist(G) And FileExist(G + '\HEAD') Then
    Begin
      GitDir := G;
      If Length(D) = 3 Then WorkDir := Copy(D, 1, 2) Else WorkDir := D;
      Break;
    End;
    If FileExist(G) Then
    Begin
      S := ReadGitFile(G, D);
      If (S <> '') And FileExist(S + '\HEAD') Then
      Begin
        GitDir := S;
        If Length(D) = 3 Then WorkDir := Copy(D, 1, 2) Else WorkDir := D;
        Break;
      End;
    End;
    If LooksBare(D) Then
    Begin
      GitDir := D; WorkDir := ''; IsBare := True;
      Break;
    End;
    If Length(D) <= 3 Then Exit;
    K := Length(D);
    While (K > 0) And (D[K] <> '\') Do Dec(K);
    D := Copy(D, 1, K - 1);
    If Length(D) = 2 Then D := D + '\';
  Until False;
  SetComDir;
  HaveRepo := True;
  CfgReload;
  If Not IsBare And CfgB('core.bare', False) And (WorkDir <> '') And
     (UpStr(GitDir) = UpStr(WorkDir + '\.git')) Then ;
  ComputePrefix;
  DiscoverRepo := True;
End;

Procedure NeedRepo;
Begin
  If Not HaveRepo Then
    Die('not a git repository (or any of the parent directories): .git');
End;

Procedure NeedWork;
Begin
  NeedRepo;
  If IsBare Or (WorkDir = '') Then
    Die('this operation must be run in a work tree');
End;

{ ==================================================================== }
{ Dates                                                                 }
{ ==================================================================== }

Const
  DayNm : Array[0..6] Of String[3] = ('Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat');
  MonNm : Array[1..12] Of String[3] = ('Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec');

Procedure UnixToCivil(T : LongInt; Var Y, M, D, H, Mi, S, Wd : LongInt);
Var Z, Era, Doe, Yoe, Doy, Mp, Sec : LongInt;
Begin
  Sec := T Mod 86400;
  Z := T Div 86400;
  If Sec < 0 Then
  Begin
    Inc(Sec, 86400); Dec(Z);
  End;
  Wd := (Z + 4) Mod 7;
  If Wd < 0 Then Inc(Wd, 7);
  Z := Z + 719468;
  If Z >= 0 Then Era := Z Div 146097 Else Era := (Z - 146096) Div 146097;
  Doe := Z - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
  H := Sec Div 3600; Mi := (Sec Div 60) Mod 60; S := Sec Mod 60;
End;

{ +0130 -> minutes }
Function TzMinutes(Const Tz : String) : LongInt;
Var V, E, M : LongInt;
Begin
  TzMinutes := 0;
  If Length(Tz) <> 5 Then Exit;
  Val(Copy(Tz, 2, 4), V, E);
  If E <> 0 Then Exit;
  M := (V Div 100) * 60 + V Mod 100;
  If Tz[1] = '-' Then M := -M;
  TzMinutes := M;
End;

Function TzIso(Const Tz : String) : String;
Begin
  If Length(Tz) <> 5 Then TzIso := '+00:00'
  Else TzIso := Copy(Tz, 1, 3) + ':' + Copy(Tz, 4, 2);
End;

{ formats de date de git : default, rfc, iso, iso-strict, short, raw,
  unix, relative, local }
Function FmtDate(T : LongInt; Const Tz, Fmt : String) : String;
Var Y, M, D, H, Mi, S, Wd, L, Dl : LongInt; R : String;
Begin
  L := T + TzMinutes(Tz) * 60;
  UnixToCivil(L, Y, M, D, H, Mi, S, Wd);
  If (Fmt = 'iso') Or (Fmt = 'iso8601') Then
    R := IStr(Y) + '-' + Pad2(M) + '-' + Pad2(D) + ' ' + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S) + ' ' + Tz
  Else If (Fmt = 'iso-strict') Or (Fmt = 'iso8601-strict') Then
  Begin
    R := IStr(Y) + '-' + Pad2(M) + '-' + Pad2(D) + 'T' + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S);
    If Tz = '+0000' Then R := R + 'Z' Else R := R + TzIso(Tz);
  End
  Else If (Fmt = 'rfc') Or (Fmt = 'rfc2822') Then
    R := DayNm[Wd] + ', ' + IStr(D) + ' ' + MonNm[M] + ' ' + IStr(Y) + ' ' + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S) + ' ' + Tz
  Else If Fmt = 'short' Then R := IStr(Y) + '-' + Pad2(M) + '-' + Pad2(D)
  Else If Fmt = 'raw' Then R := IStr(T) + ' ' + Tz
  Else If Fmt = 'unix' Then R := IStr(T)
  Else If Fmt = 'relative' Then
  Begin
    Dl := NowUnix - T;
    If Dl < 0 Then R := 'in the future'
    Else If Dl < 90 Then R := Plural(Dl, 'second ago', 'seconds ago')
    Else If Dl < 5400 Then R := Plural((Dl + 30) Div 60, 'minute ago', 'minutes ago')
    Else If Dl < 129600 Then R := Plural((Dl + 1800) Div 3600, 'hour ago', 'hours ago')
    Else If Dl < 1209600 Then R := Plural((Dl + 43200) Div 86400, 'day ago', 'days ago')
    Else If Dl < 5184000 Then R := Plural((Dl + 302400) Div 604800, 'week ago', 'weeks ago')
    Else If Dl < 31536000 Then R := Plural((Dl + 1296000) Div 2592000, 'month ago', 'months ago')
    Else R := Plural((Dl + 15768000) Div 31536000, 'year ago', 'years ago');
  End
  Else
  Begin
    R := DayNm[Wd] + ' ' + MonNm[M] + ' ' + IStr(D) + ' ' + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S) + ' ' + IStr(Y);
    If Fmt <> 'local' Then R := R + ' ' + Tz;
  End;
  FmtDate := R;
End;

{ date donnee par l'utilisateur : @unix [tz], unix tz, AAAA-MM-JJ[ HH:MM[:SS]]
  [tz], RFC 2822 ("Sat, 19 Dec 2026 10:00:00 +0000") }
Function ParseDate(S : String; Var T : LongInt; Var Tz : String) : Boolean;
Var K, Y, Mo, D, H, Mi, Se, E, I : LongInt; W : String;
Begin
  ParseDate := False;
  S := TrimS(S);
  Tz := '+0000';
  If S = '' Then Exit;
  If S[1] = '@' Then Delete(S, 1, 1);
  K := Pos(' ', S);
  If (K > 0) And IsDigits(Copy(S, 1, K - 1)) And (Length(Copy(S, 1, K - 1)) > 8) Then
  Begin
    T := StrToIntDef(Copy(S, 1, K - 1), 0);
    W := TrimS(Copy(S, K + 1, 255));
    If (Length(W) = 5) And ((W[1] = '+') Or (W[1] = '-')) Then Tz := W;
    ParseDate := True; Exit;
  End;
  If IsDigits(S) And (Length(S) > 8) Then
  Begin
    T := StrToIntDef(S, 0); ParseDate := True; Exit;
  End;
  { fuseau a la fin }
  K := Length(S);
  While (K > 0) And (S[K] <> ' ') And (S[K] <> '+') And Not ((S[K] = '-') And (K > 10)) Do Dec(K);
  If (K > 0) And (Length(S) - K = 4) And ((S[K] = '+') Or (S[K] = '-')) Then
  Begin
    Tz := Copy(S, K, 5);
    S := TrimS(Copy(S, 1, K - 1));
  End
  Else If EndsWith(S, 'Z') Then Delete(S, Length(S), 1);
  If (K > 0) And (S <> '') And (Copy(S, Length(S) - 5, 1) = ' ') And
     ((S[Length(S) - 4] = '+') Or (S[Length(S) - 4] = '-')) Then
  Begin
    Tz := Copy(S, Length(S) - 4, 5);
    S := TrimS(Copy(S, 1, Length(S) - 5));
  End;
  Y := 0; Mo := 0; D := 0; H := 0; Mi := 0; Se := 0;
  If (Length(S) >= 10) And (S[5] = '-') And (S[8] = '-') Then
  Begin
    Y := StrToIntDef(Copy(S, 1, 4), 0);
    Mo := StrToIntDef(Copy(S, 6, 2), 0);
    D := StrToIntDef(Copy(S, 9, 2), 0);
    If Length(S) >= 16 Then
    Begin
      H := StrToIntDef(Copy(S, 12, 2), 0);
      Mi := StrToIntDef(Copy(S, 15, 2), 0);
      If Length(S) >= 19 Then Se := StrToIntDef(Copy(S, 18, 2), 0);
    End;
  End
  Else
  Begin
    { RFC 2822 : [Jour,] JJ Mois AAAA HH:MM:SS }
    K := Pos(',', S);
    If K > 0 Then S := TrimS(Copy(S, K + 1, 255));
    K := Pos(' ', S);
    If K = 0 Then Exit;
    D := StrToIntDef(Copy(S, 1, K - 1), 0);
    S := TrimS(Copy(S, K + 1, 255));
    W := Copy(S, 1, 3);
    For I := 1 To 12 Do If LowStr(MonNm[I]) = LowStr(W) Then Mo := I;
    K := Pos(' ', S);
    If K = 0 Then Exit;
    S := TrimS(Copy(S, K + 1, 255));
    Y := StrToIntDef(Copy(S, 1, 4), 0);
    S := TrimS(Copy(S, 5, 255));
    If Length(S) >= 5 Then
    Begin
      H := StrToIntDef(Copy(S, 1, 2), 0);
      Mi := StrToIntDef(Copy(S, 4, 2), 0);
      If Length(S) >= 8 Then Se := StrToIntDef(Copy(S, 7, 2), 0);
    End;
  End;
  If (Y < 1970) Or (Mo < 1) Or (Mo > 12) Or (D < 1) Then Exit;
  T := CivilToUnix(Y, Mo, D, H, Mi, Se) - TzMinutes(Tz) * 60;
  E := 0;
  ParseDate := True;
End;

{ ==================================================================== }
{ Identite (auteur, validateur)                                         }
{ ==================================================================== }

{ "Nom <courriel> 1234567890 +0000" -> parties }
Procedure SplitIdent(Const S : String; Var Name, Mail : String; Var T : LongInt; Var Tz : String);
Var A, B : LongInt; R : String;
Begin
  A := Pos('<', S); B := Pos('>', S);
  If (A = 0) Or (B < A) Then
  Begin
    Name := S; Mail := ''; T := 0; Tz := '+0000'; Exit;
  End;
  Name := TrimS(Copy(S, 1, A - 1));
  Mail := Copy(S, A + 1, B - A - 1);
  R := TrimS(Copy(S, B + 1, 255));
  A := Pos(' ', R);
  If A > 0 Then
  Begin
    T := StrToIntDef(Copy(R, 1, A - 1), 0);
    Tz := TrimS(Copy(R, A + 1, 10));
  End
  Else
  Begin
    T := StrToIntDef(R, 0); Tz := '+0000';
  End;
End;

Function IdentDate(Const EnvName : String) : String;
Var S, Tz, R : String; T : LongInt;
Begin
  S := GetEnvS(EnvName);
  If (S <> '') And ParseDate(S, T, Tz) Then R := IStr(T) + ' ' + Tz
  Else R := IStr(NowUnix) + ' +0000';
  IdentDate := R;
End;

Procedure NoIdent;
Begin
  ErrLn('Author identity unknown');
  ErrLn('');
  ErrLn('*** Please tell me who you are.');
  ErrLn('');
  ErrLn('Run');
  ErrLn('');
  ErrLn('  git config --global user.email "you@example.com"');
  ErrLn('  git config --global user.name "Your Name"');
  ErrLn('');
  ErrLn('to set your account''s default identity.');
  ErrLn('Omit --global to set the identity only in this repository.');
  ErrLn('');
  Die('unable to auto-detect email address');
End;

{ identite (sans la date) : Committer = vrai pour le validateur }
Function WhoAmI(Committer : Boolean) : String;
Var N, M : String;
Begin
  If Committer Then
  Begin
    N := GetEnvS('GIT_COMMITTER_NAME'); M := GetEnvS('GIT_COMMITTER_EMAIL');
  End
  Else
  Begin
    N := GetEnvS('GIT_AUTHOR_NAME'); M := GetEnvS('GIT_AUTHOR_EMAIL');
  End;
  If N = '' Then N := CfgS('user.name', '');
  If M = '' Then M := CfgS('user.email', GetEnvS('EMAIL'));
  If (N = '') Or (M = '') Then NoIdent;
  WhoAmI := ToUtf8(N) + ' <' + M + '>';
End;

Function AuthorIdent : String;
Begin
  AuthorIdent := WhoAmI(False) + ' ' + IdentDate('GIT_AUTHOR_DATE');
End;

Function CommitterIdent : String;
Begin
  CommitterIdent := WhoAmI(True) + ' ' + IdentDate('GIT_COMMITTER_DATE');
End;

{ ==================================================================== }
{ Commits, etiquettes, references et journal des references (reflog)   }
{ ==================================================================== }

Type
  TCI = Record
    Tree : TSha;
    Par : Array[0..MaxParents - 1] Of TSha;
    PN : LongInt;
    AName, AMail, CName, CMail : String[120];
    ATz, CTz : String[6];
    ATime, CTime : LongInt;
    Summary : String;
    Enc : String[40];
  End;

{ commit H ; Msg recoit le message (ajoute) }
Function CiRead(Const H : TSha; Var C : TCI; Var Msg : TBuf) : Boolean;
Var D : TBuf; T, P, Q : LongInt; S, N, M, Tz : String; Tm : LongInt;
Begin
  CiRead := False;
  C.PN := 0; C.AName := ''; C.AMail := ''; C.CName := ''; C.CMail := '';
  C.ATz := '+0000'; C.CTz := '+0000'; C.ATime := 0; C.CTime := 0;
  C.Summary := ''; C.Enc := ''; C.Tree := ShaZero;
  BufInit(D);
  If Not ReadObject(H, T, D) Or (T <> OtCommit) Then
  Begin
    BufFree(D); Exit;
  End;
  P := 0;
  While BufLine(D, P, S) Do
  Begin
    If S = '' Then Break;
    If Copy(S, 1, 5) = 'tree ' Then
    Begin
      If ShaParse(Copy(S, 6, 40), C.Tree) Then ;
    End
    Else If Copy(S, 1, 7) = 'parent ' Then
    Begin
      If C.PN < MaxParents Then
        If ShaParse(Copy(S, 8, 40), C.Par[C.PN]) Then Inc(C.PN);
    End
    Else If Copy(S, 1, 7) = 'author ' Then
    Begin
      SplitIdent(Copy(S, 8, 255), N, M, Tm, Tz);
      C.AName := N; C.AMail := M; C.ATime := Tm; C.ATz := Tz;
    End
    Else If Copy(S, 1, 10) = 'committer ' Then
    Begin
      SplitIdent(Copy(S, 11, 255), N, M, Tm, Tz);
      C.CName := N; C.CMail := M; C.CTime := Tm; C.CTz := Tz;
    End
    Else If Copy(S, 1, 9) = 'encoding ' Then C.Enc := Copy(S, 10, 40);
  End;
  Q := P;
  BufAppend(Msg, D, P, D.N - P);
  While BufLine(D, Q, S) Do
    If TrimS(S) <> '' Then
    Begin
      C.Summary := S; Break;
    End;
  BufFree(D);
  CiRead := True;
End;

Function CiHead(Const H : TSha; Var C : TCI) : Boolean;
Var M : TBuf;
Begin
  BufInit(M);
  CiHead := CiRead(H, C, M);
  BufFree(M);
End;

{ type d'un objet (0 : absent) }
Function ObjType(Const H : TSha) : LongInt;
Var T, Sz : LongInt;
Begin
  If ObjInfo(H, T, Sz) Then ObjType := T Else ObjType := 0;
End;

{ etiquette annotee : objet vise et son type }
Function TagTarget(Const H : TSha; Var Tgt : TSha; Var TT : LongInt) : Boolean;
Var D : TBuf; T, P : LongInt; S : String;
Begin
  TagTarget := False;
  BufInit(D);
  If ReadObject(H, T, D) And (T = OtTag) Then
  Begin
    P := 0; TT := 0;
    While BufLine(D, P, S) Do
    Begin
      If S = '' Then Break;
      If Copy(S, 1, 7) = 'object ' Then TagTarget := ShaParse(Copy(S, 8, 40), Tgt)
      Else If Copy(S, 1, 5) = 'type ' Then TT := TypeOfName(Copy(S, 6, 20));
    End;
  End;
  BufFree(D);
End;

{ suit les etiquettes jusqu'a un objet d'un autre type }
Function Peel(Var H : TSha) : LongInt;
Var T, TT, K : LongInt; X : TSha;
Begin
  T := ObjType(H);
  K := 0;
  While (T = OtTag) And (K < 10) Do
  Begin
    If Not TagTarget(H, X, TT) Then Break;
    H := X; T := ObjType(H);
    Inc(K);
  End;
  Peel := T;
End;

{ commit ou etiquette -> commit ; faux sinon }
Function ToCommit(Var H : TSha) : Boolean;
Begin
  ToCommit := Peel(H) = OtCommit;
End;

Function ToTree(Var H : TSha) : Boolean;
Var C : TCI; T : LongInt;
Begin
  T := Peel(H);
  If T = OtCommit Then
  Begin
    If CiHead(H, C) Then
    Begin
      H := C.Tree; T := OtTree;
    End;
  End;
  ToTree := T = OtTree;
End;

{ ---- fichiers : ajout en fin ---- }

Function FAppendStr(Const Path, S : String) : Boolean;
Var H, Act, NP, W : LongInt; B : Array[0..299] Of Byte;
Begin
  FAppendStr := False;
  H := 0; Act := 0;
  { ouvrir s'il existe, sinon creer ; ecriture }
  If DosOpen(FZa(Path), LongInt(@H), LongInt(@Act), 0, 0, $11, $41, 0) <> 0 Then Exit;
  NP := 0;
  Dummy0 := DosSetFilePtr(H, 0, 2, LongInt(@NP));
  PutZA(LongInt(@B), S);
  W := 0;
  FAppendStr := DosWrite(H, LongInt(@B), Length(S), LongInt(@W)) = 0;
  Dummy0 := DosClose(H);
End;

{ ---- references ---- }

Function RefExists(Const Name : String) : Boolean;
Var H : TSha;
Begin
  RefExists := RefRead(Name, H);
End;

{ cible d'une reference symbolique ('' : pas symbolique) }
Function SymRef(Const Name : String) : String;
Var B : TBuf; S, R : String;
Begin
  R := '';
  BufInit(B);
  If FileLoad(GitPath(Name), B) Then
  Begin
    S := TrimS(FirstLine(B));
    If Copy(S, 1, 5) = 'ref: ' Then R := TrimS(Copy(S, 6, 255));
  End;
  BufFree(B);
  SymRef := R;
End;

Function ShouldLog(Const Ref : String) : Boolean;
Begin
  ShouldLog := FileExist(GitPath('logs/' + Ref)) Or
    (CfgB('core.logallrefupdates', Not IsBare) And ((Ref = 'HEAD') Or
     StartsWith(Ref, 'refs/heads/') Or StartsWith(Ref, 'refs/remotes/') Or
     StartsWith(Ref, 'refs/notes/'))) Or (Ref = 'refs/stash');
End;

{ identite du journal : jamais fatale (comme git) }
Function LogIdent : String;
Var N, M, R : String;
Begin
  N := GetEnvS('GIT_COMMITTER_NAME'); M := GetEnvS('GIT_COMMITTER_EMAIL');
  If N = '' Then N := CfgS('user.name', '');
  If M = '' Then M := CfgS('user.email', GetEnvS('EMAIL'));
  If N = '' Then N := GetEnvS('USERNAME');
  If N = '' Then N := 'unknown';
  If M = '' Then M := LowStr(N) + '@os2-zero';
  R := ToUtf8(N) + ' <' + M + '> ' + IdentDate('GIT_COMMITTER_DATE');
  LogIdent := R;
End;

Procedure LogRef(Const Ref : String; Const Old, New : TSha; Const Msg : String);
Var P, M : String; K : LongInt;
Begin
  If Not ShouldLog(Ref) Then Exit;
  P := GitPath('logs/' + Ref);
  MkDirs(ParentOf(P));
  M := Msg;
  K := Pos(#10, M);
  If K > 0 Then M := Copy(M, 1, K - 1);
  If FAppendStr(P, ShaHex(Old) + ' ' + ShaHex(New) + ' ' + LogIdent + #9 + M + #10) Then ;
End;

{ met a jour une reference (HEAD : la branche courante) avec le journal }
Function UpdateRef(Const Ref : String; Const New : TSha; Const Msg : String) : Boolean;
Var Old : TSha; Tgt : String;
Begin
  If Not RefRead(Ref, Old) Then Old := ShaZero;
  If Ref = 'HEAD' Then
  Begin
    Tgt := HeadRef;
    If Tgt <> '' Then
    Begin
      UpdateRef := RefWrite(Tgt, New);
      LogRef(Tgt, Old, New, Msg);
    End
    Else UpdateRef := RefWrite('HEAD', New);
    LogRef('HEAD', Old, New, Msg);
  End
  Else
  Begin
    UpdateRef := RefWrite(Ref, New);
    LogRef(Ref, Old, New, Msg);
    If HeadRef = Ref Then LogRef('HEAD', Old, New, Msg);
  End;
End;

Procedure DeleteRef(Const Ref : String);
Begin
  RefDelete(Ref);
  FileDel(GitPath('logs/' + Ref));
  RmEmptyDirs('');
End;

{ HEAD -> reference symbolique, avec le journal de HEAD }
Procedure SetHeadLog(Const Ref, Msg : String);
Var Old, New : TSha;
Begin
  If Not RefRead('HEAD', Old) Then Old := ShaZero;
  SetHead(Ref);
  If Not RefRead('HEAD', New) Then New := ShaZero;
  If Not ShaIsZero(New) Then LogRef('HEAD', Old, New, Msg);
End;

{ HEAD detachee sur H }
Procedure DetachHead(Const H : TSha; Const Msg : String);
Var Old : TSha;
Begin
  If Not RefRead('HEAD', Old) Then Old := ShaZero;
  If FileSaveStr(GitPath('HEAD'), ShaHex(H) + #10) Then ;
  LogRef('HEAD', Old, H, Msg);
End;

Function HeadSha1(Var H : TSha) : Boolean;
Begin
  HeadSha1 := RefRead('HEAD', H);
End;

{ nom court d'une reference }
Function ShortRef(Const R : String) : String;
Var S : String;
Begin
  S := R;
  If StartsWith(S, 'refs/heads/') Then Delete(S, 1, 11)
  Else If StartsWith(S, 'refs/tags/') Then Delete(S, 1, 10)
  Else If StartsWith(S, 'refs/remotes/') Then Delete(S, 1, 13)
  Else If StartsWith(S, 'refs/') Then Delete(S, 1, 5);
  ShortRef := S;
End;

{ ---- journal des references ---- }

Const
  MaxRl = 2000;

Type
  TRlE = Record
    Old, New : TSha;
    Who : String[160];
    Msg : String;
  End;
  TRlArr = Array[0..MaxRl - 1] Of TRlE;

Var
  Rl : ^TRlArr;
  RlN : LongInt;

{ charge le journal de Ref, le plus recent en premier }
Procedure RlLoad(Const Ref : String);
Var B : TBuf; P, K, I : LongInt; S : String; T : TRlE;
Begin
  If Rl = Nil Then GetMem(Rl, SizeOf(TRlArr));
  RlN := 0;
  BufInit(B);
  If FileLoad(GitPath('logs/' + Ref), B) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do
    Begin
      If Length(S) < 83 Then Continue;
      If RlN >= MaxRl Then
      Begin
        Move(Rl^[1], Rl^[0], (MaxRl - 1) * SizeOf(TRlE));
        Dec(RlN);
      End;
      If Not ShaParse(Copy(S, 1, 40), Rl^[RlN].Old) Then Continue;
      If Not ShaParse(Copy(S, 42, 40), Rl^[RlN].New) Then Continue;
      K := Pos(#9, S);
      If K > 0 Then
      Begin
        Rl^[RlN].Who := Copy(S, 83, K - 83);
        Rl^[RlN].Msg := Copy(S, K + 1, 255);
      End
      Else
      Begin
        Rl^[RlN].Who := Copy(S, 83, 160); Rl^[RlN].Msg := '';
      End;
      Inc(RlN);
    End;
  End;
  BufFree(B);
  { ordre inverse }
  For I := 0 To RlN Div 2 - 1 Do
  Begin
    T := Rl^[I]; Rl^[I] := Rl^[RlN - 1 - I]; Rl^[RlN - 1 - I] := T;
  End;
End;

Procedure RlSave(Const Ref : String);
Var B : TBuf; I : LongInt;
Begin
  BufInit(B);
  For I := RlN - 1 DownTo 0 Do
    BufStr(B, ShaHex(Rl^[I].Old) + ' ' + ShaHex(Rl^[I].New) + ' ' + Rl^[I].Who + #9 + Rl^[I].Msg + #10);
  If RlN = 0 Then FileDel(GitPath('logs/' + Ref))
  Else If FileSave(GitPath('logs/' + Ref), B, 0, B.N) Then ;
  BufFree(B);
End;

{ ==================================================================== }
{ Noms d'objets (rev-parse)                                             }
{ ==================================================================== }

Var
  RevErr : String;
  RevPath : String;                    { rev:chemin -> chemin }
  RevRef : String;                     { reference complete trouvee }

{ objets dont l'empreinte commence par Pfx (hexadecimal) ; rend le nombre
  trouve (au plus 2) et le premier dans H }
Function FindPrefix(Const Pfx : String; Var H : TSha) : LongInt;
Var Cnt, K, I, Lo, Hi, B0, N, J : LongInt; SR : TFind; D, Nm, P, Hx : String; Ok, Eq : Boolean;
    X : TSha;
Begin
  Cnt := 0;
  P := LowStr(Pfx);
  If Length(P) < 4 Then
  Begin
    FindPrefix := 0; Exit;
  End;
  D := ComDir + '\objects\' + Copy(P, 1, 2) + '\';
  Ok := FindFirstF(D + '*.*', SR);
  While Ok Do
  Begin
    Nm := LowStr(FindName(SR));
    If (Length(Nm) = 38) And (Copy(Copy(P, 1, 2) + Nm, 1, Length(P)) = P) Then
      If ShaParse(Copy(P, 1, 2) + Nm, X) Then
        If (Cnt = 0) Or Not ShaEq(X, H) Then
        Begin
          If Cnt = 0 Then H := X;
          Inc(Cnt);
        End;
    Ok := FindNextF(SR);
  End;
  FindCloseF(SR);
  If Not PacksRead Then PacksScan;
  B0 := HexVal(P[1]) * 16 + HexVal(P[2]);
  For K := 0 To PackN - 1 Do
  Begin
    If Not PackLoad(K) Then Continue;
    If B0 = 0 Then Lo := 0 Else Lo := BE32(Packs[K].Idx, 8 + (B0 - 1) * 4);
    Hi := BE32(Packs[K].Idx, 8 + B0 * 4);
    For I := Lo To Hi - 1 Do
    Begin
      N := 8 + 1024 + I * 20;
      Hx := '';
      For J := 0 To (Length(P) + 1) Div 2 - 1 Do Hx := Hx + HexB(Packs[K].Idx.P^[N + J]);
      Eq := Copy(Hx, 1, Length(P)) = P;
      If Eq Then
      Begin
        ShaFrom(Packs[K].Idx, N, X);
        If (Cnt = 0) Or Not ShaEq(X, H) Then
        Begin
          If Cnt = 0 Then H := X;
          Inc(Cnt);
        End;
      End;
    End;
  End;
  FindPrefix := Cnt;
End;

{ nom de reference -> reference complete (regles de git) }
Function DwimRef(Const Name : String; Var Full : String; Var H : TSha) : Boolean;
Var C : Array[0..5] Of String; I : LongInt;
Begin
  DwimRef := False;
  If Name = '' Then Exit;
  If (Name = 'HEAD') Or (Name = 'ORIG_HEAD') Or (Name = 'FETCH_HEAD') Or
     (Name = 'MERGE_HEAD') Or (Name = 'CHERRY_PICK_HEAD') Or (Name = 'REVERT_HEAD') Or
     (Name = 'REBASE_HEAD') Or (Name = 'BISECT_HEAD') Or (Name = 'AUTO_MERGE') Then
  Begin
    Full := Name;
    DwimRef := RefRead(Name, H);
    Exit;
  End;
  C[0] := Name; C[1] := 'refs/' + Name; C[2] := 'refs/tags/' + Name;
  C[3] := 'refs/heads/' + Name; C[4] := 'refs/remotes/' + Name;
  C[5] := 'refs/remotes/' + Name + '/HEAD';
  For I := 0 To 5 Do
  Begin
    If (I = 0) And Not StartsWith(Name, 'refs/') Then Continue;
    If RefRead(C[I], H) Then
    Begin
      Full := C[I]; DwimRef := True; Exit;
    End;
  End;
End;

{ amont d'une branche (branch.<b>.remote et .merge) : refs/remotes/o/b }
Function UpstreamOf(Const Branch : String) : String;
Var R, M, S : String;
Begin
  S := '';
  R := CfgS('branch.' + Branch + '.remote', '');
  M := CfgS('branch.' + Branch + '.merge', '');
  If (R <> '') And (M <> '') Then
  Begin
    If R = '.' Then S := M
    Else If StartsWith(M, 'refs/heads/') Then S := 'refs/remotes/' + R + '/' + Copy(M, 12, 255)
    Else S := 'refs/remotes/' + R + '/' + M;
  End;
  UpstreamOf := S;
End;

{ N-ieme branche precedente (@(-N)) d'apres le journal de HEAD }
Function PrevBranch(N : LongInt) : String;
Var I, K : LongInt; S, R : String;
Begin
  R := '';
  RlLoad('HEAD');
  For I := 0 To RlN - 1 Do
    If StartsWith(Rl^[I].Msg, 'checkout: moving from ') Then
    Begin
      Dec(N);
      If N = 0 Then
      Begin
        S := Copy(Rl^[I].Msg, 23, 255);
        K := Pos(' to ', S);
        If K > 0 Then R := Copy(S, 1, K - 1);
        Break;
      End;
    End;
  PrevBranch := R;
End;

Function RevParse(Spec : String; Var H : TSha) : Boolean; Forward;

{ objet du chemin P dans l'arbre T ; Mode recoit son mode }
Function TreeLookup(Const T : TSha; P : String; Var H : TSha; Var Mode : LongInt) : Boolean;
Var D : TBuf; Ty, Pp, Q, M : LongInt; Nm, Part, Md : String; S, Cur : TSha; Found : Boolean;
Begin
  TreeLookup := False;
  Cur := T;
  Mode := $4000;
  While (P <> '') And (P[Length(P)] = '/') Do Delete(P, Length(P), 1);
  If P = '' Then
  Begin
    H := T; TreeLookup := True; Exit;
  End;
  BufInit(D);
  While P <> '' Do
  Begin
    Q := Pos('/', P);
    If Q = 0 Then
    Begin
      Part := P; P := '';
    End
    Else
    Begin
      Part := Copy(P, 1, Q - 1); Delete(P, 1, Q);
    End;
    If Not ReadObject(Cur, Ty, D) Or (Ty <> OtTree) Then
    Begin
      BufFree(D); Exit;
    End;
    Pp := 0; Found := False;
    While Pp < D.N Do
    Begin
      Q := Pp;
      While (Q < D.N) And (D.P^[Q] <> 32) Do Inc(Q);
      Md := BufStrAt(D, Pp, Q - Pp);
      Pp := Q + 1; Q := Pp;
      While (Q < D.N) And (D.P^[Q] <> 0) Do Inc(Q);
      Nm := BufStrAt(D, Pp, Q - Pp);
      ShaFrom(D, Q + 1, S);
      Pp := Q + 21;
      If Nm = Part Then
      Begin
        M := OctVal(Md);
        Cur := S; Mode := M; Found := True; Break;
      End;
    End;
    If Not Found Then
    Begin
      BufFree(D); Exit;
    End;
  End;
  BufFree(D);
  H := Cur;
  TreeLookup := True;
End;

Function IdxLookup(Const P : String; Stage : LongInt; Var H : TSha) : Boolean; Forward;

{ nom d objet : rev, rev~N, rev^N, rev^(type), rev@(N), rev:chemin ; Base : nom de reference
  complete ('' si inconnue) }
Function RevParse(Spec : String; Var H : TSha) : Boolean;
Var K, I, N, M, Cnt : LongInt; Base, Path, Op, Full, Br, S : String; C : TCI;
    X : TSha; Ok : Boolean; Stage : LongInt;
Begin
  RevParse := False;
  RevErr := ''; RevPath := ''; RevRef := '';
  If Spec = '' Then Exit;
  { :chemin (index) et rev:chemin }
  If Spec[1] = ':' Then
  Begin
    Path := Copy(Spec, 2, 255); Stage := 0;
    If (Length(Path) >= 2) And (Path[1] >= '0') And (Path[1] <= '3') And (Path[2] = ':') Then
    Begin
      Stage := Ord(Path[1]) - 48; Delete(Path, 1, 2);
    End;
    If StartsWith(Path, './') Then Path := Prefix + Copy(Path, 3, 255);
    RevPath := Path;
    Ok := IdxLookup(Path, Stage, H);
    RevParse := Ok;
    If Not Ok Then RevErr := 'path ''' + Path + ''' does not exist (neither on disk nor in the index)';
    Exit;
  End;
  K := Pos(':', Spec);
  If (K > 1) And (Pos('@{', Spec) = 0) Or ((K > 1) And (K > Pos('}', Spec))) Then
  Begin
    Path := Copy(Spec, K + 1, 255);
    If StartsWith(Path, './') Then Path := Prefix + Copy(Path, 3, 255);
    If Not RevParse(Copy(Spec, 1, K - 1), X) Then Exit;
    If Not ToTree(X) Then
    Begin
      RevErr := 'not a tree object'; Exit;
    End;
    RevPath := Path;
    If Not TreeLookup(X, Path, H, M) Then
    Begin
      RevErr := 'path ''' + Path + ''' does not exist in ''' + Copy(Spec, 1, K - 1) + '''';
      Exit;
    End;
    RevParse := True; Exit;
  End;
  { nom de base : jusqu'au premier ~ ^ ou @( }
  I := 1;
  While I <= Length(Spec) Do
  Begin
    If (Spec[I] = '~') Or (Spec[I] = '^') Then Break;
    If (Spec[I] = '@') And (I < Length(Spec)) And (Spec[I + 1] = '{') Then Break;
    Inc(I);
  End;
  Base := Copy(Spec, 1, I - 1);
  Delete(Spec, 1, I - 1);
  Full := '';
  If (Base = '') Or (Base = '@') Then
  Begin
    If (Base = '') And StartsWith(Spec, '@{-') Then
    Begin
      K := Pos('}', Spec);
      N := StrToIntDef(Copy(Spec, 4, K - 4), 0);
      Br := PrevBranch(N);
      If Br = '' Then
      Begin
        RevErr := 'no previous branch'; Exit;
      End;
      Delete(Spec, 1, K);
      If Not DwimRef(Br, Full, H) Then
      Begin
        If Not ShaParse(Br, H) Then Exit;
      End;
    End
    Else
    Begin
      If Not DwimRef('HEAD', Full, H) Then
      Begin
        RevErr := 'ambiguous argument ''HEAD'': unknown revision or path not in the working tree.';
        Exit;
      End;
      { @(N) : journal de la branche courante }
      If (Base = '') And StartsWith(Spec, '@{') And (HeadRef <> '') Then Full := HeadRef;
      Base := 'HEAD';
    End;
  End
  Else If (Length(Base) = 40) And IsHex(Base) Then
  Begin
    If Not ShaParse(Base, H) Then Exit;
    If ObjType(H) = 0 Then
    Begin
      RevErr := 'ambiguous argument ''' + Base + ''': unknown revision or path not in the working tree.';
      Exit;
    End;
  End
  Else If Not DwimRef(Base, Full, H) Then
  Begin
    Cnt := 0;
    If IsHex(Base) And (Length(Base) >= 4) Then Cnt := FindPrefix(Base, H);
    If Cnt = 0 Then
    Begin
      RevErr := 'ambiguous argument ''' + Base + ''': unknown revision or path not in the working tree.';
      Exit;
    End;
    If Cnt > 1 Then
    Begin
      RevErr := 'short object ID ' + Base + ' is ambiguous'; Exit;
    End;
  End;
  RevRef := Full;
  { suffixes }
  While Spec <> '' Do
  Begin
    If StartsWith(Spec, '@{') Then
    Begin
      K := Pos('}', Spec);
      If K = 0 Then Exit;
      Op := Copy(Spec, 3, K - 3);
      Delete(Spec, 1, K);
      If (Op = 'u') Or (Op = 'upstream') Or (Op = 'push') Then
      Begin
        If Full = 'HEAD' Then Br := HeadBranch
        Else Br := ShortRef(Full);
        S := UpstreamOf(Br);
        If S = '' Then
        Begin
          RevErr := 'no upstream configured for branch ''' + Br + ''''; Exit;
        End;
        If Not RefRead(S, H) Then
        Begin
          RevErr := 'upstream branch ''' + S + ''' not stored as a remote-tracking branch';
          Exit;
        End;
        Full := S;
      End
      Else If IsDigits(Op) Then
      Begin
        N := StrToIntDef(Op, 0);
        If Full = '' Then
        Begin
          RevErr := 'reflog not available'; Exit;
        End;
        RlLoad(Full);
        If N = 0 Then
        Begin
          If RlN > 0 Then H := Rl^[0].New;
        End
        Else If N >= RlN Then
        Begin
          If (N = RlN) And (RlN > 0) And Not ShaIsZero(Rl^[RlN - 1].Old) Then H := Rl^[RlN - 1].Old
          Else
          Begin
            RevErr := 'log for ''' + ShortRef(Full) + ''' only has ' + IStr(RlN) + ' entries';
            Exit;
          End;
        End
        Else H := Rl^[N].New;
      End
      Else
      Begin
        RevErr := 'unsupported @{' + Op + '}'; Exit;
      End;
    End
    Else If Spec[1] = '~' Then
    Begin
      Delete(Spec, 1, 1);
      K := 1;
      While (K <= Length(Spec)) And (Spec[K] >= '0') And (Spec[K] <= '9') Do Inc(K);
      If K = 1 Then N := 1 Else N := StrToIntDef(Copy(Spec, 1, K - 1), 1);
      Delete(Spec, 1, K - 1);
      If Not ToCommit(H) Then Exit;
      For I := 1 To N Do
      Begin
        If Not CiHead(H, C) Or (C.PN = 0) Then
        Begin
          RevErr := 'ambiguous argument: unknown revision'; Exit;
        End;
        H := C.Par[0];
      End;
      Full := '';
    End
    Else If Spec[1] = '^' Then
    Begin
      Delete(Spec, 1, 1);
      If (Spec <> '') And (Spec[1] = '{') Then
      Begin
        K := Pos('}', Spec);
        Op := Copy(Spec, 2, K - 2);
        Delete(Spec, 1, K);
        If Op = '' Then
        Begin
          If Peel(H) = 0 Then Exit;
        End
        Else If Op = 'commit' Then
        Begin
          If Not ToCommit(H) Then Exit;
        End
        Else If Op = 'tree' Then
        Begin
          If Not ToTree(H) Then Exit;
        End
        Else If Op = 'tag' Then
        Begin
          If ObjType(H) <> OtTag Then Exit;
        End
        Else If Op = 'blob' Then
        Begin
          If Peel(H) <> OtBlob Then Exit;
        End
        Else If Op = 'object' Then
        Begin
          If ObjType(H) = 0 Then Exit;
        End
        Else Exit;
      End
      Else
      Begin
        K := 1;
        While (K <= Length(Spec)) And (Spec[K] >= '0') And (Spec[K] <= '9') Do Inc(K);
        If K = 1 Then N := 1 Else N := StrToIntDef(Copy(Spec, 1, K - 1), 1);
        Delete(Spec, 1, K - 1);
        If Not ToCommit(H) Then Exit;
        If N > 0 Then
        Begin
          If Not CiHead(H, C) Or (C.PN < N) Then
          Begin
            RevErr := 'ambiguous argument: unknown revision'; Exit;
          End;
          H := C.Par[N - 1];
        End;
      End;
      Full := '';
    End
    Else Exit;
  End;
  Ok := True;
  RevParse := Ok;
End;

{ rev-parse ou erreur fatale }
Procedure RevOrDie(Const Spec : String; Var H : TSha);
Begin
  If Not RevParse(Spec, H) Then
  Begin
    If RevErr = '' Then RevErr := 'ambiguous argument ''' + Spec + ''': unknown revision or path not in the working tree.';
    ErrLn('fatal: ' + RevErr);
    If Pos('ambiguous argument', RevErr) > 0 Then
    Begin
      ErrLn('Use ''--'' to separate paths from revisions, like this:');
      ErrLn('''git <command> [<revision>...] -- [<file>...]''');
    End;
    Quit(128);
  End;
End;

Procedure CommitOrDie(Const Spec : String; Var H : TSha);
Begin
  RevOrDie(Spec, H);
  If Not ToCommit(H) Then Die('''' + Spec + ''' is not a commit');
End;

{ ==================================================================== }
{ Index (.git/index) avec les etages de conflit                         }
{ ==================================================================== }

Var
  Idx : TFlat;                         { entrees triees (chemin, etage) ; Flag = etage }
  IdxLoaded, IdxDirty : Boolean;

{ compare (chemin, etage) }
Function IdxCmp(Var A, B : TFlatE) : LongInt;
Begin
  If A.Path < B.Path Then IdxCmp := -1
  Else If A.Path > B.Path Then IdxCmp := 1
  Else If A.Flag < B.Flag Then IdxCmp := -1
  Else If A.Flag > B.Flag Then IdxCmp := 1
  Else IdxCmp := 0;
End;

Procedure IdxSortR(L, R : LongInt);
Var I, J : LongInt; P, T : TFlatE;
Begin
  I := L; J := R;
  P := Idx.E^[(L + R) Div 2];
  Repeat
    While IdxCmp(Idx.E^[I], P) < 0 Do Inc(I);
    While IdxCmp(Idx.E^[J], P) > 0 Do Dec(J);
    If I <= J Then
    Begin
      T := Idx.E^[I]; Idx.E^[I] := Idx.E^[J]; Idx.E^[J] := T;
      Inc(I); Dec(J);
    End;
  Until I > J;
  If L < J Then IdxSortR(L, J);
  If I < R Then IdxSortR(I, R);
End;

Procedure IdxSort;
Begin
  If Idx.N > 1 Then IdxSortR(0, Idx.N - 1);
End;

Procedure IdxLoad;
Var B : TBuf; N, I, O, L, K, Ver, Fl, NL : LongInt;
Begin
  If IdxLoaded Then Exit;
  IdxLoaded := True; IdxDirty := False;
  Idx.N := 0;
  BufInit(B);
  If Not FileLoad(GitPath('index'), B) Then
  Begin
    BufFree(B); Exit;
  End;
  If (B.N < 32) Or (BufStrAt(B, 0, 4) <> 'DIRC') Then
  Begin
    BufFree(B); Die('index file corrupt');
  End;
  Ver := BE32(B, 4);
  If (Ver < 2) Or (Ver > 3) Then
  Begin
    BufFree(B); Die('index file version ' + IStr(Ver) + ' is not supported (use git update-index --index-version 2)');
  End;
  N := BE32(B, 8);
  O := 12;
  For I := 0 To N - 1 Do
  Begin
    If O + 62 > B.N Then Break;
    Fl := (B.P^[O + 60] Shl 8) Or B.P^[O + 61];
    NL := Fl And $FFF;
    If (Ver = 3) And ((Fl And $4000) <> 0) Then L := 64 Else L := 62;
    If NL = $FFF Then
    Begin
      NL := 0;
      While (O + L + NL < B.N) And (B.P^[O + L + NL] <> 0) Do Inc(NL);
    End;
    K := FlatAdd(Idx, BufStrAt(B, O + L, NL));
    Idx.E^[K].MTime := BE32(B, O + 8);
    Idx.E^[K].Mode := BE32(B, O + 24);
    Idx.E^[K].Size := BE32(B, O + 36);
    ShaFrom(B, O + 40, Idx.E^[K].Sha);
    Idx.E^[K].Flag := (Fl Shr 12) And 3;
    L := L + NL;
    O := O + ((L + 8) Div 8) * 8;
  End;
  BufFree(B);
  IdxSort;
End;

{ heure DOS (format de FileStat) de maintenant }
Function NowDos : LongInt;
Var Dt : Array[0..11] Of Byte; Y : LongInt;
Begin
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy0 := DosGetDateTime(LongInt(@Dt));
  Y := (Dt[6] Or (Dt[7] Shl 8)) - 1980;
  NowDos := (((Y Shl 9) Or (Dt[5] Shl 5) Or Dt[4]) Shl 16) Or
    ((Dt[0] Shl 11) Or (Dt[1] Shl 5) Or (Dt[2] Div 2));
End;

Procedure IdxSave;
Var B : TBuf; I, J, L, Now, Mt : LongInt; C : TSha1; H : TSha;
Begin
  If Not IdxLoaded Then Exit;
  Now := NowDos;
  BufInit(B);
  BufStr(B, 'DIRC');
  PutBE32(B, 2);
  PutBE32(B, Idx.N);
  For I := 0 To Idx.N - 1 Do
  Begin
    Mt := Idx.E^[I].MTime;
    { fichier modifie dans la meme seconde : a reverifier (racy git) }
    If (Mt <> 0) And (Mt >= Now - 1) And (Mt <= Now + 4) Then Mt := 0;
    PutBE32(B, Mt); PutBE32(B, 0);
    PutBE32(B, Mt); PutBE32(B, 0);
    PutBE32(B, 0); PutBE32(B, 0);
    PutBE32(B, Idx.E^[I].Mode);
    PutBE32(B, 0); PutBE32(B, 0);
    PutBE32(B, Idx.E^[I].Size);
    BufMem(B, Idx.E^[I].Sha, 20);
    L := MinL(Length(Idx.E^[I].Path), $FFF) Or ((Idx.E^[I].Flag And 3) Shl 12);
    BufByte(B, L Shr 8); BufByte(B, L And 255);
    BufStr(B, Idx.E^[I].Path);
    L := 62 + Length(Idx.E^[I].Path);
    For J := 1 To ((L + 8) Div 8) * 8 - L Do BufByte(B, 0);
  End;
  Sha1Init(C);
  Sha1Mem(C, B, 0, B.N);
  Sha1Final(C, H);
  BufMem(B, H, 20);
  If Not FileSave(GitPath('index'), B, 0, B.N) Then
    Die('unable to write new index file');
  BufFree(B);
  IdxDirty := False;
End;

{ premiere entree du chemin P (tous etages), ou la position d'insertion
  (negative : -(pos) - 1) }
Function IdxPos(Const P : String) : LongInt;
Var Lo, Hi, M : LongInt;
Begin
  Lo := 0; Hi := Idx.N;
  While Lo < Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If Idx.E^[M].Path < P Then Lo := M + 1 Else Hi := M;
  End;
  If (Lo < Idx.N) And (Idx.E^[Lo].Path = P) Then IdxPos := Lo
  Else IdxPos := -Lo - 1;
End;

{ entree d'etage 0 du chemin P (-1 : absent ou en conflit) }
Function IdxFind(Const P : String) : LongInt;
Var K : LongInt;
Begin
  K := IdxPos(P);
  If (K >= 0) And (Idx.E^[K].Flag <> 0) Then K := -1;
  If K < 0 Then K := -1;
  IdxFind := K;
End;

Function IdxHas(Const P : String) : Boolean;
Begin
  IdxHas := IdxPos(P) >= 0;
End;

Function IdxConflicted(Const P : String) : Boolean;
Var K : LongInt;
Begin
  K := IdxPos(P);
  IdxConflicted := (K >= 0) And (Idx.E^[K].Flag <> 0);
End;

Function IdxAnyConflict : Boolean;
Var I : LongInt;
Begin
  IdxAnyConflict := False;
  For I := 0 To Idx.N - 1 Do
    If Idx.E^[I].Flag <> 0 Then
    Begin
      IdxAnyConflict := True; Exit;
    End;
End;

Function IdxLookup(Const P : String; Stage : LongInt; Var H : TSha) : Boolean;
Var K : LongInt;
Begin
  IdxLookup := False;
  IdxLoad;
  K := IdxPos(P);
  If K < 0 Then Exit;
  While (K < Idx.N) And (Idx.E^[K].Path = P) Do
  Begin
    If Idx.E^[K].Flag = Stage Then
    Begin
      H := Idx.E^[K].Sha; IdxLookup := True; Exit;
    End;
    Inc(K);
  End;
End;

Procedure IdxRemove(Const P : String);
Var K, E : LongInt;
Begin
  K := IdxPos(P);
  If K < 0 Then Exit;
  E := K;
  While (E < Idx.N) And (Idx.E^[E].Path = P) Do Inc(E);
  If E < Idx.N Then Move(Idx.E^[E], Idx.E^[K], (Idx.N - E) * SizeOf(TFlatE));
  Idx.N := Idx.N - (E - K);
  IdxDirty := True;
End;

{ insere une entree (chemin, etage) a sa place }
Function IdxInsert(Const P : String; Stage : LongInt) : LongInt;
Var K, J : LongInt;
Begin
  K := IdxPos(P);
  If K < 0 Then K := -K - 1
  Else
    While (K < Idx.N) And (Idx.E^[K].Path = P) And (Idx.E^[K].Flag < Stage) Do Inc(K);
  J := FlatAdd(Idx, P);
  If K < J Then
  Begin
    Move(Idx.E^[K], Idx.E^[K + 1], (J - K) * SizeOf(TFlatE));
    FillChar(Idx.E^[K], SizeOf(TFlatE), 0);
    Idx.E^[K].Path := P;
  End;
  Idx.E^[K].Flag := Stage;
  Idx.E^[K].Mode := $81A4;
  IdxDirty := True;
  IdxInsert := K;
End;

{ etage 0 : contenu H (conflits resolus) }
Procedure IdxSet(Const P : String; Const H : TSha; Mode, Size, MTime : LongInt);
Var K : LongInt;
Begin
  K := IdxPos(P);
  If (K >= 0) And ((Idx.E^[K].Flag <> 0) Or ((K + 1 < Idx.N) And (Idx.E^[K + 1].Path = P))) Then
  Begin
    IdxRemove(P); K := -1;
  End;
  If K < 0 Then K := IdxInsert(P, 0);
  Idx.E^[K].Sha := H; Idx.E^[K].Mode := Mode;
  Idx.E^[K].Size := Size; Idx.E^[K].MTime := MTime;
  IdxDirty := True;
End;

Procedure IdxSetStage(Const P : String; Stage : LongInt; Const H : TSha; Mode : LongInt);
Var K : LongInt;
Begin
  K := IdxInsert(P, Stage);
  Idx.E^[K].Sha := H; Idx.E^[K].Mode := Mode;
  Idx.E^[K].Size := 0; Idx.E^[K].MTime := 0;
End;

{ un fichier suivi est sous le dossier D (sans / final) }
Function IdxTrackedUnder(Const D : String) : Boolean;
Var K : LongInt;
Begin
  K := IdxPos(D + '/');
  If K < 0 Then K := -K - 1;
  IdxTrackedUnder := (K < Idx.N) And (Copy(Idx.E^[K].Path, 1, Length(D) + 1) = D + '/');
End;

{ index (etage 0) -> liste plate }
Procedure IdxToFlat(Var F : TFlat);
Var I, K : LongInt;
Begin
  F.N := 0;
  For I := 0 To Idx.N - 1 Do
    If Idx.E^[I].Flag = 0 Then
    Begin
      K := FlatAdd(F, Idx.E^[I].Path);
      F.E^[K] := Idx.E^[I];
    End;
End;

{ index = liste plate (arbre) ; stat des fichiers du dossier de travail
  quand le contenu correspond }
Procedure IdxFromFlat(Var F : TFlat; KeepStat : Boolean);
Var I, K, J : LongInt; Old : TFlat;
Begin
  FlatInit(Old);
  If KeepStat Then IdxToFlat(Old);
  Idx.N := 0;
  For I := 0 To F.N - 1 Do
  Begin
    K := FlatAdd(Idx, F.E^[I].Path);
    Idx.E^[K] := F.E^[I];
    Idx.E^[K].Flag := 0; Idx.E^[K].Size := 0; Idx.E^[K].MTime := 0;
    If KeepStat Then
    Begin
      J := FlatFind(Old, F.E^[I].Path);
      If (J >= 0) And ShaEq(Old.E^[J].Sha, F.E^[I].Sha) Then
      Begin
        Idx.E^[K].Size := Old.E^[J].Size; Idx.E^[K].MTime := Old.E^[J].MTime;
      End;
    End;
  End;
  FlatFree(Old);
  IdxSort;
  IdxLoaded := True; IdxDirty := True;
End;

{ arbre de l'index (etage 0) ; faux s'il reste des conflits }
Function IdxWriteTree(Var H : TSha) : Boolean;
Var F : TFlat;
Begin
  IdxWriteTree := False;
  IdxLoad;
  If IdxAnyConflict Then Exit;
  FlatInit(F);
  IdxToFlat(F);
  IdxWriteTree := TreeFromFlat(F, H);
  FlatFree(F);
End;

{ ==================================================================== }
{ Dossier de travail : fichiers, empreintes                             }
{ ==================================================================== }

{ stat d'un fichier de travail }
Function WorkStat(Const Rel : String; Var Sz, Tm : LongInt) : Boolean;
Begin
  WorkStat := FileStat(WorkPath(Rel), Sz, Tm);
End;

Function WorkExists(Const Rel : String) : Boolean;
Begin
  WorkExists := FAttr(WorkPath(Rel)) >= 0;
End;

{ HEAD d'un sous-module (dossier P du dossier de travail) }
Function SubHead(Const P : String; Var H : TSha) : Boolean;
Var D, G, R : String; B : TBuf; S : String; K, I : LongInt;
Begin
  SubHead := False;
  D := WorkPath(P);
  G := D + '\.git';
  If FileExist(G) Then G := ReadGitFile(G, D)
  Else If Not DirExist(G) Then Exit;
  If G = '' Then Exit;
  BufInit(B);
  R := 'HEAD';
  For K := 1 To 5 Do
  Begin
    If FileLoad(G + '\' + OsPath(R), B) Then
    Begin
      S := TrimS(FirstLine(B));
      If Copy(S, 1, 5) = 'ref: ' Then
      Begin
        R := TrimS(Copy(S, 6, 255)); Continue;
      End;
      SubHead := ShaParse(S, H);
      Break;
    End
    Else
    Begin
      { packed-refs du sous-module }
      If FileLoad(G + '\packed-refs', B) Then
      Begin
        I := 0;
        While BufLine(B, I, S) Do
          If (Length(S) > 41) And (Copy(S, 42, 255) = R) Then
          Begin
            SubHead := ShaParse(S, H); Break;
          End;
      End;
      Break;
    End;
  End;
  BufFree(B);
End;

{ empreinte du fichier de travail (via le cache de l'index si la date et
  la taille correspondent) ; K : entree d'index ou -1 }
Function WorkSha(Const Rel : String; K : LongInt; Var H : TSha) : Boolean;
Var Sz, Tm : LongInt;
Begin
  WorkSha := False;
  If (K >= 0) And (Idx.E^[K].Mode = $E000) Then
  Begin
    WorkSha := SubHead(Rel, H); Exit;
  End;
  If Not WorkStat(Rel, Sz, Tm) Then Exit;
  If (K >= 0) And (Idx.E^[K].MTime <> 0) And (Idx.E^[K].MTime = Tm) And (Idx.E^[K].Size = Sz) Then
  Begin
    H := Idx.E^[K].Sha; WorkSha := True; Exit;
  End;
  If Not BlobOfFile(Rel, H) Then Exit;
  If (K >= 0) And ShaEq(H, Idx.E^[K].Sha) Then
  Begin
    Idx.E^[K].MTime := Tm; Idx.E^[K].Size := Sz; IdxDirty := True;
  End;
  WorkSha := True;
End;

{ le fichier de travail differe de l'index }
Function WorkDirty(Const Rel : String) : Boolean;
Var K : LongInt; H : TSha;
Begin
  K := IdxFind(Rel);
  If K < 0 Then
  Begin
    WorkDirty := WorkExists(Rel); Exit;
  End;
  If Not WorkSha(Rel, K, H) Then WorkDirty := True
  Else WorkDirty := Not ShaEq(H, Idx.E^[K].Sha);
End;

{ ajoute le fichier de travail a la base d'objets et a l'index }
Function AddFile(Const Rel : String) : Boolean;
Var H : TSha; Sz, Tm, K, Md : LongInt;
Begin
  AddFile := False;
  If DirExist(WorkPath(Rel)) Then
  Begin
    { sous-module (depot imbrique) }
    If SubHead(Rel, H) Then
    Begin
      IdxSet(Rel, H, $E000, 0, 0); AddFile := True;
    End;
    Exit;
  End;
  If Not WorkStat(Rel, Sz, Tm) Then Exit;
  K := IdxFind(Rel);
  If (K >= 0) And (Idx.E^[K].MTime <> 0) And (Idx.E^[K].MTime = Tm) And (Idx.E^[K].Size = Sz) Then
  Begin
    AddFile := True; Exit;
  End;
  If Not StoreFile(Rel, H) Then Exit;
  Md := $81A4;
  If (K >= 0) Then Md := Idx.E^[K].Mode
  Else
  Begin
    K := IdxPos(Rel);
    If K >= 0 Then Md := Idx.E^[K].Mode;
  End;
  If (Md <> $81ED) And (Md <> $A000) Then Md := $81A4;
  IdxSet(Rel, H, Md, Sz, Tm);
  AddFile := True;
End;

{ ecrit le fichier de travail et met a jour l'index (etage 0) }
Function CheckoutFile(Const Rel : String; Const H : TSha; Mode : LongInt) : Boolean;
Var Sz, Tm : LongInt;
Begin
  CheckoutFile := False;
  If Mode = $E000 Then
  Begin
    MkDirs(WorkPath(Rel));
    IdxSet(Rel, H, Mode, 0, 0);
    CheckoutFile := True; Exit;
  End;
  If DirExist(WorkPath(Rel)) Then Dummy0 := DosDeleteDir(FZa(WorkPath(Rel)));
  If Not WriteWorkFile(Rel, H, Mode) Then Exit;
  If WorkStat(Rel, Sz, Tm) Then IdxSet(Rel, H, Mode, Sz, Tm)
  Else IdxSet(Rel, H, Mode, 0, 0);
  CheckoutFile := True;
End;

Procedure RemoveWorkFile(Const Rel : String);
Begin
  FileDel(WorkPath(Rel));
  RmEmptyDirs(Rel);
End;

{ ==================================================================== }
{ Chemins (pathspec)                                                    }
{ ==================================================================== }

Const
  MaxPs = 100;

Var
  PsN : LongInt;
  PSp : Array[0..MaxPs - 1] Of String;
  PsUsed : Array[0..MaxPs - 1] Of Boolean;
  PsOrig : Array[0..MaxPs - 1] Of String;

Procedure PsAdd(Const A : String);
Var R : String;
Begin
  If PsN >= MaxPs Then Exit;
  If A = ':/' Then R := ''
  Else If StartsWith(A, ':/') Then R := Copy(A, 3, 255)
  Else
  Begin
    R := RepoRel(A);
    If R = '?' Then Die('''' + A + ''' is outside repository at ''' + WorkDir + '''');
  End;
  While (R <> '') And (R[Length(R)] = '/') Do Delete(R, Length(R), 1);
  PSp[PsN] := R; PsOrig[PsN] := A; PsUsed[PsN] := False;
  Inc(PsN);
End;

{ le chemin P correspond a la liste (vide : tout) }
Function PsMatch(Const P : String) : Boolean;
Var I : LongInt; Ok : Boolean;
Begin
  If PsN = 0 Then
  Begin
    PsMatch := True; Exit;
  End;
  Ok := False;
  For I := 0 To PsN - 1 Do
    If (PSp[I] = '') Or (P = PSp[I]) Or (Copy(P, 1, Length(PSp[I]) + 1) = PSp[I] + '/') Or
       (HasWild(PSp[I]) And Wild(PSp[I], P)) Then
    Begin
      Ok := True; PsUsed[I] := True;
    End;
  PsMatch := Ok;
End;

{ ==================================================================== }
{ Parcours du dossier de travail                                        }
{ ==================================================================== }

Var
  WorkL : TFlat;                       { fichiers : Flag 0 suivi, 1 non suivi, 2 ignore ; Mode 1 : dossier }
  ScanIgnored, ScanAllUntracked : Boolean;

Procedure LoadIgnores;
Var S : String;
Begin
  IgnN := 0;
  S := CfgS('core.excludesfile', '');
  If S <> '' Then
  Begin
    If StartsWith(S, '~/') Then S := HomeDir + '\' + Copy(S, 3, 255);
    IgnLoad(OsPath(S), '');
  End;
  IgnLoad(GitPath('info/exclude'), '');
  IgnLoad(WorkDir + '\.gitignore', '');
End;

Procedure ScanTree(Const Rel : String; Ign : Boolean);
Var P, D, Nm : String; K, J : LongInt; I, Tr : Boolean; L : TFlat;
Begin
  If Rel = '' Then D := WorkDir Else D := WorkPath(Rel);
  If (Rel <> '') And Not Ign Then IgnLoad(D + '\.gitignore', Rel + '/');
  FlatInit(L);
  DirList(D, L, True);
  For J := 0 To L.N - 1 Do
  Begin
    Nm := FsName(L.E^[J].Path);
    If Rel = '' Then P := Nm Else P := Rel + '/' + Nm;
    If L.E^[J].Mode <> 0 Then
    Begin
      K := IdxPos(P);
      If (K >= 0) And (Idx.E^[K].Mode = $E000) Then Continue;
      Tr := IdxTrackedUnder(P);
      I := Ign Or Ignored(P, True);
      If Not Tr And (FAttr(D + '\' + L.E^[J].Path + '\.git') >= 0) Then
      Begin
        { depot imbrique : dossier non suivi }
        If Not I Or ScanIgnored Then
        Begin
          K := FlatAdd(WorkL, P + '/');
          WorkL.E^[K].Mode := 1;
          If I Then WorkL.E^[K].Flag := 2 Else WorkL.E^[K].Flag := 1;
        End;
        Continue;
      End;
      If I And Not Tr And Not ScanIgnored Then Continue;
      ScanTree(P, I);
    End
    Else
    Begin
      Tr := IdxHas(P);
      I := Not Tr And (Ign Or Ignored(P, False));
      If Tr Or Not I Or ScanIgnored Then
      Begin
        K := FlatAdd(WorkL, P);
        WorkL.E^[K].Size := L.E^[J].Size;
        WorkL.E^[K].MTime := L.E^[J].MTime;
        WorkL.E^[K].Mode := 0;
        If Tr Then WorkL.E^[K].Flag := 0
        Else If I Then WorkL.E^[K].Flag := 2
        Else WorkL.E^[K].Flag := 1;
      End;
    End;
  End;
  FlatFree(L);
End;

Procedure ScanWork;
Begin
  WorkL.N := 0;
  LoadIgnores;
  ScanTree('', False);
  FlatSort(WorkL);
End;

{ ==================================================================== }
{ Etat (status) : HEAD / index / dossier de travail                     }
{ ==================================================================== }

Var
  HeadT : TFlat;                       { arbre de HEAD }
  StStaged, StUnstaged, StUntracked, StIgnored, StUnmerged : TFlat;
  HaveHead : Boolean;
  HeadH : TSha;

Procedure LoadHeadTree;
Begin
  HaveHead := RefRead('HEAD', HeadH);
  If Not HaveHead Then
  Begin
    HeadH := ShaZero; HeadT.N := 0;
  End
  Else If Not CommitFlat(HeadH, HeadT) Then Die('unable to read tree of HEAD');
End;

Procedure StAdd(Var F : TFlat; Const P : String; Code : Char; Const Old, New : TSha; OMode, NMode : LongInt);
Var K : LongInt;
Begin
  K := FlatAdd(F, P);
  F.E^[K].Flag := Ord(Code);
  F.E^[K].Old := Old; F.E^[K].Sha := New;
  F.E^[K].Size := OMode; F.E^[K].Mode := NMode;
End;

{ code de conflit d'apres les etages presents (bits 1, 2, 4) }
Function UnmergedCode(Bits : LongInt) : String;
Begin
  Case Bits Of
    7 : UnmergedCode := 'UU';
    6 : UnmergedCode := 'AA';
    3 : UnmergedCode := 'UD';
    5 : UnmergedCode := 'DU';
    1 : UnmergedCode := 'DD';
    2 : UnmergedCode := 'AU';
    4 : UnmergedCode := 'UA';
  Else
    UnmergedCode := 'UU';
  End;
End;

{ calcule l'etat ; Untracked : 0 non, 1 oui }
Procedure StatusCompute(Untracked : LongInt);
Var I, K, J, Bits : LongInt; H : TSha; P : String; Used : TFlat; Done : Boolean;
Begin
  LoadHeadTree;
  IdxLoad;
  StStaged.N := 0; StUnstaged.N := 0; StUntracked.N := 0; StIgnored.N := 0; StUnmerged.N := 0;
  { HEAD -> index }
  For I := 0 To Idx.N - 1 Do
  Begin
    P := Idx.E^[I].Path;
    If Not PsMatch(P) Then Continue;
    If Idx.E^[I].Flag <> 0 Then
    Begin
      If (I > 0) And (Idx.E^[I - 1].Path = P) Then Continue;
      Bits := 0; J := I;
      While (J < Idx.N) And (Idx.E^[J].Path = P) Do
      Begin
        If Idx.E^[J].Flag > 0 Then Bits := Bits Or (1 Shl (Idx.E^[J].Flag - 1));
        Inc(J);
      End;
      K := FlatAdd(StUnmerged, P);
      StUnmerged.E^[K].Flag := Bits;
      Continue;
    End;
    K := FlatFind(HeadT, P);
    If K < 0 Then StAdd(StStaged, P, 'A', ShaZero, Idx.E^[I].Sha, 0, Idx.E^[I].Mode)
    Else If Not ShaEq(HeadT.E^[K].Sha, Idx.E^[I].Sha) Or (HeadT.E^[K].Mode <> Idx.E^[I].Mode) Then
    Begin
      If (HeadT.E^[K].Mode And $F000) <> (Idx.E^[I].Mode And $F000) Then
        StAdd(StStaged, P, 'T', HeadT.E^[K].Sha, Idx.E^[I].Sha, HeadT.E^[K].Mode, Idx.E^[I].Mode)
      Else
        StAdd(StStaged, P, 'M', HeadT.E^[K].Sha, Idx.E^[I].Sha, HeadT.E^[K].Mode, Idx.E^[I].Mode);
    End;
  End;
  For I := 0 To HeadT.N - 1 Do
    If PsMatch(HeadT.E^[I].Path) And Not IdxHas(HeadT.E^[I].Path) Then
      StAdd(StStaged, HeadT.E^[I].Path, 'D', HeadT.E^[I].Sha, ShaZero, HeadT.E^[I].Mode, 0);
  { renommages exacts (supprime + ajoute avec le meme contenu) }
  FlatInit(Used);
  For I := 0 To StStaged.N - 1 Do
    If Chr(StStaged.E^[I].Flag) = 'A' Then
      For J := 0 To StStaged.N - 1 Do
        If (Chr(StStaged.E^[J].Flag) = 'D') And ShaEq(StStaged.E^[J].Old, StStaged.E^[I].Sha) Then
        Begin
          StStaged.E^[I].Flag := Ord('R');
          StStaged.E^[I].Path := StStaged.E^[I].Path + #1 + StStaged.E^[J].Path;
          StStaged.E^[I].Old := StStaged.E^[J].Old;
          StStaged.E^[I].Size := StStaged.E^[J].Size;
          StStaged.E^[J].Flag := 0;
          Break;
        End;
  K := 0;
  For I := 0 To StStaged.N - 1 Do
    If StStaged.E^[I].Flag <> 0 Then
    Begin
      StStaged.E^[K] := StStaged.E^[I]; Inc(K);
    End;
  StStaged.N := K;
  FlatSort(StStaged);
  FlatFree(Used);
  { index -> dossier de travail }
  ScanIgnored := Untracked = 2;
  ScanWork;
  For I := 0 To Idx.N - 1 Do
  Begin
    If Idx.E^[I].Flag <> 0 Then Continue;
    P := Idx.E^[I].Path;
    If Not PsMatch(P) Then Continue;
    K := FlatFind(WorkL, P);
    If (K < 0) And (Idx.E^[I].Mode = $E000) Then
    Begin
      If Not DirExist(WorkPath(P)) Then
        StAdd(StUnstaged, P, 'D', Idx.E^[I].Sha, ShaZero, Idx.E^[I].Mode, 0)
      Else If SubHead(P, H) And Not ShaEq(H, Idx.E^[I].Sha) Then
        StAdd(StUnstaged, P, 'M', Idx.E^[I].Sha, H, Idx.E^[I].Mode, Idx.E^[I].Mode);
      Continue;
    End;
    If K < 0 Then
    Begin
      StAdd(StUnstaged, P, 'D', Idx.E^[I].Sha, ShaZero, Idx.E^[I].Mode, 0);
      Continue;
    End;
    Done := False;
    If (Idx.E^[I].MTime <> 0) And (Idx.E^[I].MTime = WorkL.E^[K].MTime) And
       (Idx.E^[I].Size = WorkL.E^[K].Size) Then Done := True;
    If Not Done Then
    Begin
      If BlobOfFile(P, H) Then
      Begin
        If ShaEq(H, Idx.E^[I].Sha) Then
        Begin
          Idx.E^[I].MTime := WorkL.E^[K].MTime; Idx.E^[I].Size := WorkL.E^[K].Size;
          IdxDirty := True;
        End
        Else StAdd(StUnstaged, P, 'M', Idx.E^[I].Sha, H, Idx.E^[I].Mode, Idx.E^[I].Mode);
      End;
    End;
  End;
  For I := 0 To WorkL.N - 1 Do
  Begin
    If WorkL.E^[I].Flag = 0 Then Continue;
    If Not PsMatch(WorkL.E^[I].Path) Then Continue;
    If IdxHas(WorkL.E^[I].Path) Then Continue;
    If WorkL.E^[I].Flag = 1 Then
    Begin
      K := FlatAdd(StUntracked, WorkL.E^[I].Path);
      StUntracked.E^[K].Size := WorkL.E^[I].Size;
    End
    Else
    Begin
      K := FlatAdd(StIgnored, WorkL.E^[I].Path);
    End;
  End;
End;

{ non suivis regroupes par dossier (comme git status) : dossier/ quand
  rien n'y est suivi }
Procedure CollapseUntracked(Var F : TFlat);
Var I, K, J : LongInt; P, D, Last : String; O : TFlat;
Begin
  FlatInit(O);
  Last := '';
  For I := 0 To F.N - 1 Do
  Begin
    P := F.E^[I].Path;
    D := '';
    K := 1;
    While K <= Length(P) Do
    Begin
      If P[K] = '/' Then
      Begin
        If Not IdxTrackedUnder(Copy(P, 1, K - 1)) Then
        Begin
          D := Copy(P, 1, K); Break;
        End;
      End;
      Inc(K);
    End;
    If D = '' Then D := P;
    If D <> Last Then
    Begin
      J := FlatAdd(O, D);
      O.E^[J] := F.E^[I];
      O.E^[J].Path := D;
      Last := D;
    End;
  End;
  FlatCopy(F, O);
  FlatFree(O);
End;

{ ==================================================================== }
{ Differences : file de paires (comme diffcore de git)                  }
{ ==================================================================== }

{ une paire : Path (nouveau chemin, "nouveau#1ancien" pour un
  renommage), Old/Sha (empreintes), Size/Mode (ancien/nouveau mode),
  Flag = code (A M D R T) + DfWork si le nouveau contenu est le fichier
  de travail }
Const
  DfWork = 256;

Var
  DQ : TFlat;
  DiffCtx : LongInt;                   { lignes de contexte (-U) }
  DiffNoPrefix : Boolean;
  DiffSrcP, DiffDstP : String;         { a/ et b/ }
  DiffFuncCtx : Boolean;
  DiffIgnoreBlank : Boolean;

Function DpNew(Var E : TFlatE) : String;
Var K : LongInt;
Begin
  K := Pos(#1, E.Path);
  If K > 0 Then DpNew := Copy(E.Path, 1, K - 1) Else DpNew := E.Path;
End;

Function DpOld(Var E : TFlatE) : String;
Var K : LongInt;
Begin
  K := Pos(#1, E.Path);
  If K > 0 Then DpOld := Copy(E.Path, K + 1, 255) Else DpOld := E.Path;
End;

Function DpCode(Var E : TFlatE) : Char;
Begin
  DpCode := Chr(E.Flag And 255);
End;

Procedure DqAdd(Const P : String; Code : Char; Const Old, New : TSha; OMode, NMode : LongInt; Work : Boolean);
Var K : LongInt;
Begin
  If Not PsMatch(P) Then Exit;
  K := FlatAdd(DQ, P);
  DQ.E^[K].Flag := Ord(Code);
  If Work Then DQ.E^[K].Flag := DQ.E^[K].Flag Or DfWork;
  DQ.E^[K].Old := Old; DQ.E^[K].Sha := New;
  DQ.E^[K].Size := OMode; DQ.E^[K].Mode := NMode;
End;

{ renommages exacts : D + A de meme contenu -> R }
Procedure DqRenames;
Var I, J, K : LongInt;
Begin
  For I := 0 To DQ.N - 1 Do
    If (DQ.E^[I].Flag = Ord('A')) Then
      For J := 0 To DQ.N - 1 Do
        If (DQ.E^[J].Flag = Ord('D')) And ShaEq(DQ.E^[J].Old, DQ.E^[I].Sha) And Not ShaIsZero(DQ.E^[I].Sha) Then
        Begin
          DQ.E^[I].Flag := Ord('R');
          DQ.E^[I].Path := DQ.E^[I].Path + #1 + DQ.E^[J].Path;
          DQ.E^[I].Old := DQ.E^[J].Old;
          DQ.E^[I].Size := DQ.E^[J].Size;
          DQ.E^[J].Flag := 0;
          Break;
        End;
  K := 0;
  For I := 0 To DQ.N - 1 Do
    If DQ.E^[I].Flag <> 0 Then
    Begin
      DQ.E^[K] := DQ.E^[I]; Inc(K);
    End;
  DQ.N := K;
  FlatSort(DQ);
End;

{ deux listes plates triees }
Procedure DqTrees(Var A, B : TFlat);
Var I, J : LongInt;
Begin
  I := 0; J := 0;
  While (I < A.N) Or (J < B.N) Do
  Begin
    If (J >= B.N) Or ((I < A.N) And (A.E^[I].Path < B.E^[J].Path)) Then
    Begin
      DqAdd(A.E^[I].Path, 'D', A.E^[I].Sha, ShaZero, A.E^[I].Mode, 0, False);
      Inc(I);
    End
    Else If (I >= A.N) Or (B.E^[J].Path < A.E^[I].Path) Then
    Begin
      DqAdd(B.E^[J].Path, 'A', ShaZero, B.E^[J].Sha, 0, B.E^[J].Mode, False);
      Inc(J);
    End
    Else
    Begin
      If Not ShaEq(A.E^[I].Sha, B.E^[J].Sha) Or (A.E^[I].Mode <> B.E^[J].Mode) Then
      Begin
        If (A.E^[I].Mode And $F000) <> (B.E^[J].Mode And $F000) Then
          DqAdd(A.E^[I].Path, 'T', A.E^[I].Sha, B.E^[J].Sha, A.E^[I].Mode, B.E^[J].Mode, False)
        Else
          DqAdd(A.E^[I].Path, 'M', A.E^[I].Sha, B.E^[J].Sha, A.E^[I].Mode, B.E^[J].Mode, False);
      End;
      Inc(I); Inc(J);
    End;
  End;
End;

{ arbre A -> dossier de travail (index pour les chemins suivis) ;
  ViaIdx : seuls les fichiers de l'index (git diff HEAD) }
Procedure DqTreeWork(Var A : TFlat);
Var I, K : LongInt; W : TFlat; H : TSha;
Begin
  IdxLoad;
  FlatInit(W);
  For I := 0 To Idx.N - 1 Do
  Begin
    If (I > 0) And (Idx.E^[I - 1].Path = Idx.E^[I].Path) Then Continue;
    If Not WorkExists(Idx.E^[I].Path) Then Continue;
    K := FlatAdd(W, Idx.E^[I].Path);
    W.E^[K].Mode := Idx.E^[I].Mode;
    If Not WorkSha(Idx.E^[I].Path, IdxFind(Idx.E^[I].Path), H) Then H := ShaZero;
    W.E^[K].Sha := H;
  End;
  DqTrees(A, W);
  For I := 0 To DQ.N - 1 Do
    If DpCode(DQ.E^[I]) <> 'D' Then DQ.E^[I].Flag := DQ.E^[I].Flag Or DfWork;
  FlatFree(W);
End;

{ index -> dossier de travail (git diff) }
Procedure DqIndexWork;
Var I, J, K : LongInt; H : TSha; P : String;
Begin
  IdxLoad;
  I := 0;
  While I < Idx.N Do
  Begin
    P := Idx.E^[I].Path;
    If Idx.E^[I].Flag <> 0 Then
    Begin
      { chemin en conflit : "Unmerged path" }
      J := I;
      While (J < Idx.N) And (Idx.E^[J].Path = P) Do Inc(J);
      If PsMatch(P) Then
      Begin
        K := FlatAdd(DQ, P);
        DQ.E^[K].Flag := Ord('U');
      End;
      I := J; Continue;
    End;
    If PsMatch(P) Then
    Begin
      If Not WorkExists(P) Then
        DqAdd(P, 'D', Idx.E^[I].Sha, ShaZero, Idx.E^[I].Mode, 0, False)
      Else If WorkSha(P, I, H) And Not ShaEq(H, Idx.E^[I].Sha) Then
        DqAdd(P, 'M', Idx.E^[I].Sha, H, Idx.E^[I].Mode, Idx.E^[I].Mode, True);
    End;
    Inc(I);
  End;
End;

{ arbre -> index (git diff --cached) }
Procedure DqTreeIndex(Var A : TFlat);
Var F : TFlat;
Begin
  IdxLoad;
  FlatInit(F);
  IdxToFlat(F);
  DqTrees(A, F);
  FlatFree(F);
End;

{ ==================================================================== }
{ Sortie des differences                                                }
{ ==================================================================== }

Function ModeStr(M : LongInt) : String;
Var S : String;
Begin
  S := OctStr(M);
  While Length(S) < 6 Do S := '0' + S;
  ModeStr := S;
End;

{ contenu d'un cote : objet, fichier de travail ou vide }
Function SideLoad(Const H : TSha; Work : Boolean; Const P : String; Var B : TBuf) : Boolean;
Var T : LongInt;
Begin
  B.N := 0;
  SideLoad := True;
  If Work Then SideLoad := FileLoad(WorkPath(P), B)
  Else If Not ShaIsZero(H) Then SideLoad := ReadObject(H, T, B);
End;

{ prepare DfA, DfB et le diff de la paire E ; faux si binaire }
Function DpPrepare(Var E : TFlatE) : Boolean;
Var Code : Char;
Begin
  Code := DpCode(E);
  DfA.N := 0; DfB.N := 0;
  If (Code <> 'A') And (E.Size <> $E000) Then
    If SideLoad(E.Old, False, DpOld(E), DfA) Then ;
  If (Code <> 'D') And (E.Mode <> $E000) Then
    If SideLoad(E.Sha, (E.Flag And DfWork) <> 0, DpNew(E), DfB) Then ;
  If (E.Size = $E000) And (Code <> 'A') Then BufStr(DfA, 'Subproject commit ' + ShaHex(E.Old) + #10);
  If (E.Mode = $E000) And (Code <> 'D') Then BufStr(DfB, 'Subproject commit ' + ShaHex(E.Sha) + #10);
  DiffBuild;
  DpPrepare := Not DfBin;
End;

{ ligne I d'un cote (sans fin de ligne) }
Procedure OutDfLine(Var B : TBuf; Var L : TLines; I : LongInt);
Var A, N : LongInt;
Begin
  A := L.St^[I];
  N := L.St^[I + 1] - A;
  If (N > 0) And (B.P^[A + N - 1] = 10) Then Dec(N);
  If OutTty And Not CapOn And (N > 0) And (B.P^[A + N - 1] = 13) Then Dec(N);
  OutMem(B, A, N);
End;

Function NoEol(Var B : TBuf) : Boolean;
Begin
  NoEol := (B.N > 0) And (B.P^[B.N - 1] <> 10);
End;

{ contexte de fonction pour l'en-tete d'un bloc (ligne qui commence par
  une lettre, _ ou $) }
Function FuncCtx(Line : LongInt) : String;
Var I, A, N : LongInt; C : Byte; R : String;
Begin
  R := '';
  I := Line - 1;
  While I >= 0 Do
  Begin
    A := DfLA.St^[I];
    N := DfLA.St^[I + 1] - A;
    If N > 0 Then
    Begin
      C := DfA.P^[A];
      If ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Or (C = 95) Or (C = 36) Then
      Begin
        While (N > 0) And ((DfA.P^[A + N - 1] = 10) Or (DfA.P^[A + N - 1] = 13) Or
              (DfA.P^[A + N - 1] = 32) Or (DfA.P^[A + N - 1] = 9)) Do Dec(N);
        If N > 80 Then N := 80;
        R := BufStrAt(DfA, A, N);
        Break;
      End;
    End;
    Dec(I);
  End;
  FuncCtx := R;
End;

{ blocs du diff deja calcule (DiffBuild, DfCtxN lignes de contexte) }
Procedure OutHunks;
Var I, J, K, H, CA, CB : LongInt; Op : Byte; Hd, F : String;
Begin
  I := 0;
  While I < DfN Do
  Begin
    If Df^[I].K <> DkHunk Then
    Begin
      Inc(I); Continue;
    End;
    H := I;
    J := I + 1;
    While (J < DfN) And (Df^[J].K <> DkHunk) Do Inc(J);
    CA := Df^[H].CA; CB := Df^[H].CB;
    If CA = 0 Then Hd := '@@ -' + IStr(Df^[H].LA) Else Hd := '@@ -' + IStr(Df^[H].LA + 1);
    If CA <> 1 Then Hd := Hd + ',' + IStr(CA);
    If CB = 0 Then Hd := Hd + ' +' + IStr(Df^[H].LB) Else Hd := Hd + ' +' + IStr(Df^[H].LB + 1);
    If CB <> 1 Then Hd := Hd + ',' + IStr(CB);
    Hd := Hd + ' @@';
    F := FuncCtx(Df^[H].LA);
    If F <> '' Then OutLn(Clr(CCyan, Hd) + ' ' + U(F)) Else OutLn(Clr(CCyan, Hd));
    For K := H + 1 To J - 1 Do
    Begin
      Op := Df^[K].K;
      If Op = DkCtx Then
      Begin
        OutS(' ');
        OutDfLine(DfA, DfLA, Df^[K].LA);
        OutCh(#10);
        If (Df^[K].LA = DfLA.N - 1) And NoEol(DfA) Then OutLn('\ No newline at end of file');
      End
      Else If Op = DkDel Then
      Begin
        OutS(CS(CRed) + '-');
        OutDfLine(DfA, DfLA, Df^[K].LA);
        OutS(CS(CReset)); OutCh(#10);
        If (Df^[K].LA = DfLA.N - 1) And NoEol(DfA) Then OutLn('\ No newline at end of file');
      End
      Else
      Begin
        OutS(CS(CGreen) + '+');
        OutDfLine(DfB, DfLB, Df^[K].LB);
        OutS(CS(CReset)); OutCh(#10);
        If (Df^[K].LB = DfLB.N - 1) And NoEol(DfB) Then OutLn('\ No newline at end of file');
      End;
    End;
    I := J;
  End;
End;

Procedure OutMeta(Const S : String);
Begin
  OutLn(Clr(CBold, S));
End;

{ empreinte d'un cote (fichier de travail : calculee) }
Function DpSha(Var E : TFlatE; New : Boolean) : TSha;
Var H : TSha;
Begin
  If New Then H := E.Sha Else H := E.Old;
  DpSha := H;
End;

Procedure OutPatchOne(Var E : TFlatE);
Var Code : Char; A, B, Ia, Ib, PA, PB : String; Bin : Boolean;
Begin
  Code := DpCode(E);
  If Code = 'U' Then
  Begin
    OutLn('* Unmerged path ' + U(E.Path));
    Exit;
  End;
  PA := DpOld(E); PB := DpNew(E);
  A := DiffSrcP + PA; B := DiffDstP + PB;
  OutMeta('diff --git ' + QPath(A) + ' ' + QPath(B));
  If Code = 'A' Then OutMeta('new file mode ' + ModeStr(E.Mode))
  Else If Code = 'D' Then OutMeta('deleted file mode ' + ModeStr(E.Size))
  Else If (E.Size <> E.Mode) Then
  Begin
    OutMeta('old mode ' + ModeStr(E.Size));
    OutMeta('new mode ' + ModeStr(E.Mode));
  End;
  If Code = 'R' Then
  Begin
    OutMeta('similarity index 100%');
    OutMeta('rename from ' + QPath(PA));
    OutMeta('rename to ' + QPath(PB));
    If ShaEq(E.Old, E.Sha) Then Exit;
  End;
  Ia := Copy(ShaHex(E.Old), 1, AbbrevLen);
  Ib := Copy(ShaHex(E.Sha), 1, AbbrevLen);
  If (Code = 'M') And (E.Size = E.Mode) Then OutMeta('index ' + Ia + '..' + Ib + ' ' + ModeStr(E.Mode))
  Else OutMeta('index ' + Ia + '..' + Ib);
  Bin := Not DpPrepare(E);
  If Code = 'A' Then A := '/dev/null' Else A := QPath(A);
  If Code = 'D' Then B := '/dev/null' Else B := QPath(B);
  If Bin Then
  Begin
    OutLn('Binary files ' + A + ' and ' + B + ' differ');
    Exit;
  End;
  If DfN = 0 Then Exit;
  OutMeta('--- ' + A);
  OutMeta('+++ ' + B);
  OutHunks;
End;

Procedure OutPatch;
Var I : LongInt;
Begin
  For I := 0 To DQ.N - 1 Do OutPatchOne(DQ.E^[I]);
End;

Procedure OutNameOnly;
Var I : LongInt;
Begin
  For I := 0 To DQ.N - 1 Do OutLn(U(QPath(DpNew(DQ.E^[I]))));
End;

Procedure OutNameStatus;
Var I : LongInt; C : Char;
Begin
  For I := 0 To DQ.N - 1 Do
  Begin
    C := DpCode(DQ.E^[I]);
    If C = 'R' Then OutLn('R100' + #9 + U(QPath(DpOld(DQ.E^[I]))) + #9 + U(QPath(DpNew(DQ.E^[I]))))
    Else OutLn(C + #9 + U(QPath(DpNew(DQ.E^[I]))));
  End;
End;

{ nombre de lignes ajoutees et supprimees (-1 : binaire) }
Procedure DpCount(Var E : TFlatE; Var Ad, De : LongInt);
Begin
  If DpCode(E) = 'U' Then
  Begin
    Ad := 0; De := 0; Exit;
  End;
  If (DpCode(E) = 'R') And ShaEq(E.Old, E.Sha) Then
  Begin
    Ad := 0; De := 0; Exit;
  End;
  If DpPrepare(E) Then
  Begin
    Ad := DfAdd; De := DfDel;
  End
  Else
  Begin
    Ad := -1; De := -1;
  End;
End;

Function StatName(Var E : TFlatE) : String;
Var R : String;
Begin
  If DpCode(E) = 'R' Then R := U(DpOld(E)) + ' => ' + U(DpNew(E))
  Else R := U(QPath(DpNew(E)));
  StatName := R;
End;

Procedure OutStatSummary(Files, Ins, Del : LongInt);
Var S : String;
Begin
  S := ' ' + Plural(Files, 'file changed', 'files changed');
  If (Ins > 0) Or (Del = 0) Then S := S + ', ' + Plural(Ins, 'insertion(+)', 'insertions(+)');
  If (Del > 0) Or (Ins = 0) Then S := S + ', ' + Plural(Del, 'deletion(-)', 'deletions(-)');
  OutLn(S);
End;

Procedure OutStat(Short : Boolean);
Var I, NW, CW, Mx, Ad, De, TA, TD, G, GA, GD, Files, W : LongInt;
    AdA, DeA : ^TLongArr; Nm, Bar : String;
Begin
  If DQ.N = 0 Then Exit;
  GetMem(AdA, DQ.N * 4); GetMem(DeA, DQ.N * 4);
  NW := 0; Mx := 0; TA := 0; TD := 0; Files := 0;
  For I := 0 To DQ.N - 1 Do
  Begin
    DpCount(DQ.E^[I], Ad, De);
    AdA^[I] := Ad; DeA^[I] := De;
    If Length(StatName(DQ.E^[I])) > NW Then NW := Length(StatName(DQ.E^[I]));
    If (Ad >= 0) Then
    Begin
      If Ad + De > Mx Then Mx := Ad + De;
      TA := TA + Ad; TD := TD + De;
    End;
    Inc(Files);
  End;
  If Not Short Then
  Begin
    CW := Length(IStr(Mx));
    If CW < 3 Then
      For I := 0 To DQ.N - 1 Do If AdA^[I] < 0 Then CW := 3;
    If NW > 50 Then NW := 50;
    W := 79 - NW - CW - 4;
    If W > 40 Then W := 40;
    If W < 10 Then W := 10;
    For I := 0 To DQ.N - 1 Do
    Begin
      Nm := StatName(DQ.E^[I]);
      If Length(Nm) > NW Then Nm := '...' + Copy(Nm, Length(Nm) - NW + 4, 255);
      If AdA^[I] < 0 Then
      Begin
        If DpCode(DQ.E^[I]) = 'A' Then Bar := 'Bin 0 -> ' + IStr(DfB.N) + ' bytes'
        Else If DpCode(DQ.E^[I]) = 'D' Then Bar := 'Bin ' + IStr(DfA.N) + ' -> 0 bytes'
        Else Bar := 'Bin';
        OutLn(' ' + PadR(Nm, NW) + ' | ' + Bar);
        Continue;
      End;
      GA := AdA^[I]; GD := DeA^[I];
      If Mx > W Then
      Begin
        G := ((GA + GD) * W + Mx - 1) Div Mx;
        If GA + GD > 0 Then
        Begin
          GA := (GA * W) Div Mx; GD := (GD * W) Div Mx;
          While GA + GD < G Do If AdA^[I] >= DeA^[I] Then Inc(GA) Else Inc(GD);
          If (AdA^[I] > 0) And (GA = 0) Then GA := 1;
          If (DeA^[I] > 0) And (GD = 0) Then GD := 1;
        End;
      End;
      Bar := '';
      If UseColor And (GA > 0) Then Bar := Bar + CGreen;
      For G := 1 To GA Do Bar := Bar + '+';
      If UseColor And (GA > 0) Then Bar := Bar + CReset;
      If UseColor And (GD > 0) Then Bar := Bar + CRed;
      For G := 1 To GD Do Bar := Bar + '-';
      If UseColor And (GD > 0) Then Bar := Bar + CReset;
      If Bar <> '' Then Bar := ' ' + Bar;
      If (DpCode(DQ.E^[I]) = 'U') Then OutLn(' ' + PadR(Nm, NW) + ' | Unmerged')
      Else OutLn(' ' + PadR(Nm, NW) + ' | ' + PadL(IStr(AdA^[I] + DeA^[I]), CW) + Bar);
    End;
  End;
  OutStatSummary(Files, TA, TD);
  FreeMem(AdA, DQ.N * 4); FreeMem(DeA, DQ.N * 4);
End;

Procedure OutNumStat;
Var I, Ad, De : LongInt;
Begin
  For I := 0 To DQ.N - 1 Do
  Begin
    DpCount(DQ.E^[I], Ad, De);
    If Ad < 0 Then OutS('-'#9'-'#9) Else OutS(IStr(Ad) + #9 + IStr(De) + #9);
    If DpCode(DQ.E^[I]) = 'R' Then OutLn(U(DpOld(DQ.E^[I])) + ' => ' + U(DpNew(DQ.E^[I])))
    Else OutLn(U(QPath(DpNew(DQ.E^[I]))));
  End;
End;

{ create mode / delete mode / rename (resume d'un commit) }
Procedure OutSummary;
Var I : LongInt; C : Char;
Begin
  For I := 0 To DQ.N - 1 Do
  Begin
    C := DpCode(DQ.E^[I]);
    If C = 'A' Then OutLn(' create mode ' + ModeStr(DQ.E^[I].Mode) + ' ' + U(QPath(DpNew(DQ.E^[I]))))
    Else If C = 'D' Then OutLn(' delete mode ' + ModeStr(DQ.E^[I].Size) + ' ' + U(QPath(DpNew(DQ.E^[I]))))
    Else If C = 'R' Then OutLn(' rename ' + U(DpOld(DQ.E^[I])) + ' => ' + U(DpNew(DQ.E^[I])) + ' (100%)')
    Else If (DQ.E^[I].Size <> DQ.E^[I].Mode) And (DQ.E^[I].Size <> 0) Then
      OutLn(' mode change ' + ModeStr(DQ.E^[I].Size) + ' => ' + ModeStr(DQ.E^[I].Mode) + ' ' + U(QPath(DpNew(DQ.E^[I]))));
  End;
End;

{ differences entre deux commits (Par zero : commit racine) }
Procedure DqCommits(Const ParH, H : TSha);
Var A, B : TFlat;
Begin
  FlatInit(A); FlatInit(B);
  DQ.N := 0;
  If Not ShaIsZero(ParH) Then
    If Not CommitFlat(ParH, A) Then A.N := 0;
  If Not CommitFlat(H, B) Then B.N := 0;
  DqTrees(A, B);
  DqRenames;
  FlatFree(A); FlatFree(B);
End;

{ ==================================================================== }
{ Graphe des commits : noeuds en memoire (empreinte -> parents, date)   }
{ ==================================================================== }

Const
  NfSeen = 1;
  NfUnint = 2;
  NfAdded = 4;
  NfOut = 8;
  NfBottom = 16;
  NfShown = 32;
  NfTmp = 64;

Type
  TNode = Record
    Sha : TSha;
    Time : LongInt;
    PN : LongInt;
    Par : Array[0..3] Of TSha;
    Flags, Indeg, Seq : LongInt;
    Ok : Boolean;
  End;
  TNodeArr = Array[0..$7FFFF] Of TNode;
  TLongA = Array[0..$7FFFFF] Of LongInt;

Var
  Nd : ^TNodeArr;
  NdN, NdCap : LongInt;
  NdHash : ^TLongA;                    { table : indice + 1, 0 libre }
  NdHCap : LongInt;
  NdSeq : LongInt;

Procedure NdInit;
Var I : LongInt;
Begin
  If Nd <> Nil Then Exit;
  NdCap := 1024;
  GetMem(Nd, NdCap * SizeOf(TNode));
  NdHCap := 4096;
  GetMem(NdHash, NdHCap * 4);
  For I := 0 To NdHCap - 1 Do NdHash^[I] := 0;
  NdN := 0;
End;

Function NdSlot(Const H : TSha) : LongInt;
Var I : LongInt;
Begin
  I := ((H[0] Shl 16) Or (H[1] Shl 8) Or H[2]) And (NdHCap - 1);
  While (NdHash^[I] <> 0) And Not ShaEq(Nd^[NdHash^[I] - 1].Sha, H) Do
    I := (I + 1) And (NdHCap - 1);
  NdSlot := I;
End;

Procedure NdGrowHash;
Var Old : ^TLongA; OC, I : LongInt;
Begin
  Old := NdHash; OC := NdHCap;
  NdHCap := NdHCap * 2;
  GetMem(NdHash, NdHCap * 4);
  For I := 0 To NdHCap - 1 Do NdHash^[I] := 0;
  For I := 0 To NdN - 1 Do NdHash^[NdSlot(Nd^[I].Sha)] := I + 1;
  FreeMem(Old, OC * 4);
End;

{ noeud du commit H (lu a la premiere demande) ; -1 si illisible }
Function NdGet(Const H : TSha) : LongInt;
Var S, K, I : LongInt; Q : ^TNodeArr; C : TCI;
Begin
  NdInit;
  S := NdSlot(H);
  If NdHash^[S] <> 0 Then
  Begin
    K := NdHash^[S] - 1;
    If Nd^[K].Ok Then NdGet := K Else NdGet := -1;
    Exit;
  End;
  If NdN >= NdCap Then
  Begin
    GetMem(Q, NdCap * 2 * SizeOf(TNode));
    Move(Nd^[0], Q^[0], NdN * SizeOf(TNode));
    FreeMem(Nd, NdCap * SizeOf(TNode));
    Nd := Q; NdCap := NdCap * 2;
  End;
  K := NdN; Inc(NdN);
  FillChar(Nd^[K], SizeOf(TNode), 0);
  Nd^[K].Sha := H;
  NdHash^[S] := K + 1;
  If CiHead(H, C) Then
  Begin
    Nd^[K].Ok := True;
    Nd^[K].Time := C.CTime;
    Nd^[K].PN := MinL(C.PN, 4);
    For I := 0 To Nd^[K].PN - 1 Do Nd^[K].Par[I] := C.Par[I];
  End;
  If NdN * 2 > NdHCap Then NdGrowHash;
  If Nd^[K].Ok Then NdGet := K Else NdGet := -1;
End;

{ commits superficiels (.git/shallow) : sans parents }
Var
  ShallowLoaded : Boolean;
  Shallow : TShaSet;

Procedure LoadShallow;
Var B : TBuf; P : LongInt; S : String; H : TSha;
Begin
  If ShallowLoaded Then Exit;
  ShallowLoaded := True;
  SetInit(Shallow, 64);
  BufInit(B);
  If FileLoad(GitPath('shallow'), B) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do
      If ShaParse(S, H) Then If SetAdd(Shallow, H) Then ;
  End;
  BufFree(B);
End;

Function NdParents(K : LongInt) : LongInt;
Begin
  LoadShallow;
  If (Shallow.N > 0) And SetHas(Shallow, Nd^[K].Sha) Then NdParents := 0
  Else NdParents := Nd^[K].PN;
End;

{ ==================================================================== }
{ Parcours des revisions (rev-list)                                     }
{ ==================================================================== }

Var
  RvInc, RvExc : TShaList;             { extremites incluses / exclues }
  RvOut : ^TLongA;                     { noeuds en ordre de sortie }
  RvN, RvCap : LongInt;
  RvFirstParent, RvTopo, RvReverse, RvDateOrder : Boolean;
  RvMax, RvSkip, RvMinPar, RvMaxPar : LongInt;
  RvAuthor, RvCommitter, RvGrep : String;
  RvGrepI, RvAllMatch, RvInvert : Boolean;
  RvSince, RvUntil : LongInt;
  RvSymDiff : Boolean;                 { A...B : --left-right }
  RvAncestryPath : Boolean;
  RvNoWalk : Boolean;
  RvPaths : Boolean;                   { limitation par chemins }
  RvFull : Boolean;

Procedure RvReset;
Begin
  RvInc.N := 0; RvExc.N := 0; RvN := 0;
  RvFirstParent := False; RvTopo := False; RvReverse := False; RvDateOrder := False;
  RvMax := -1; RvSkip := 0; RvMinPar := 0; RvMaxPar := 999;
  RvAuthor := ''; RvCommitter := ''; RvGrep := ''; RvGrepI := False; RvInvert := False;
  RvAllMatch := False;
  RvSince := 0; RvUntil := 0; RvNoWalk := False; RvPaths := False;
End;

Procedure RvPush(K : LongInt);
Var Q : ^TLongA;
Begin
  If RvN >= RvCap Then
  Begin
    If RvCap = 0 Then RvCap := 256 Else RvCap := RvCap * 2;
    GetMem(Q, RvCap * 4);
    If RvN > 0 Then Move(RvOut^[0], Q^[0], RvN * 4);
    If RvOut <> Nil Then FreeMem(RvOut, (RvCap Div 2) * 4);
    RvOut := Q;
  End;
  RvOut^[RvN] := K; Inc(RvN);
End;

{ file a priorite (date decroissante, puis ordre d'insertion) }
Var
  PqA : ^TLongA;
  PqN, PqCap : LongInt;

Function PqLess(A, B : LongInt) : Boolean;
Begin
  If Nd^[A].Time <> Nd^[B].Time Then PqLess := Nd^[A].Time > Nd^[B].Time
  Else PqLess := Nd^[A].Seq < Nd^[B].Seq;
End;

Procedure PqPut(K : LongInt);
Var I, P, T : LongInt; Q : ^TLongA;
Begin
  If PqN >= PqCap Then
  Begin
    If PqCap = 0 Then PqCap := 256 Else PqCap := PqCap * 2;
    GetMem(Q, PqCap * 4);
    If PqN > 0 Then Move(PqA^[0], Q^[0], PqN * 4);
    If PqA <> Nil Then FreeMem(PqA, (PqCap Div 2) * 4);
    PqA := Q;
  End;
  Inc(NdSeq);
  Nd^[K].Seq := NdSeq;
  I := PqN; PqA^[I] := K; Inc(PqN);
  While I > 0 Do
  Begin
    P := (I - 1) Div 2;
    If PqLess(PqA^[I], PqA^[P]) Then
    Begin
      T := PqA^[I]; PqA^[I] := PqA^[P]; PqA^[P] := T; I := P;
    End
    Else Break;
  End;
End;

Function PqGet : LongInt;
Var I, L, R, M, T : LongInt;
Begin
  PqGet := PqA^[0];
  Dec(PqN);
  PqA^[0] := PqA^[PqN];
  I := 0;
  Repeat
    L := I * 2 + 1; R := L + 1; M := I;
    If (L < PqN) And PqLess(PqA^[L], PqA^[M]) Then M := L;
    If (R < PqN) And PqLess(PqA^[R], PqA^[M]) Then M := R;
    If M = I Then Break;
    T := PqA^[I]; PqA^[I] := PqA^[M]; PqA^[M] := T; I := M;
  Until False;
End;

{ marque NfUnint tous les ancetres des exclus }
Procedure RvMarkExcluded;
Var I, K, J, P : LongInt; St : ^TLongA; SN, SCap : LongInt; Q : ^TLongA;
Begin
  SCap := 1024; GetMem(St, SCap * 4); SN := 0;
  For I := 0 To RvExc.N - 1 Do
  Begin
    K := NdGet(RvExc.H^[I]);
    If K >= 0 Then
    Begin
      St^[SN] := K; Inc(SN);
    End;
  End;
  While SN > 0 Do
  Begin
    Dec(SN); K := St^[SN];
    If (Nd^[K].Flags And NfUnint) <> 0 Then Continue;
    Nd^[K].Flags := Nd^[K].Flags Or NfUnint;
    For J := 0 To NdParents(K) - 1 Do
    Begin
      P := NdGet(Nd^[K].Par[J]);
      If (P >= 0) And ((Nd^[P].Flags And NfUnint) = 0) Then
      Begin
        If SN >= SCap Then
        Begin
          GetMem(Q, SCap * 8); Move(St^[0], Q^[0], SN * 4); FreeMem(St, SCap * 4);
          St := Q; SCap := SCap * 2;
        End;
        St^[SN] := P; Inc(SN);
      End;
    End;
  End;
  FreeMem(St, SCap * 4);
End;

Function RvKeep(K : LongInt) : Boolean; Forward;

{ ordre topologique (git --topo-order : pile LIFO) des RvN noeuds }
Procedure RvTopoSort;
Var I, J, K, P, SN : LongInt; St, O : ^TLongA;
Begin
  If RvN = 0 Then Exit;
  For I := 0 To RvN - 1 Do
  Begin
    Nd^[RvOut^[I]].Indeg := 1;
  End;
  For I := 0 To RvN - 1 Do
  Begin
    K := RvOut^[I];
    For J := 0 To NdParents(K) - 1 Do
    Begin
      If RvFirstParent And (J > 0) Then Break;
      P := NdGet(Nd^[K].Par[J]);
      If (P >= 0) And (Nd^[P].Indeg > 0) Then Inc(Nd^[P].Indeg);
    End;
  End;
  GetMem(St, (RvN + 1) * 4); GetMem(O, (RvN + 1) * 4);
  SN := 0;
  For I := RvN - 1 DownTo 0 Do
    If Nd^[RvOut^[I]].Indeg = 1 Then
    Begin
      St^[SN] := RvOut^[I]; Inc(SN);
    End;
  J := 0;
  While SN > 0 Do
  Begin
    Dec(SN); K := St^[SN];
    For I := 0 To NdParents(K) - 1 Do
    Begin
      If RvFirstParent And (I > 0) Then Break;
      P := NdGet(Nd^[K].Par[I]);
      If (P < 0) Or (Nd^[P].Indeg = 0) Then Continue;
      Dec(Nd^[P].Indeg);
      If Nd^[P].Indeg = 1 Then
      Begin
        St^[SN] := P; Inc(SN);
      End;
    End;
    Nd^[K].Indeg := 0;
    O^[J] := K; Inc(J);
  End;
  Move(O^[0], RvOut^[0], J * 4);
  RvN := J;
  FreeMem(St, (RvN + 1) * 4); FreeMem(O, (RvN + 1) * 4);
End;

{ parcours : RvOut recoit les commits a montrer }
Procedure RvWalk;
Var I, K, J, P, Cnt, Skipped : LongInt; T : LongInt;
Begin
  NdInit;
  RvN := 0; PqN := 0;
  RvMarkExcluded;
  For I := 0 To RvInc.N - 1 Do
  Begin
    K := NdGet(RvInc.H^[I]);
    If (K >= 0) And ((Nd^[K].Flags And NfAdded) = 0) Then
    Begin
      Nd^[K].Flags := Nd^[K].Flags Or NfAdded;
      PqPut(K);
    End;
  End;
  Cnt := 0; Skipped := 0;
  While PqN > 0 Do
  Begin
    K := PqGet;
    If (Nd^[K].Flags And NfSeen) <> 0 Then Continue;
    Nd^[K].Flags := Nd^[K].Flags Or NfSeen;
    If (Nd^[K].Flags And NfUnint) <> 0 Then Continue;
    If Not RvNoWalk Then
      For J := 0 To NdParents(K) - 1 Do
      Begin
        If RvFirstParent And (J > 0) Then Break;
        P := NdGet(Nd^[K].Par[J]);
        If (P >= 0) And ((Nd^[P].Flags And (NfAdded Or NfUnint)) = 0) Then
        Begin
          Nd^[P].Flags := Nd^[P].Flags Or NfAdded;
          PqPut(P);
        End;
      End;
    If (RvSince <> 0) And (Nd^[K].Time < RvSince) Then Continue;
    If (RvUntil <> 0) And (Nd^[K].Time > RvUntil) Then Continue;
    If Not RvKeep(K) Then Continue;
    RvPush(K);
  End;
  If RvTopo Then RvTopoSort;
  { --skip, --max-count }
  If (RvSkip > 0) Or (RvMax >= 0) Then
  Begin
    J := 0;
    For I := RvSkip To RvN - 1 Do
    Begin
      If (RvMax >= 0) And (J >= RvMax) Then Break;
      RvOut^[J] := RvOut^[I]; Inc(J);
    End;
    RvN := J;
  End;
  If RvReverse Then
    For I := 0 To RvN Div 2 - 1 Do
    Begin
      T := RvOut^[I]; RvOut^[I] := RvOut^[RvN - 1 - I]; RvOut^[RvN - 1 - I] := T;
    End;
  Cnt := 0; Skipped := 0;
End;

{ recherche de texte (sans casse si NoCase) }
Function TextHas(Const Hay, Needle : String; NoCase : Boolean) : Boolean;
Begin
  If NoCase Then TextHas := Pos(UpStr(Needle), UpStr(Hay)) > 0
  Else TextHas := Pos(Needle, Hay) > 0;
End;

Function BufHas(Var B : TBuf; Const Needle : String; NoCase : Boolean) : Boolean;
Var P : LongInt; S : String;
Begin
  BufHas := False;
  P := 0;
  While BufLine(B, P, S) Do
    If TextHas(S, Needle, NoCase) Then
    Begin
      BufHas := True; Exit;
    End;
End;

{ le commit touche-t-il les chemins (PsMatch) ? (TREESAME) }
Function TouchesPaths(K : LongInt) : Boolean;
Var A, B : TFlat; I, J, N : LongInt; Same : Boolean; P : TSha;
Begin
  FlatInit(A); FlatInit(B);
  If Not CommitFlat(Nd^[K].Sha, B) Then B.N := 0;
  N := NdParents(K);
  If N = 0 Then
  Begin
    TouchesPaths := False;
    For I := 0 To B.N - 1 Do If PsMatch(B.E^[I].Path) Then TouchesPaths := True;
    FlatFree(A); FlatFree(B); Exit;
  End;
  Same := False;
  For J := 0 To N - 1 Do
  Begin
    If RvFirstParent And (J > 0) Then Break;
    P := Nd^[K].Par[J];
    If Not CommitFlat(P, A) Then A.N := 0;
    Same := True;
    For I := 0 To B.N - 1 Do
      If PsMatch(B.E^[I].Path) Then
      Begin
        If (FlatFind(A, B.E^[I].Path) < 0) Or Not ShaEq(A.E^[FlatFind(A, B.E^[I].Path)].Sha, B.E^[I].Sha) Then
        Begin
          Same := False; Break;
        End;
      End;
    If Same Then
      For I := 0 To A.N - 1 Do
        If PsMatch(A.E^[I].Path) And (FlatFind(B, A.E^[I].Path) < 0) Then
        Begin
          Same := False; Break;
        End;
    If Same Then Break;
  End;
  TouchesPaths := Not Same;
  FlatFree(A); FlatFree(B);
End;

Function RvKeep(K : LongInt) : Boolean;
Var C : TCI; M : TBuf; Ok, NeedCi : Boolean; N : LongInt;
Begin
  RvKeep := False;
  N := NdParents(K);
  If (N < RvMinPar) Or (N > RvMaxPar) Then Exit;
  NeedCi := (RvAuthor <> '') Or (RvCommitter <> '') Or (RvGrep <> '');
  If NeedCi Then
  Begin
    BufInit(M);
    If Not CiRead(Nd^[K].Sha, C, M) Then
    Begin
      BufFree(M); Exit;
    End;
    Ok := True;
    If (RvAuthor <> '') And Not TextHas(C.AName + ' <' + C.AMail + '>', RvAuthor, RvGrepI) Then Ok := False;
    If (RvCommitter <> '') And Not TextHas(C.CName + ' <' + C.CMail + '>', RvCommitter, RvGrepI) Then Ok := False;
    If (RvGrep <> '') And (BufHas(M, RvGrep, RvGrepI) = RvInvert) Then Ok := False;
    BufFree(M);
    If Not Ok Then Exit;
  End;
  If RvPaths And Not TouchesPaths(K) Then Exit;
  RvKeep := True;
End;

{ argument de revision : A, ^A, A..B, A...B ; faux si ce n'est pas une
  revision }
Function RvArg(Const A : String; Neg : Boolean) : Boolean;
Var K : LongInt; X, Y, B : TSha; L, R : String;
Begin
  RvArg := False;
  K := Pos('...', A);
  If K > 0 Then
  Begin
    L := Copy(A, 1, K - 1); R := Copy(A, K + 3, 255);
    If L = '' Then L := 'HEAD';
    If R = '' Then R := 'HEAD';
    If Not RevParse(L, X) Or Not RevParse(R, Y) Then Exit;
    If Not ToCommit(X) Or Not ToCommit(Y) Then Exit;
    ListAdd(RvInc, X); ListAdd(RvInc, Y);
    If MergeBase(X, Y, B) Then ListAdd(RvExc, B);
    RvSymDiff := True;
    RvArg := True; Exit;
  End;
  K := Pos('..', A);
  If K > 0 Then
  Begin
    L := Copy(A, 1, K - 1); R := Copy(A, K + 2, 255);
    If L = '' Then L := 'HEAD';
    If R = '' Then R := 'HEAD';
    If Not RevParse(L, X) Or Not RevParse(R, Y) Then Exit;
    If Not ToCommit(X) Or Not ToCommit(Y) Then Exit;
    ListAdd(RvExc, X); ListAdd(RvInc, Y);
    RvArg := True; Exit;
  End;
  If (A <> '') And (A[1] = '^') Then
  Begin
    If Not RevParse(Copy(A, 2, 255), X) Or Not ToCommit(X) Then Exit;
    If Neg Then ListAdd(RvInc, X) Else ListAdd(RvExc, X);
    RvArg := True; Exit;
  End;
  If Not RevParse(A, X) Then Exit;
  If Not ToCommit(X) Then Exit;
  If Neg Then ListAdd(RvExc, X) Else ListAdd(RvInc, X);
  RvArg := True;
End;

{ toutes les references (--all, --branches, --tags, --remotes) }
Var
  RefsT : TRefs;                       { liste temporaire de references }

Procedure RvAllRefs(Const Pfx : String);
Var I : LongInt; H : TSha;
Begin
  RefsList(RefsT, Pfx);
  For I := 0 To RefsT.N - 1 Do
  Begin
    H := RefsT.Sha[I];
    If ToCommit(H) Then ListAdd(RvInc, H);
  End;
  If (Pfx = 'refs/') And RefRead('HEAD', H) Then ListAdd(RvInc, H);
End;

{ ==================================================================== }
{ Decorations (noms de references des commits)                          }
{ ==================================================================== }

Var
  DecoOn : Boolean;
  DecoLoaded : Boolean;
  DecoR : TRefs;                       { refs (empreinte pelee) }
  DecoHeadRef : String;
  DecoHead : TSha;
  DecoHaveHead : Boolean;
  DecoFull : Boolean;

Procedure DecoLoad;
Var I : LongInt; H : TSha;
Begin
  If DecoLoaded Then Exit;
  DecoLoaded := True;
  RefsList(DecoR, 'refs/');
  For I := 0 To DecoR.N - 1 Do
  Begin
    H := DecoR.Sha[I];
    If StartsWith(DecoR.Name[I], 'refs/tags/') Then
      If Peel(H) <> 0 Then DecoR.Sha[I] := H;
  End;
  DecoHeadRef := HeadRef;
  DecoHaveHead := RefRead('HEAD', DecoHead);
End;

Function DecoName(Const R : String) : String;
Var S : String;
Begin
  If DecoFull Then S := R
  Else If StartsWith(R, 'refs/tags/') Then S := 'tag: ' + Copy(R, 11, 255)
  Else S := ShortRef(R);
  DecoName := S;
End;

{ "(HEAD -> main, tag: v1, origin/main)" ; '' si aucune }
Function Deco(Const H : TSha; Paren : Boolean) : String;
Var I : LongInt; S, N, Sep, Col : String; Any : Boolean;
Begin
  DecoLoad;
  S := ''; Any := False;
  If DecoHaveHead And ShaEq(DecoHead, H) Then
  Begin
    If DecoHeadRef <> '' Then
      S := Clr(CBCyan, 'HEAD -> ') + Clr(CBGreen, DecoName(DecoHeadRef))
    Else S := Clr(CBCyan, 'HEAD');
    Any := True;
  End;
  Sep := Clr(CYellow, ', ');
  For I := DecoR.N - 1 DownTo 0 Do
  Begin
    If Not ShaEq(DecoR.Sha[I], H) Then Continue;
    If DecoR.Name[I] = DecoHeadRef Then Continue;
    If DecoR.Name[I] = 'refs/stash' Then Col := CBMagenta
    Else If StartsWith(DecoR.Name[I], 'refs/tags/') Then Col := CBYellow
    Else If StartsWith(DecoR.Name[I], 'refs/remotes/') Then Col := CBRed
    Else If StartsWith(DecoR.Name[I], 'refs/heads/') Then Col := CBGreen
    Else Col := CBMagenta;
    N := Clr(Col, DecoName(DecoR.Name[I]));
    If Length(S) + Length(N) > 230 Then Break;
    If Any Then S := S + Sep + N Else S := N;
    Any := True;
  End;
  If Any And Paren Then S := Clr(CYellow, ' (') + S + Clr(CYellow, ')');
  Deco := S;
End;

{ ==================================================================== }
{ Notes (refs/notes/commits)                                            }
{ ==================================================================== }

Function NotesRef : String;
Var S : String;
Begin
  S := GetEnvS('GIT_NOTES_REF');
  If S = '' Then S := CfgS('core.notesref', 'refs/notes/commits');
  NotesRef := S;
End;

{ blob de la note du commit H ; faux s'il n'y en a pas }
Function NoteOf(Const Ref : String; Const H : TSha; Var Blob : TSha) : Boolean;
Var N, T : TSha; M : LongInt; Hx : String;
Begin
  NoteOf := False;
  If Not RefRead(Ref, N) Then Exit;
  T := N;
  If Not ToTree(T) Then Exit;
  Hx := ShaHex(H);
  If TreeLookup(T, Hx, Blob, M) Then NoteOf := True
  Else If TreeLookup(T, Copy(Hx, 1, 2) + '/' + Copy(Hx, 3, 38), Blob, M) Then NoteOf := True
  Else If TreeLookup(T, Copy(Hx, 1, 2) + '/' + Copy(Hx, 3, 2) + '/' + Copy(Hx, 5, 36), Blob, M) Then NoteOf := True;
End;

{ ==================================================================== }
{ Dessin du graphe (git log --graph)                                    }
{ ==================================================================== }

Const
  MaxCol = 40;
  GrColors : Array[0..5] Of String[8] = (#27'[31m', #27'[32m', #27'[33m', #27'[34m', #27'[35m', #27'[36m');

Var
  GrOn : Boolean;
  GrCols : Array[0..MaxCol - 1] Of TSha;
  GrClr : Array[0..MaxCol - 1] Of LongInt;
  GrN, GrNext : LongInt;
  GrPad : String;                      { prefixe des lignes suivantes }

Procedure GrReset;
Begin
  GrN := 0; GrNext := 0; GrPad := '';
End;

Function GrC(I : LongInt; Const S : String) : String;
Begin
  If UseColor Then GrC := GrColors[GrClr[I] Mod 6] + S + CReset Else GrC := S;
End;

{ lignes de colonnes (| | |) pour les colonnes 0..N-1 }
Function GrBars(N : LongInt) : String;
Var I : LongInt; S : String;
Begin
  S := '';
  For I := 0 To N - 1 Do S := S + GrC(I, '|') + ' ';
  GrBars := S;
End;

Procedure GrInsert(At : LongInt; Const H : TSha);
Var I : LongInt;
Begin
  If GrN >= MaxCol Then Exit;
  For I := GrN DownTo At + 1 Do
  Begin
    GrCols[I] := GrCols[I - 1]; GrClr[I] := GrClr[I - 1];
  End;
  GrCols[At] := H; GrClr[At] := GrNext; Inc(GrNext);
  Inc(GrN);
End;

Procedure GrDelete(At : LongInt);
Var I : LongInt;
Begin
  For I := At To GrN - 2 Do
  Begin
    GrCols[I] := GrCols[I + 1]; GrClr[I] := GrClr[I + 1];
  End;
  Dec(GrN);
End;

{ ligne du commit K : rend le prefixe ; prepare les lignes suivantes
  (sorties par GrAfter) }
Var
  GrLines : Array[0..9] Of String;
  GrLN : LongInt;

Function GrCommit(K : LongInt) : String;
Var Col, I, J, N, Extra, W, Np : LongInt; S, L : String; Found : Boolean; P : TSha;
Begin
  GrLN := 0;
  Col := -1;
  For I := 0 To GrN - 1 Do
    If ShaEq(GrCols[I], Nd^[K].Sha) Then
    Begin
      Col := I; Break;
    End;
  If Col < 0 Then
  Begin
    GrInsert(GrN, Nd^[K].Sha);
    Col := GrN - 1;
  End;
  N := GrN;
  { ligne du commit }
  S := '';
  For I := 0 To GrN - 1 Do
    If I = Col Then S := S + '* ' Else S := S + GrC(I, '|') + ' ';
  { nouvelles colonnes : parents }
  Np := NdParents(K);
  If RvFirstParent And (Np > 1) Then Np := 1;
  Extra := 0;
  If Np = 0 Then
  Begin
    { fin de branche }
    GrDelete(Col);
    If Col < GrN Then
    Begin
      L := GrBars(Col);
      For I := Col To GrN - 1 Do L := L + GrC(I, '/') + ' ';
      GrLines[GrLN] := L; Inc(GrLN);
    End;
  End
  Else
  Begin
    GrCols[Col] := Nd^[K].Par[0];
    For J := 1 To Np - 1 Do
    Begin
      P := Nd^[K].Par[J];
      Found := False;
      For I := 0 To GrN - 1 Do If ShaEq(GrCols[I], P) Then Found := True;
      If Not Found Then
      Begin
        GrInsert(Col + 1 + Extra, P);
        Inc(Extra);
      End;
    End;
    If Np > 1 Then
    Begin
      { ligne de fusion : |\ }
      L := GrBars(Col + 1);
      Delete(L, Length(L), 1);
      If Extra > 0 Then
      Begin
        For J := 1 To Extra Do L := L + GrC(Col + J, '\') + ' ';
        For I := Col + 1 + Extra To GrN - 1 Do L := L + GrC(I, '\') + ' ';
        Delete(L, Length(L), 1);
      End
      Else
      Begin
        { le second parent est deja dans une colonne a droite }
        L := L + ' ';
        For I := Col + 1 To GrN - 1 Do L := L + GrC(I, '|') + ' ';
        Delete(L, Length(L), 1);
      End;
      GrLines[GrLN] := L + ' '; Inc(GrLN);
      If Extra > 0 Then S := S + Spaces(Extra * 2);
    End;
  End;
  { colonnes en double : la plus a droite rejoint l'autre (/) }
  Repeat
    Found := False;
    For I := 0 To GrN - 1 Do
    Begin
      For J := I + 1 To GrN - 1 Do
        If ShaEq(GrCols[I], GrCols[J]) Then
        Begin
          L := GrBars(J);
          Delete(L, Length(L), 1);
          L := Copy(L, 1, Length(L));
          L := GrBars(J - 1) + GrC(J - 1, '|') + GrC(J, '/');
          If J = I + 1 Then L := GrBars(I) + GrC(I, '|') + GrC(J, '/');
          For W := J + 1 To GrN - 1 Do L := L + ' ' + GrC(W, '/');
          If GrLN < 10 Then
          Begin
            GrLines[GrLN] := L + ' '; Inc(GrLN);
          End;
          GrDelete(J);
          Found := True;
          Break;
        End;
      If Found Then Break;
    End;
  Until Not Found;
  GrPad := GrBars(GrN);
  If (Np > 1) And (GrLN > 0) Then GrPad := GrBars(GrN);
  GrCommit := S;
End;

{ ==================================================================== }
{ Affichage des commits (log, show)                                     }
{ ==================================================================== }

Var
  LgFmt : String;                      { medium oneline short full fuller raw email format: }
  LgUser : String;                     { format: utilisateur }
  LgTformat : Boolean;
  LgAbbrev : Boolean;
  LgDate : String;
  LgPatch, LgStat, LgShortStat, LgNumStat, LgNameOnly, LgNameStatus, LgSummary : Boolean;
  LgNotes : Boolean;
  LgFirst : Boolean;
  LgCount : LongInt;
  LgMergeDiff : Boolean;               { -m : diff des fusions }
  LgReflog : Boolean;
  LgReflogSel : String;
  LgNoPatchSep : Boolean;

{ sort une ligne avec le prefixe du graphe }
Procedure LgLine(Const S : String);
Begin
  If GrOn Then
  Begin
    If S = '' Then OutLn(GrPad) Else OutLn(GrPad + S);
  End
  Else OutLn(S);
End;

{ message indente de 4 espaces }
Procedure LgMsg(Var M : TBuf; Ind : String);
Var P : LongInt; S : String; Lines : LongInt;
Begin
  P := 0; Lines := 0;
  { fin : retire les lignes vides }
  While (M.N > 0) And ((M.P^[M.N - 1] = 10) Or (M.P^[M.N - 1] = 13) Or (M.P^[M.N - 1] = 32)) Do Dec(M.N);
  While BufLine(M, P, S) Do
  Begin
    If S = '' Then LgLine('') Else LgLine(Ind + U(S));
    Inc(Lines);
  End;
End;

{ format utilisateur (%H %h %s...) }
Function LgPlace(Const F : String; Var I : LongInt; Const H : TSha; Var C : TCI; Var M : TBuf; K : LongInt) : String;
Var R, Q : String; Ch : Char; J, P, E : LongInt; S : String; X : TSha;
Begin
  R := '';
  Ch := F[I];
  Case Ch Of
    'H' : R := ShaHex(H);
    'h' : R := Short(H);
    'T' : R := ShaHex(C.Tree);
    't' : R := Short(C.Tree);
    'P' : For J := 0 To C.PN - 1 Do
          Begin
            If J > 0 Then R := R + ' ';
            R := R + ShaHex(C.Par[J]);
          End;
    'p' : For J := 0 To C.PN - 1 Do
          Begin
            If J > 0 Then R := R + ' ';
            R := R + Short(C.Par[J]);
          End;
    's' : R := U(C.Summary);
    'n' : R := #10;
    '%' : R := '%';
    'd' : R := Deco(H, True);
    'D' : R := Deco(H, False);
    'N' : If NoteOf(NotesRef, H, X) Then
          Begin
            BufInit(M); If BlobLoad(X, M) Then R := U(BufStrAt(M, 0, MinL(M.N, 250))); BufFree(M);
          End;
    'f' : Begin
            For J := 1 To Length(C.Summary) Do
              If C.Summary[J] In ['a'..'z', 'A'..'Z', '0'..'9', '.', '_'] Then R := R + C.Summary[J]
              Else If (R <> '') And (R[Length(R)] <> '-') Then R := R + '-';
            While (R <> '') And ((R[Length(R)] = '-') Or (R[Length(R)] = '.')) Do Delete(R, Length(R), 1);
          End;
    'b', 'B' :
          Begin
            P := 0; S := ''; E := 0;
            If Ch = 'b' Then
            Begin
              While BufLine(M, P, S) Do If TrimS(S) <> '' Then Break;
              While BufLine(M, P, S) Do If TrimS(S) = '' Then Break;
            End;
            While BufLine(M, P, S) Do
            Begin
              If Length(R) + Length(S) > 250 Then Break;
              R := R + U(S) + #10;
            End;
          End;
    'a', 'c' :
          Begin
            Inc(I);
            If I > Length(F) Then
            Begin
              LgPlace := ''; Exit;
            End;
            Case F[I] Of
              'n', 'N' : If Ch = 'a' Then R := U(C.AName) Else R := U(C.CName);
              'e', 'E' : If Ch = 'a' Then R := C.AMail Else R := C.CMail;
              'l' : If Ch = 'a' Then R := Copy(C.AMail, 1, Pos('@', C.AMail + '@') - 1) Else R := Copy(C.CMail, 1, Pos('@', C.CMail + '@') - 1);
              'd' : If Ch = 'a' Then R := FmtDate(C.ATime, C.ATz, LgDate) Else R := FmtDate(C.CTime, C.CTz, LgDate);
              'D' : If Ch = 'a' Then R := FmtDate(C.ATime, C.ATz, 'rfc') Else R := FmtDate(C.CTime, C.CTz, 'rfc');
              'r' : If Ch = 'a' Then R := FmtDate(C.ATime, C.ATz, 'relative') Else R := FmtDate(C.CTime, C.CTz, 'relative');
              't' : If Ch = 'a' Then R := IStr(C.ATime) Else R := IStr(C.CTime);
              'i' : If Ch = 'a' Then R := FmtDate(C.ATime, C.ATz, 'iso') Else R := FmtDate(C.CTime, C.CTz, 'iso');
              'I' : If Ch = 'a' Then R := FmtDate(C.ATime, C.ATz, 'iso-strict') Else R := FmtDate(C.CTime, C.CTz, 'iso-strict');
              's' : If Ch = 'a' Then R := FmtDate(C.ATime, C.ATz, 'short') Else R := FmtDate(C.CTime, C.CTz, 'short');
            End;
          End;
    'C' : Begin
            If Copy(F, I + 1, 1) = '(' Then
            Begin
              J := Pos(')', Copy(F, I, 255));
              Q := Copy(F, I + 2, J - 3);
              I := I + J - 1;
            End
            Else If Copy(F, I + 1, 5) = 'reset' Then
            Begin
              Q := 'reset'; Inc(I, 5);
            End
            Else If Copy(F, I + 1, 3) = 'red' Then
            Begin
              Q := 'red'; Inc(I, 3);
            End
            Else If Copy(F, I + 1, 5) = 'green' Then
            Begin
              Q := 'green'; Inc(I, 5);
            End
            Else If Copy(F, I + 1, 4) = 'blue' Then
            Begin
              Q := 'blue'; Inc(I, 4);
            End
            Else Q := '';
            If UseColor Then
            Begin
              If Pos('auto,', Q) = 1 Then Delete(Q, 1, 5);
              If Q = 'reset' Then R := CReset
              Else If Q = 'red' Then R := CRed
              Else If Q = 'green' Then R := CGreen
              Else If Q = 'yellow' Then R := CYellow
              Else If Q = 'blue' Then R := CBlue
              Else If Q = 'magenta' Then R := CMagenta
              Else If Q = 'cyan' Then R := CCyan
              Else If Q = 'bold' Then R := CBold
              Else If Q = 'auto' Then R := ''
              Else If Q = 'bold red' Then R := CBRed
              Else If Q = 'bold green' Then R := CBGreen
              Else If Q = 'bold yellow' Then R := CBYellow
              Else If Q = 'bold blue' Then R := CBBlue
              Else If Q = 'bold cyan' Then R := CBCyan;
            End;
          End;
    'g' : Begin
            Inc(I);
            If (I <= Length(F)) And (K >= 0) And (K < RlN) Then
              Case F[I] Of
                'd', 'D' : R := LgReflogSel + '@{' + IStr(K) + '}';
                's' : R := Rl^[K].Msg;
                'n' : R := Copy(Rl^[K].Who, 1, Pos(' <', Rl^[K].Who) - 1);
              End;
          End;
    'x' : Begin
            R := Chr(HexVal(F[I + 1]) * 16 + HexVal(F[I + 2]));
            Inc(I, 2);
          End;
  Else
    R := '%' + Ch;
  End;
  LgPlace := R;
End;

{ texte du format utilisateur ; les lignes sont sorties par LgLine }
Procedure LgUserFmt(Const H : TSha; Var C : TCI; Var M : TBuf; K : LongInt; Const Pfx : String);
Var I : LongInt; Line, T : String; J : LongInt;
Begin
  Line := Pfx;
  I := 1;
  While I <= Length(LgUser) Do
  Begin
    If (LgUser[I] = '%') And (I < Length(LgUser)) Then
    Begin
      Inc(I);
      T := LgPlace(LgUser, I, H, C, M, K);
      For J := 1 To Length(T) Do
        If T[J] = #10 Then
        Begin
          LgLine(Line); Line := '';
        End
        Else If Length(Line) < 255 Then Line := Line + T[J];
    End
    Else If Length(Line) < 255 Then Line := Line + LgUser[I];
    Inc(I);
  End;
  If LgTformat Or (Line <> '') Then LgLine(Line);
End;

{ differences d'un commit pour log -p / --stat }
Procedure LgDiff(Const H : TSha; Var C : TCI);
Var Par : TSha;
Begin
  If C.PN > 1 Then
  Begin
    If Not LgMergeDiff Then Exit;
  End;
  If C.PN > 0 Then Par := C.Par[0] Else Par := ShaZero;
  DqCommits(Par, H);
  If DQ.N = 0 Then Exit;
  If LgStat Or LgShortStat Or LgNumStat Or LgNameOnly Or LgNameStatus Then
  Begin
    If (LgFmt <> 'oneline') And (LgFmt <> 'format') Or LgTformat Then LgLine('');
    If GrOn Then OutS(GrPad);
    If LgNumStat Then OutNumStat;
    If LgStat Then OutStat(False)
    Else If LgShortStat Then OutStat(True);
    If LgNameOnly Then OutNameOnly;
    If LgNameStatus Then OutNameStatus;
    If LgSummary Then OutSummary;
  End;
  If LgPatch Then
  Begin
    If Not (LgStat Or LgShortStat) And (LgFmt <> 'oneline') Then LgLine('')
    Else If LgStat Or LgShortStat Then LgLine('');
    OutPatch;
  End;
End;

{ montre le commit du noeud K (ou H si K < 0) }
Procedure LgShow(Const H : TSha; K : LongInt; RlIdx : LongInt);
Var C : TCI; M, NB : TBuf; G, Hx, D, S : String; I : LongInt; X : TSha;
Begin
  BufInit(M);
  If Not CiRead(H, C, M) Then
  Begin
    BufFree(M); Exit;
  End;
  If GrOn And (K >= 0) Then G := GrCommit(K) Else G := '';
  If LgAbbrev Or (LgFmt = 'oneline') Then Hx := Short(H) Else Hx := ShaHex(H);
  If DecoOn Then D := Deco(H, True) Else D := '';
  If LgFmt = 'format' Then
  Begin
    If Not LgFirst And Not LgTformat And Not GrOn Then OutLn('');
    LgUserFmt(H, C, M, RlIdx, G);
  End
  Else If LgFmt = 'oneline' Then
  Begin
    S := G + Clr(CYellow, Hx) + D;
    If LgReflog And (RlIdx >= 0) Then S := S + ' ' + LgReflogSel + '@{' + IStr(RlIdx) + '}: ' + U(Rl^[RlIdx].Msg)
    Else S := S + ' ' + U(C.Summary);
    OutLn(S);
  End
  Else
  Begin
    If Not LgFirst And Not GrOn Then OutLn('')
    Else If Not LgFirst And GrOn Then LgLine('');
    If LgFmt = 'email' Then
    Begin
      OutLn('From ' + ShaHex(H) + ' Mon Sep 17 00:00:00 2001');
      OutLn('From: ' + U(C.AName) + ' <' + C.AMail + '>');
      OutLn('Date: ' + FmtDate(C.ATime, C.ATz, 'rfc'));
      OutLn('Subject: [PATCH] ' + U(C.Summary));
    End
    Else
    Begin
      OutLn(G + Clr(CYellow, 'commit ' + Hx) + D);
      If LgReflog And (RlIdx >= 0) Then
      Begin
        LgLine('Reflog: ' + LgReflogSel + '@{' + IStr(RlIdx) + '} (' + U(Copy(Rl^[RlIdx].Who, 1, Pos('>', Rl^[RlIdx].Who))) + ')');
        LgLine('Reflog message: ' + U(Rl^[RlIdx].Msg));
      End;
      If LgFmt = 'raw' Then
      Begin
        LgLine('tree ' + ShaHex(C.Tree));
        For I := 0 To C.PN - 1 Do LgLine('parent ' + ShaHex(C.Par[I]));
        LgLine('author ' + U(C.AName) + ' <' + C.AMail + '> ' + IStr(C.ATime) + ' ' + C.ATz);
        LgLine('committer ' + U(C.CName) + ' <' + C.CMail + '> ' + IStr(C.CTime) + ' ' + C.CTz);
      End
      Else
      Begin
        If C.PN > 1 Then
        Begin
          S := 'Merge:';
          For I := 0 To C.PN - 1 Do S := S + ' ' + Short(C.Par[I]);
          LgLine(S);
        End;
        If LgFmt = 'fuller' Then
        Begin
          LgLine('Author:     ' + U(C.AName) + ' <' + C.AMail + '>');
          LgLine('AuthorDate: ' + FmtDate(C.ATime, C.ATz, LgDate));
          LgLine('Commit:     ' + U(C.CName) + ' <' + C.CMail + '>');
          LgLine('CommitDate: ' + FmtDate(C.CTime, C.CTz, LgDate));
        End
        Else
        Begin
          LgLine('Author: ' + U(C.AName) + ' <' + C.AMail + '>');
          If LgFmt = 'medium' Then LgLine('Date:   ' + FmtDate(C.ATime, C.ATz, LgDate));
          If LgFmt = 'full' Then LgLine('Commit: ' + U(C.CName) + ' <' + C.CMail + '>');
        End;
      End;
    End;
    LgLine('');
    If LgFmt = 'short' Then LgLine('    ' + U(C.Summary))
    Else If LgFmt = 'email' Then
    Begin
      I := 0;
      While BufLine(M, I, S) Do If TrimS(S) = '' Then Break;
      While BufLine(M, I, S) Do OutLn(U(S));
    End
    Else LgMsg(M, '    ');
    If LgNotes And NoteOf(NotesRef, H, X) Then
    Begin
      BufInit(NB);
      If BlobLoad(X, NB) Then
      Begin
        LgLine('');
        If NotesRef = 'refs/notes/commits' Then LgLine('Notes:')
        Else LgLine('Notes (' + ShortRef(NotesRef) + '):');
        LgMsg(NB, '    ');
      End;
      BufFree(NB);
    End;
  End;
  If GrOn And (GrLN > 0) Then
    For I := 0 To GrLN - 1 Do OutLn(GrLines[I]);
  If LgPatch Or LgStat Or LgShortStat Or LgNumStat Or LgNameOnly Or LgNameStatus Then LgDiff(H, C);
  LgFirst := False;
  Inc(LgCount);
  BufFree(M);
End;

Procedure LgDefaults;
Begin
  LgFmt := 'medium'; LgUser := ''; LgTformat := False; LgAbbrev := False;
  LgDate := 'default';
  LgPatch := False; LgStat := False; LgShortStat := False; LgNumStat := False;
  LgNameOnly := False; LgNameStatus := False; LgSummary := False;
  LgNotes := True; LgFirst := True; LgCount := 0; LgMergeDiff := False;
  LgReflog := False;
  GrOn := False;
  DiffSrcP := 'a/'; DiffDstP := 'b/';
End;

{ option de format de log (--oneline, --pretty=..., --format=...) ; vrai si reconnue }
Function LgOption(Const A : String) : Boolean;
Var V : String;
Begin
  LgOption := True;
  If A = '--oneline' Then
  Begin
    LgFmt := 'oneline'; LgAbbrev := True;
  End
  Else If StartsWith(A, '--pretty=') Or StartsWith(A, '--format=') Or (A = '--pretty') Then
  Begin
    V := Copy(A, Pos('=', A + '=') + 1, 255);
    If A = '--pretty' Then V := 'medium';
    If StartsWith(V, 'format:') Then
    Begin
      LgFmt := 'format'; LgUser := Copy(V, 8, 255); LgTformat := False;
    End
    Else If StartsWith(V, 'tformat:') Then
    Begin
      LgFmt := 'format'; LgUser := Copy(V, 9, 255); LgTformat := True;
    End
    Else If (V = 'oneline') Or (V = 'short') Or (V = 'medium') Or (V = 'full') Or
            (V = 'fuller') Or (V = 'raw') Or (V = 'email') Then LgFmt := V
    Else If Pos('%', V) > 0 Then
    Begin
      LgFmt := 'format'; LgUser := V; LgTformat := True;
    End
    Else Die('invalid --pretty format: ' + V);
  End
  Else If A = '--abbrev-commit' Then LgAbbrev := True
  Else If A = '--no-abbrev-commit' Then LgAbbrev := False
  Else If StartsWith(A, '--date=') Then LgDate := Copy(A, 8, 255)
  Else If (A = '-p') Or (A = '-u') Or (A = '--patch') Then LgPatch := True
  Else If (A = '-s') Or (A = '--no-patch') Then
  Begin
    LgPatch := False; LgStat := False;
  End
  Else If StartsWith(A, '--stat') Then LgStat := True
  Else If A = '--shortstat' Then LgShortStat := True
  Else If A = '--numstat' Then LgNumStat := True
  Else If A = '--name-only' Then LgNameOnly := True
  Else If A = '--name-status' Then LgNameStatus := True
  Else If A = '--summary' Then LgSummary := True
  Else If A = '--notes' Then LgNotes := True
  Else If A = '--no-notes' Then LgNotes := False
  Else If (A = '--decorate') Or (A = '--decorate=short') Then DecoOn := True
  Else If A = '--decorate=full' Then
  Begin
    DecoOn := True; DecoFull := True;
  End
  Else If A = '--no-decorate' Then DecoOn := False
  Else If A = '--graph' Then
  Begin
    GrOn := True; RvTopo := True;
  End
  Else If StartsWith(A, '-U') Or StartsWith(A, '--unified=') Then
  Begin
    LgPatch := True;
    If StartsWith(A, '-U') Then DfCtxN := StrToIntDef(Copy(A, 3, 10), 3)
    Else DfCtxN := StrToIntDef(Copy(A, 11, 10), 3);
  End
  Else If A = '-m' Then LgMergeDiff := True
  Else If A = '--no-prefix' Then
  Begin
    DiffSrcP := ''; DiffDstP := '';
  End
  Else LgOption := False;
End;

{ option de parcours ; vrai si reconnue (I avance pour une valeur separee) }
Function RvOption(Var I : LongInt) : Boolean;
Var A : String; T : LongInt; Tz : String;
Begin
  RvOption := True;
  A := Arg[I];
  If (A = '-n') And (I + 1 < NArg) Then
  Begin
    RvMax := StrToIntDef(Arg[I + 1], -1); Inc(I);
  End
  Else If StartsWith(A, '-n') And IsDigits(Copy(A, 3, 10)) Then RvMax := StrToIntDef(Copy(A, 3, 10), -1)
  Else If (Length(A) > 1) And (A[1] = '-') And IsDigits(Copy(A, 2, 10)) Then RvMax := StrToIntDef(Copy(A, 2, 10), -1)
  Else If StartsWith(A, '--max-count=') Then RvMax := StrToIntDef(Copy(A, 13, 10), -1)
  Else If (A = '--max-count') And (I + 1 < NArg) Then
  Begin
    RvMax := StrToIntDef(Arg[I + 1], -1); Inc(I);
  End
  Else If StartsWith(A, '--skip=') Then RvSkip := StrToIntDef(Copy(A, 8, 10), 0)
  Else If A = '--first-parent' Then RvFirstParent := True
  Else If (A = '--topo-order') Or (A = '--date-order') Or (A = '--author-date-order') Then RvTopo := True
  Else If A = '--reverse' Then RvReverse := True
  Else If A = '--merges' Then RvMinPar := 2
  Else If A = '--no-merges' Then RvMaxPar := 1
  Else If StartsWith(A, '--min-parents=') Then RvMinPar := StrToIntDef(Copy(A, 15, 5), 0)
  Else If StartsWith(A, '--max-parents=') Then RvMaxPar := StrToIntDef(Copy(A, 15, 5), 999)
  Else If StartsWith(A, '--author=') Then RvAuthor := Copy(A, 10, 255)
  Else If StartsWith(A, '--committer=') Then RvCommitter := Copy(A, 13, 255)
  Else If StartsWith(A, '--grep=') Then RvGrep := Copy(A, 8, 255)
  Else If (A = '-i') Or (A = '--regexp-ignore-case') Then RvGrepI := True
  Else If A = '--invert-grep' Then RvInvert := True
  Else If A = '--all-match' Then RvAllMatch := True
  Else If (StartsWith(A, '--since=')) Or (StartsWith(A, '--after=')) Then
  Begin
    If ParseDate(Copy(A, Pos('=', A) + 1, 255), T, Tz) Then RvSince := T;
  End
  Else If (StartsWith(A, '--until=')) Or (StartsWith(A, '--before=')) Then
  Begin
    If ParseDate(Copy(A, Pos('=', A) + 1, 255), T, Tz) Then RvUntil := T;
  End
  Else If A = '--all' Then RvAllRefs('refs/')
  Else If A = '--branches' Then RvAllRefs('refs/heads/')
  Else If A = '--tags' Then RvAllRefs('refs/tags/')
  Else If A = '--remotes' Then RvAllRefs('refs/remotes/')
  Else If A = '--no-walk' Then RvNoWalk := True
  Else RvOption := False;
End;

{ ==================================================================== }
{ Bases de fusion (algorithme de git : coloriage par date)              }
{ ==================================================================== }

Const
  MbP1 = 128;
  MbP2 = 256;
  MbStale = 512;
  MbRes = 1024;
  AncSeen = 2048;

Procedure NdClear(Mask : LongInt);
Var I : LongInt;
Begin
  For I := 0 To NdN - 1 Do Nd^[I].Flags := Nd^[I].Flags And Not Mask;
End;

Var
  MbL : TShaList;                      { bases trouvees }

{ A est-il un ancetre de B (ou egal) ? }
Function IsAncestor(Const A, B : TSha) : Boolean;
Var KA, K, J, P : LongInt; Lim : LongInt;
Begin
  IsAncestor := False;
  If ShaEq(A, B) Then
  Begin
    IsAncestor := True; Exit;
  End;
  KA := NdGet(A);
  K := NdGet(B);
  If (KA < 0) Or (K < 0) Then Exit;
  Lim := Nd^[KA].Time - 86400;
  PqN := 0;
  PqPut(K);
  Nd^[K].Flags := Nd^[K].Flags Or AncSeen;
  While PqN > 0 Do
  Begin
    K := PqGet;
    If K = KA Then
    Begin
      IsAncestor := True; Break;
    End;
    If Nd^[K].Time < Lim Then Continue;
    For J := 0 To NdParents(K) - 1 Do
    Begin
      P := NdGet(Nd^[K].Par[J]);
      If (P >= 0) And ((Nd^[P].Flags And AncSeen) = 0) Then
      Begin
        Nd^[P].Flags := Nd^[P].Flags Or AncSeen;
        PqPut(P);
      End;
    End;
  End;
  PqN := 0;
  NdClear(AncSeen);
End;

{ toutes les bases de fusion de A et B (dans MbL) }
Procedure MergeBases(Const A, B : TSha);
Var KA, KB, K, J, P, F, I, N : LongInt; AllStale : Boolean; Keep : Array[0..63] Of Boolean;
Begin
  MbL.N := 0;
  NdInit;
  KA := NdGet(A); KB := NdGet(B);
  If (KA < 0) Or (KB < 0) Then Exit;
  If KA = KB Then
  Begin
    ListAdd(MbL, A); Exit;
  End;
  PqN := 0;
  Nd^[KA].Flags := Nd^[KA].Flags Or MbP1; PqPut(KA);
  Nd^[KB].Flags := Nd^[KB].Flags Or MbP2; PqPut(KB);
  While PqN > 0 Do
  Begin
    AllStale := True;
    For I := 0 To PqN - 1 Do
      If (Nd^[PqA^[I]].Flags And MbStale) = 0 Then
      Begin
        AllStale := False; Break;
      End;
    If AllStale Then Break;
    K := PqGet;
    F := Nd^[K].Flags And (MbP1 Or MbP2 Or MbStale);
    If (F And (MbP1 Or MbP2)) = (MbP1 Or MbP2) Then
    Begin
      If (Nd^[K].Flags And MbRes) = 0 Then
      Begin
        Nd^[K].Flags := Nd^[K].Flags Or MbRes;
        ListAdd(MbL, Nd^[K].Sha);
      End;
      F := F Or MbStale;
    End;
    For J := 0 To NdParents(K) - 1 Do
    Begin
      P := NdGet(Nd^[K].Par[J]);
      If P < 0 Then Continue;
      If (Nd^[P].Flags And F) = F Then Continue;
      Nd^[P].Flags := Nd^[P].Flags Or F;
      PqPut(P);
    End;
  End;
  PqN := 0;
  NdClear(MbP1 Or MbP2 Or MbStale Or MbRes);
  { retire les bases redondantes }
  N := MbL.N;
  If N > 1 Then
  Begin
    If N > 64 Then N := 64;
    For I := 0 To N - 1 Do Keep[I] := True;
    For I := 0 To N - 1 Do
      For J := 0 To N - 1 Do
        If (I <> J) And Keep[I] And Keep[J] And IsAncestor(MbL.H^[I], MbL.H^[J]) Then Keep[I] := False;
    K := 0;
    For I := 0 To N - 1 Do
      If Keep[I] Then
      Begin
        MbL.H^[K] := MbL.H^[I]; Inc(K);
      End;
    MbL.N := K;
  End;
End;

Function MergeBase1(Const A, B : TSha; Var Base : TSha) : Boolean;
Begin
  MergeBases(A, B);
  MergeBase1 := MbL.N > 0;
  If MbL.N > 0 Then Base := MbL.H^[0] Else Base := ShaZero;
End;

{ ==================================================================== }
{ Ecriture des commits                                                  }
{ ==================================================================== }

Var
  CommitPar : Array[0..15] Of TSha;
  CommitPN : LongInt;

Function MakeCommit(Const Tree : TSha; Const AId, CId : String; Var Msg : TBuf; Var H : TSha) : Boolean;
Var D : TBuf; I : LongInt;
Begin
  BufInit(D);
  BufStr(D, 'tree ' + ShaHex(Tree) + #10);
  For I := 0 To CommitPN - 1 Do BufStr(D, 'parent ' + ShaHex(CommitPar[I]) + #10);
  BufStr(D, 'author ' + AId + #10);
  BufStr(D, 'committer ' + CId + #10#10);
  BufAppend(D, Msg, 0, Msg.N);
  If (Msg.N > 0) And (Msg.P^[Msg.N - 1] <> 10) Then BufByte(D, 10);
  MakeCommit := WriteObject(OtCommit, D, H);
  BufFree(D);
End;

{ nettoyage du message : Mode 'strip', 'whitespace', 'verbatim', 'scissors' }
Procedure CleanMsg(Var B : TBuf; Const Mode : String);
Var O : TBuf; P, Blank : LongInt; S : String; Started : Boolean; CC : String;
Begin
  If Mode = 'verbatim' Then Exit;
  CC := CfgS('core.commentchar', '#');
  If CC = '' Then CC := '#';
  BufInit(O);
  P := 0; Blank := 0; Started := False;
  While BufLine(B, P, S) Do
  Begin
    If ((Mode = 'scissors') Or (Mode = 'strip')) And
       (Pos(CC + ' ------------------------ >8 ------------------------', S) = 1) Then Break;
    If (Mode = 'strip') And (S <> '') And (S[1] = CC[1]) Then Continue;
    While (S <> '') And (S[Length(S)] In [' ', #9, #13]) Do Delete(S, Length(S), 1);
    If S = '' Then
    Begin
      If Started Then Inc(Blank);
      Continue;
    End;
    If Blank > 0 Then BufByte(O, 10);
    Blank := 0;
    Started := True;
    BufStr(O, S + #10);
  End;
  B.N := 0;
  BufAppend(B, O, 0, O.N);
  BufFree(O);
End;

{ premiere ligne (resume) d'un message }
Function MsgSubject(Var B : TBuf) : String;
Var P : LongInt; S, R : String;
Begin
  P := 0; R := '';
  While BufLine(B, P, S) Do
  Begin
    If TrimS(S) = '' Then
    Begin
      If R <> '' Then Break;
      Continue;
    End;
    If R = '' Then R := TrimS(S) Else R := R + ' ' + TrimS(S);
    If Length(R) > 200 Then Break;
  End;
  MsgSubject := R;
End;

{ ==================================================================== }
{ Editeur de texte                                                      }
{ ==================================================================== }

Function EditorCmd : String;
Var S : String;
Begin
  S := GetEnvS('GIT_EDITOR');
  If S = '' Then S := CfgS('core.editor', '');
  If S = '' Then S := GetEnvS('VISUAL');
  If S = '' Then S := GetEnvS('EDITOR');
  If S = '' Then
  Begin
    If FileExist('C:\TEDIT.EXE') Then S := 'C:\TEDIT.EXE'
    Else If FileExist('C:\E.EXE') Then S := 'C:\E.EXE'
    Else If FileExist('C:\NOTEPAD.EXE') Then S := 'C:\NOTEPAD.EXE'
    Else If FileExist('C:\EDLIN.EXE') Then S := 'C:\EDLIN.EXE'
    Else S := 'C:\TEDIT.EXE';
  End;
  EditorCmd := S;
End;

{ ouvre Path dans l'editeur ; faux en cas d'echec }
Function EditFile(Const Path : String) : Boolean;
Var E : String; R : LongInt;
Begin
  E := EditorCmd;
  EditFile := True;
  If (E = ':') Or (E = 'true') Then Exit;
  If Not Quiet And (OutTty Or ErrTty) Then
    ErrLn('hint: Waiting for your editor to close the file...');
  R := RunCmd(E + ' "' + Path + '"', '');
  If R <> 0 Then
  Begin
    ErrorMsg('There was a problem with the editor ''' + E + '''.');
    EditFile := False;
  End;
End;

{ ==================================================================== }
{ Passage d'un arbre a un autre (checkout, switch, reset, avance rapide) }
{ ==================================================================== }

Var
  ErrLoc, ErrUnt : TFlat;              { fichiers en cause }

Function EntSame(Var F : TFlat; K : LongInt; Var G : TFlat; J : LongInt) : Boolean;
Begin
  If (K < 0) Or (J < 0) Then EntSame := (K < 0) And (J < 0)
  Else EntSame := ShaEq(F.E^[K].Sha, G.E^[J].Sha) And (F.E^[K].Mode = G.E^[J].Mode);
End;

Function IdxSame(K : LongInt; Var G : TFlat; J : LongInt) : Boolean;
Begin
  If (K < 0) Or (J < 0) Then IdxSame := (K < 0) And (J < 0)
  Else IdxSame := ShaEq(Idx.E^[K].Sha, G.E^[J].Sha) And (Idx.E^[K].Mode = G.E^[J].Mode);
End;

{ chemins de l'union (triee, unique) }
Procedure UnionPaths(Var U, A, B : TFlat; WithIdx : Boolean);
Var I, K : LongInt;
Begin
  U.N := 0;
  For I := 0 To A.N - 1 Do FlatAdd(U, A.E^[I].Path);
  For I := 0 To B.N - 1 Do FlatAdd(U, B.E^[I].Path);
  If WithIdx Then
    For I := 0 To Idx.N - 1 Do FlatAdd(U, Idx.E^[I].Path);
  FlatSort(U);
  K := 0;
  For I := 0 To U.N - 1 Do
    If (K = 0) Or (U.E^[K - 1].Path <> U.E^[I].Path) Then
    Begin
      U.E^[K] := U.E^[I]; Inc(K);
    End;
  U.N := K;
End;

{ fichier de travail non suivi qui differe du contenu voulu }
Function UntrackedClash(Const P : String; Const H : TSha) : Boolean;
Var W : TSha;
Begin
  UntrackedClash := False;
  If Not WorkExists(P) Then Exit;
  If DirExist(WorkPath(P)) Then Exit;
  If BlobOfFile(P, W) And ShaEq(W, H) Then Exit;
  UntrackedClash := True;
End;

Procedure ListErrors(Var L : TFlat; Const Head, Tail : String);
Var I : LongInt;
Begin
  ErrLn('error: ' + Head);
  For I := 0 To L.N - 1 Do ErrLn(#9 + U(L.E^[I].Path));
  ErrLn(Tail);
End;

{ Op : 'checkout', 'merge', 'reset' ; Force : ecrase tout }
Function SwitchTrees(Var OldT, NewT : TFlat; Force : Boolean; Const Op : String) : Boolean;
Var UL : TFlat; I, KO, KN, KI, Cnt, Tot : LongInt; P : String; Tail : String;
Begin
  SwitchTrees := False;
  IdxLoad;
  If Not Force And IdxAnyConflict Then
  Begin
    For I := 0 To Idx.N - 1 Do
      If (Idx.E^[I].Flag <> 0) And ((I = 0) Or (Idx.E^[I - 1].Path <> Idx.E^[I].Path)) Then
        ErrLn(U(Idx.E^[I].Path) + ': needs merge');
    ErrLn('error: you need to resolve your current index first');
    Exit;
  End;
  FlatInit(UL);
  UnionPaths(UL, OldT, NewT, True);
  ErrLoc.N := 0; ErrUnt.N := 0;
  If Not Force Then
    For I := 0 To UL.N - 1 Do
    Begin
      P := UL.E^[I].Path;
      KO := FlatFind(OldT, P); KN := FlatFind(NewT, P); KI := IdxFind(P);
      If EntSame(OldT, KO, NewT, KN) Then Continue;
      If (KI >= 0) And IdxSame(KI, NewT, KN) Then
      Begin
        { l'index a deja le contenu voulu : le dossier de travail peut
          garder ses modifications si elles ne touchent que ce fichier }
        Continue;
      End;
      If (KI >= 0) And Not IdxSame(KI, OldT, KO) Then
      Begin
        FlatAdd(ErrLoc, P); Continue;
      End;
      If (KI >= 0) And WorkDirty(P) Then
      Begin
        FlatAdd(ErrLoc, P); Continue;
      End;
      If (KI < 0) And (KN >= 0) And UntrackedClash(P, NewT.E^[KN].Sha) Then
        FlatAdd(ErrUnt, P);
    End;
  If Op = 'merge' Then Tail := 'merge' Else Tail := 'switch branches';
  If ErrLoc.N > 0 Then
  Begin
    ListErrors(ErrLoc, 'Your local changes to the following files would be overwritten by ' + Op + ':',
      'Please commit your changes or stash them before you ' + Tail + '.');
    If ErrUnt.N = 0 Then ErrLn('Aborting');
  End;
  If ErrUnt.N > 0 Then
  Begin
    ListErrors(ErrUnt, 'The following untracked working tree files would be overwritten by ' + Op + ':',
      'Please move or remove them before you ' + Tail + '.');
    ErrLn('Aborting');
  End;
  If (ErrLoc.N > 0) Or (ErrUnt.N > 0) Then
  Begin
    FlatFree(UL); Exit;
  End;
  { suppressions d'abord }
  For I := 0 To UL.N - 1 Do
  Begin
    P := UL.E^[I].Path;
    KO := FlatFind(OldT, P); KN := FlatFind(NewT, P); KI := IdxPos(P);
    If KN >= 0 Then Continue;
    If Force Then
    Begin
      If KI >= 0 Then
      Begin
        IdxRemove(P);
        RemoveWorkFile(P);
      End
      Else If KO >= 0 Then RemoveWorkFile(P);
    End
    Else If KO >= 0 Then
    Begin
      If KI >= 0 Then IdxRemove(P);
      RemoveWorkFile(P);
    End;
  End;
  Tot := 0;
  For I := 0 To UL.N - 1 Do
  Begin
    KN := FlatFind(NewT, UL.E^[I].Path);
    If KN >= 0 Then Inc(Tot);
  End;
  Cnt := 0;
  For I := 0 To UL.N - 1 Do
  Begin
    P := UL.E^[I].Path;
    KO := FlatFind(OldT, P); KN := FlatFind(NewT, P);
    If KN < 0 Then Continue;
    Inc(Cnt);
    If (Tot > 100) And ((Cnt And 31) = 0) Then GitProgress('Updating files', Cnt, Tot);
    KI := IdxFind(P);
    If Force Then
    Begin
      If (KI >= 0) And IdxSame(KI, NewT, KN) And Not WorkDirty(P) Then
      Begin
        If IdxConflicted(P) Then IdxSet(P, NewT.E^[KN].Sha, NewT.E^[KN].Mode, Idx.E^[KI].Size, Idx.E^[KI].MTime);
        Continue;
      End;
      If Not CheckoutFile(P, NewT.E^[KN].Sha, NewT.E^[KN].Mode) Then
        ErrorMsg('unable to write file ' + U(P));
    End
    Else
    Begin
      If EntSame(OldT, KO, NewT, KN) Then Continue;
      If (KI >= 0) And IdxSame(KI, NewT, KN) Then Continue;
      If Not CheckoutFile(P, NewT.E^[KN].Sha, NewT.E^[KN].Mode) Then
        ErrorMsg('unable to write file ' + U(P));
    End;
  End;
  If Tot > 100 Then
  Begin
    GitProgress('Updating files', Tot, Tot); ProgEnd;
  End;
  IdxSave;
  FlatFree(UL);
  SwitchTrees := True;
End;

{ ==================================================================== }
{ Fusion a trois voies                                                  }
{ ==================================================================== }

Var
  MgConflicts : LongInt;
  MgNameO, MgNameT : String;           { HEAD, branche }
  MgQuiet : Boolean;
  MgConfL : TFlat;                     { chemins en conflit }
  MgFavor : LongInt;                   { 0, 1 ours, 2 theirs (-X) }

Procedure MgSay(Const S : String);
Begin
  If Not MgQuiet And Not Quiet Then OutLn(S);
End;

Function BufOfBlob(Const H : TSha; Var B : TBuf) : Boolean;
Begin
  B.N := 0;
  If ShaIsZero(H) Then BufOfBlob := True
  Else BufOfBlob := BlobLoad(H, B);
End;

{ fusionne le contenu de trois versions ; Clean faux si conflit ;
  Res = empreinte du resultat (ecrit dans la base) }
Function MergeContent(Const P : String; Const HB, HO, HT : TSha; Var Res : TSha; Var Clean : Boolean; Var Bin : Boolean) : Boolean;
Var XB, XO, XT, R : TBuf;
Begin
  MergeContent := False; Bin := False;
  BufInit(XB); BufInit(XO); BufInit(XT); BufInit(R);
  If BufOfBlob(HB, XB) And BufOfBlob(HO, XO) And BufOfBlob(HT, XT) Then
  Begin
    If IsBinary(XO) Or IsBinary(XT) Or IsBinary(XB) Then
    Begin
      Bin := True; Clean := False; Res := HO;
      If MgFavor = 1 Then
      Begin
        Clean := True; Res := HO;
      End
      Else If MgFavor = 2 Then
      Begin
        Clean := True; Res := HT;
      End;
      MergeContent := True;
    End
    Else
    Begin
      Clean := Merge3(XB, XO, XT, R, MgNameT);
      If Not Clean And (MgFavor <> 0) Then
      Begin
        { -X ours / theirs : on prend un cote dans les blocs en conflit }
        R.N := 0;
        If MgFavor = 1 Then MergeFavor(XB, XO, XT, R, True) Else MergeFavor(XB, XO, XT, R, False);
        Clean := True;
      End;
      MergeContent := WriteObject(OtBlob, R, Res);
    End;
  End;
  BufFree(XB); BufFree(XO); BufFree(XT); BufFree(R);
End;

{ ecrit le fichier de travail a partir d'un blob sans toucher a l'index }
Function WriteWorkOnly(Const P : String; Const H : TSha; Mode : LongInt) : Boolean;
Begin
  If DirExist(WorkPath(P)) And (Mode <> $E000) Then Dummy0 := DosDeleteDir(FZa(WorkPath(P)));
  WriteWorkOnly := WriteWorkFile(P, H, Mode);
End;

{ fusion des arbres B (base), O (nous = HEAD = index), T (eux) ;
  rend faux si la fusion n'a pas pu commencer (modifications locales) }
Function MergeTrees(Var BT, OT, TT : TFlat) : Boolean;
Var UL : TFlat; I, KB, KO, KT, KI, M : LongInt; P : String; Res : TSha; Clean, Bin, Change : Boolean;
    HB, HO, HT : TSha; MB, MO, MT : LongInt;
Begin
  MergeTrees := False;
  MgConflicts := 0; MgConfL.N := 0;
  IdxLoad;
  If IdxAnyConflict Then
  Begin
    ErrLn('error: Merging is not possible because you have unmerged files.');
    ErrLn('hint: Fix them up in the work tree, and then use ''git add/rm <file>''');
    ErrLn('hint: as appropriate to mark resolution and make a commit.');
    ErrLn('fatal: Exiting because of an unresolved conflict.');
    Quit(128);
  End;
  FlatInit(UL);
  UnionPaths(UL, BT, OT, False);
  For I := 0 To TT.N - 1 Do FlatAdd(UL, TT.E^[I].Path);
  FlatSort(UL);
  KI := 0;
  For I := 0 To UL.N - 1 Do
    If (KI = 0) Or (UL.E^[KI - 1].Path <> UL.E^[I].Path) Then
    Begin
      UL.E^[KI] := UL.E^[I]; Inc(KI);
    End;
  UL.N := KI;
  { verification : modifications locales sur les chemins touches }
  ErrLoc.N := 0; ErrUnt.N := 0;
  For I := 0 To UL.N - 1 Do
  Begin
    P := UL.E^[I].Path;
    KB := FlatFind(BT, P); KO := FlatFind(OT, P); KT := FlatFind(TT, P);
    KI := IdxFind(P);
    { l'index doit correspondre a HEAD }
    If Not IdxSame(KI, OT, KO) Then
    Begin
      FlatAdd(ErrLoc, P); Continue;
    End;
    Change := Not EntSame(OT, KO, TT, KT) And Not EntSame(BT, KB, TT, KT);
    If Not Change Then Continue;
    If (KI >= 0) And WorkDirty(P) Then FlatAdd(ErrLoc, P)
    Else If (KI < 0) And (KT >= 0) And UntrackedClash(P, TT.E^[KT].Sha) Then FlatAdd(ErrUnt, P);
  End;
  If ErrLoc.N > 0 Then
  Begin
    ListErrors(ErrLoc, 'Your local changes to the following files would be overwritten by merge:',
      'Please commit your changes or stash them before you merge.');
    If ErrUnt.N = 0 Then ErrLn('Aborting');
  End;
  If ErrUnt.N > 0 Then
  Begin
    ListErrors(ErrUnt, 'The following untracked working tree files would be overwritten by merge:',
      'Please move or remove them before you merge.');
    ErrLn('Aborting');
  End;
  If (ErrLoc.N > 0) Or (ErrUnt.N > 0) Then
  Begin
    FlatFree(UL); Exit;
  End;
  For I := 0 To UL.N - 1 Do
  Begin
    P := UL.E^[I].Path;
    KB := FlatFind(BT, P); KO := FlatFind(OT, P); KT := FlatFind(TT, P);
    If EntSame(OT, KO, TT, KT) Then Continue;
    If EntSame(BT, KB, OT, KO) Then
    Begin
      { seul eux ont change }
      If KT < 0 Then
      Begin
        IdxRemove(P); RemoveWorkFile(P);
      End
      Else If Not CheckoutFile(P, TT.E^[KT].Sha, TT.E^[KT].Mode) Then
        ErrorMsg('unable to write file ' + U(P));
      Continue;
    End;
    If EntSame(BT, KB, TT, KT) Then Continue;          { seul nous }
    { les deux ont change }
    If KB >= 0 Then
    Begin
      HB := BT.E^[KB].Sha; MB := BT.E^[KB].Mode;
    End
    Else
    Begin
      HB := ShaZero; MB := 0;
    End;
    If KO >= 0 Then
    Begin
      HO := OT.E^[KO].Sha; MO := OT.E^[KO].Mode;
    End
    Else
    Begin
      HO := ShaZero; MO := 0;
    End;
    If KT >= 0 Then
    Begin
      HT := TT.E^[KT].Sha; MT := TT.E^[KT].Mode;
    End
    Else
    Begin
      HT := ShaZero; MT := 0;
    End;
    If (KO < 0) Or (KT < 0) Then
    Begin
      { modifie d'un cote, supprime de l'autre }
      If (KO < 0) And (MgFavor = 1) Then
      Begin
        Continue;
      End;
      If (KT < 0) And (MgFavor = 2) Then
      Begin
        IdxRemove(P); RemoveWorkFile(P); Continue;
      End;
      Inc(MgConflicts); FlatAdd(MgConfL, P);
      IdxRemove(P);
      IdxSetStage(P, 1, HB, MB);
      If KO < 0 Then
      Begin
        MgSay('CONFLICT (modify/delete): ' + U(P) + ' deleted in ' + MgNameO + ' and modified in ' + MgNameT +
          '.  Version ' + MgNameT + ' of ' + U(P) + ' left in tree.');
        IdxSetStage(P, 3, HT, MT);
        If Not WriteWorkOnly(P, HT, MT) Then ErrorMsg('unable to write file ' + U(P));
      End
      Else
      Begin
        MgSay('CONFLICT (modify/delete): ' + U(P) + ' deleted in ' + MgNameT + ' and modified in ' + MgNameO +
          '.  Version ' + MgNameO + ' of ' + U(P) + ' left in tree.');
        IdxSetStage(P, 2, HO, MO);
      End;
      IdxDirty := True;
      Continue;
    End;
    { contenu des deux cotes }
    If (MO = $E000) Or (MT = $E000) Then
    Begin
      MgSay('Failed to merge submodule ' + U(P));
      MgSay('CONFLICT (submodule): Merge conflict in ' + U(P));
      Inc(MgConflicts); FlatAdd(MgConfL, P);
      IdxRemove(P);
      If KB >= 0 Then IdxSetStage(P, 1, HB, MB);
      IdxSetStage(P, 2, HO, MO); IdxSetStage(P, 3, HT, MT);
      IdxDirty := True;
      Continue;
    End;
    { mode : celui qui a change }
    M := MO;
    If (MO = MB) And (MT <> MB) Then M := MT;
    If ShaEq(HO, HT) Then
    Begin
      If Not CheckoutFile(P, HO, M) Then ErrorMsg('unable to write file ' + U(P));
      Continue;
    End;
    MgSay('Auto-merging ' + U(P));
    If Not MergeContent(P, HB, HO, HT, Res, Clean, Bin) Then
    Begin
      ErrorMsg('unable to read object for ' + U(P));
      Clean := False; Bin := True; Res := HO;
    End;
    If Clean Then
    Begin
      If Not CheckoutFile(P, Res, M) Then ErrorMsg('unable to write file ' + U(P));
    End
    Else
    Begin
      If Bin Then
        MgSay('warning: Cannot merge binary files: ' + U(P) + ' (' + MgNameO + ' vs. ' + MgNameT + ')');
      If KB >= 0 Then MgSay('CONFLICT (content): Merge conflict in ' + U(P))
      Else MgSay('CONFLICT (add/add): Merge conflict in ' + U(P));
      Inc(MgConflicts); FlatAdd(MgConfL, P);
      If Not WriteWorkOnly(P, Res, M) Then ErrorMsg('unable to write file ' + U(P));
      IdxRemove(P);
      If KB >= 0 Then IdxSetStage(P, 1, HB, MB);
      IdxSetStage(P, 2, HO, MO); IdxSetStage(P, 3, HT, MT);
      IdxDirty := True;
    End;
  End;
  IdxSave;
  FlatFree(UL);
  MergeTrees := True;
End;

{ fusion de commits : base B (zero : aucune), nous O, eux T }
Function MergeCommits(Const B, O, T : TSha) : Boolean;
Var BT, OT, TT : TFlat;
Begin
  FlatInit(BT); FlatInit(OT); FlatInit(TT);
  If Not ShaIsZero(B) Then If Not CommitFlat(B, BT) Then BT.N := 0;
  If Not ShaIsZero(O) Then If Not CommitFlat(O, OT) Then OT.N := 0;
  If Not CommitFlat(T, TT) Then Die('unable to read tree of ' + ShaHex(T));
  MergeCommits := MergeTrees(BT, OT, TT);
  FlatFree(BT); FlatFree(OT); FlatFree(TT);
End;

{ arbre d'un commit en liste plate (meurt si illisible) }
Procedure FlatOf(Const H : TSha; Var F : TFlat);
Begin
  F.N := 0;
  If ShaIsZero(H) Then Exit;
  If Not CommitFlat(H, F) Then Die('unable to read tree (' + ShaHex(H) + ')');
End;

{ passe de HEAD au commit H (Force : reset --hard) }
Function CheckoutCommit(Const H : TSha; Force : Boolean; Const Op : String) : Boolean;
Var A, B : TFlat;
Begin
  FlatInit(A); FlatInit(B);
  LoadHeadTree;
  FlatCopy(A, HeadT);
  FlatOf(H, B);
  CheckoutCommit := SwitchTrees(A, B, Force, Op);
  FlatFree(A); FlatFree(B);
End;

{ ==================================================================== }
{ Avance / retard par rapport a l'amont                                 }
{ ==================================================================== }

{ nombre de commits de A absents de B }
Function CountOnly(Const A, B : TSha) : LongInt;
Begin
  RvReset;
  ListAdd(RvInc, A);
  If Not ShaIsZero(B) Then ListAdd(RvExc, B);
  RvWalk;
  CountOnly := RvN;
  NdClear(NfSeen Or NfUnint Or NfAdded);
End;

Procedure AheadBehind(Const A, B : TSha; Var Ahead, Behind : LongInt);
Begin
  Ahead := CountOnly(A, B);
  Behind := CountOnly(B, A);
End;

{ lignes "Your branch is ..." ; Short : forme [ahead 1, behind 2] }
Function TrackInfo(Const Branch : String; Var Lines : TFlat; Var ShortS, UpName : String) : Boolean;
Var Up : String; H, U : TSha; A, B : LongInt; S : String;
Begin
  TrackInfo := False;
  Lines.N := 0; ShortS := ''; UpName := '';
  Up := UpstreamOf(Branch);
  If Up = '' Then Exit;
  UpName := ShortRef(Up);
  TrackInfo := True;
  If Not RefRead(Up, U) Then
  Begin
    FlatAdd(Lines, 'Your branch is based on ''' + UpName + ''', but the upstream is gone.');
    FlatAdd(Lines, '  (use "git branch --unset-upstream" to fixup)');
    ShortS := '[gone]';
    Exit;
  End;
  If Not RefRead('refs/heads/' + Branch, H) Then Exit;
  AheadBehind(H, U, A, B);
  If (A = 0) And (B = 0) Then
    FlatAdd(Lines, 'Your branch is up to date with ''' + UpName + '''.')
  Else If B = 0 Then
  Begin
    FlatAdd(Lines, 'Your branch is ahead of ''' + UpName + ''' by ' + Plural(A, 'commit', 'commits') + '.');
    FlatAdd(Lines, '  (use "git push" to publish your local commits)');
    ShortS := '[ahead ' + IStr(A) + ']';
  End
  Else If A = 0 Then
  Begin
    FlatAdd(Lines, 'Your branch is behind ''' + UpName + ''' by ' + Plural(B, 'commit', 'commits') + ', and can be fast-forwarded.');
    FlatAdd(Lines, '  (use "git pull" to update your local branch)');
    ShortS := '[behind ' + IStr(B) + ']';
  End
  Else
  Begin
    FlatAdd(Lines, 'Your branch and ''' + UpName + ''' have diverged,');
    FlatAdd(Lines, 'and have ' + IStr(A) + ' and ' + IStr(B) + ' different commits each, respectively.');
    FlatAdd(Lines, '  (use "git pull" if you want to integrate the remote branch with yours)');
    ShortS := '[ahead ' + IStr(A) + ', behind ' + IStr(B) + ']';
  End;
End;

{ ==================================================================== }
{ git status                                                            }
{ ==================================================================== }

Var
  StShort, StPorcelain, StBranch, StShowUntracked, StNoColor : Boolean;
  StUntrackedMode : String;            { no normal all }
  StIgnoredShow, StNul : Boolean;
  StCommentPfx : String;               { '# ' dans le modele de message }

Procedure StLine(Const S : String);
Begin
  If StCommentPfx <> '' Then
  Begin
    If S = '' Then OutLn('#') Else OutLn(StCommentPfx + S);
  End
  Else OutLn(S);
End;

Function StLabel(C : Char) : String;
Begin
  Case C Of
    'A' : StLabel := 'new file:   ';
    'M' : StLabel := 'modified:   ';
    'D' : StLabel := 'deleted:    ';
    'R' : StLabel := 'renamed:    ';
    'T' : StLabel := 'typechange: ';
    'C' : StLabel := 'copied:     ';
  Else
    StLabel := 'unknown:    ';
  End;
End;

Function UnmergedLabel(Bits : LongInt) : String;
Var S : String;
Begin
  Case Bits Of
    7 : S := 'both modified:';
    6 : S := 'both added:';
    3 : S := 'deleted by them:';
    5 : S := 'deleted by us:';
    1 : S := 'both deleted:';
    2 : S := 'added by us:';
    4 : S := 'added by them:';
  Else
    S := 'both modified:';
  End;
  UnmergedLabel := PadR(S, 17);
End;

Function StPath(Const P : String) : String;
Begin
  StPath := U(QPath(RelShow(P)));
End;

{ etat d'une operation en cours (fusion, rebase...) }
Function MergeActive : Boolean;
Begin
  MergeActive := FileExist(GitPath('MERGE_HEAD'));
End;

Function RebaseDir : String;
Begin
  If DirExist(GitPath('rebase-merge')) Then RebaseDir := GitPath('rebase-merge')
  Else If DirExist(GitPath('rebase-apply')) Then RebaseDir := GitPath('rebase-apply')
  Else RebaseDir := '';
End;

Function FileFirst(Const Path : String) : String;
Var B : TBuf; S : String;
Begin
  BufInit(B);
  S := '';
  If FileLoad(Path, B) Then S := TrimS(FirstLine(B));
  BufFree(B);
  FileFirst := S;
End;

Function ShortHex(Const S : String) : String;
Var H : TSha; R : String;
Begin
  If ShaParse(S, H) Then R := Short(H) Else R := S;
  ShortHex := R;
End;

{ "HEAD detached at X" / "HEAD detached from X" d'apres le journal }
Function DetachName(Const H : TSha) : String;
Var I : LongInt; S, R : String; X : TSha;
Begin
  S := '';
  RlLoad('HEAD');
  For I := 0 To RlN - 1 Do
    If StartsWith(Rl^[I].Msg, 'checkout: moving from ') Then
    Begin
      S := Rl^[I].Msg;
      S := Copy(S, Pos(' to ', S) + 4, 255);
      Break;
    End;
  If S = '' Then R := 'HEAD detached at ' + Short(H)
  Else
  Begin
    If (Length(S) = 40) And IsHex(S) Then S := ShortHex(S);
    If RevParse(S, X) And ToCommit(X) And ShaEq(X, H) Then R := 'HEAD detached at ' + S
    Else R := 'HEAD detached from ' + S;
  End;
  DetachName := R;
End;

Procedure StatusLong;
Var I, K, J : LongInt; Br, S, P, Up : String; L : TFlat; H : TSha; Any, Unt : Boolean;
    StagedC, Col : String; ShortS : String;
Begin
  FlatInit(L);
  Br := HeadBranch;
  If HeadRef = '' Then
  Begin
    If RefRead('HEAD', H) Then
    Begin
      S := DetachName(H);
      StLine(Clr(CRed, S));
    End
    Else StLine('Not currently on any branch.');
  End
  Else StLine('On branch ' + U(Br));
  { operations en cours }
  If RebaseDir <> '' Then
  Begin
    S := ShortRef(FileFirst(RebaseDir + '\head-name'));
    P := ShortHex(FileFirst(RebaseDir + '\onto'));
    If StUnmerged.N > 0 Then
    Begin
      StLine('You are currently rebasing branch ''' + S + ''' on ''' + P + '''.');
      StLine('  (fix conflicts and then run "git rebase --continue")');
      StLine('  (use "git rebase --skip" to skip this patch)');
      StLine('  (use "git rebase --abort" to check out the original branch)');
    End
    Else
    Begin
      StLine('You are currently rebasing branch ''' + S + ''' on ''' + P + '''.');
      StLine('  (all conflicts fixed: run "git rebase --continue")');
    End;
    StLine('');
  End
  Else If MergeActive Then
  Begin
    If StUnmerged.N > 0 Then
    Begin
      StLine('You have unmerged paths.');
      StLine('  (fix conflicts and run "git commit")');
      StLine('  (use "git merge --abort" to abort the merge)');
    End
    Else
    Begin
      StLine('All conflicts fixed but you are still merging.');
      StLine('  (use "git commit" to conclude merge)');
    End;
    StLine('');
  End
  Else If FileExist(GitPath('CHERRY_PICK_HEAD')) Then
  Begin
    StLine('You are currently cherry-picking commit ' + ShortHex(FileFirst(GitPath('CHERRY_PICK_HEAD'))) + '.');
    If StUnmerged.N > 0 Then StLine('  (fix conflicts and run "git cherry-pick --continue")')
    Else StLine('  (all conflicts fixed: run "git cherry-pick --continue")');
    StLine('  (use "git cherry-pick --skip" to skip this patch)');
    StLine('  (use "git cherry-pick --abort" to cancel the cherry-pick operation)');
    StLine('');
  End
  Else If FileExist(GitPath('REVERT_HEAD')) Then
  Begin
    StLine('You are currently reverting commit ' + ShortHex(FileFirst(GitPath('REVERT_HEAD'))) + '.');
    If StUnmerged.N > 0 Then StLine('  (fix conflicts and run "git revert --continue")')
    Else StLine('  (all conflicts fixed: run "git revert --continue")');
    StLine('  (use "git revert --skip" to skip this patch)');
    StLine('  (use "git revert --abort" to cancel the revert operation)');
    StLine('');
  End;
  If FileExist(GitPath('BISECT_START')) Then
  Begin
    StLine('You are currently bisecting, started from branch ''' + FileFirst(GitPath('BISECT_START')) + '''.');
    StLine('  (use "git bisect reset" to get back to the original branch)');
    StLine('');
  End;
  If (Br <> '') And (HeadRef <> '') And HaveHead Then
    If TrackInfo(Br, L, ShortS, Up) Then
    Begin
      For I := 0 To L.N - 1 Do StLine(L.E^[I].Path);
      StLine('');
    End;
  If Not HaveHead Then
  Begin
    StLine('No commits yet');
    StLine('');
  End;
  If StStaged.N > 0 Then
  Begin
    StLine('Changes to be committed:');
    If StCommentPfx = '' Then
    Begin
      If HaveHead Then StLine('  (use "git restore --staged <file>..." to unstage)')
      Else StLine('  (use "git rm --cached <file>..." to unstage)');
    End;
    For I := 0 To StStaged.N - 1 Do
    Begin
      If Chr(StStaged.E^[I].Flag) = 'R' Then
        P := StPath(DpOld(StStaged.E^[I])) + ' -> ' + StPath(DpNew(StStaged.E^[I]))
      Else P := StPath(StStaged.E^[I].Path);
      StLine(#9 + Clr(CGreen, StLabel(Chr(StStaged.E^[I].Flag)) + P));
    End;
    StLine('');
  End;
  If StUnmerged.N > 0 Then
  Begin
    StLine('Unmerged paths:');
    If StCommentPfx = '' Then
    Begin
      If HaveHead And Not MergeActive And (RebaseDir = '') Then StLine('  (use "git restore --staged <file>..." to unstage)');
      StLine('  (use "git add <file>..." to mark resolution)');
    End;
    For I := 0 To StUnmerged.N - 1 Do
      StLine(#9 + Clr(CRed, UnmergedLabel(StUnmerged.E^[I].Flag) + StPath(StUnmerged.E^[I].Path)));
    StLine('');
  End;
  If StUnstaged.N > 0 Then
  Begin
    StLine('Changes not staged for commit:');
    If StCommentPfx = '' Then
    Begin
      Any := False;
      For I := 0 To StUnstaged.N - 1 Do If Chr(StUnstaged.E^[I].Flag) = 'D' Then Any := True;
      If Any Then StLine('  (use "git add/rm <file>..." to update what will be committed)')
      Else StLine('  (use "git add <file>..." to update what will be committed)');
      StLine('  (use "git restore <file>..." to discard changes in working directory)');
    End;
    For I := 0 To StUnstaged.N - 1 Do
      StLine(#9 + Clr(CRed, StLabel(Chr(StUnstaged.E^[I].Flag)) + StPath(StUnstaged.E^[I].Path)));
    StLine('');
  End;
  Unt := (StUntrackedMode <> 'no') And (StUntracked.N > 0);
  If Unt Then
  Begin
    StLine('Untracked files:');
    If StCommentPfx = '' Then StLine('  (use "git add <file>..." to include in what will be committed)');
    For I := 0 To StUntracked.N - 1 Do StLine(#9 + Clr(CRed, StPath(StUntracked.E^[I].Path)));
    StLine('');
  End;
  If StIgnoredShow And (StIgnored.N > 0) Then
  Begin
    StLine('Ignored files:');
    StLine('  (use "git add -f <file>..." to include in what will be committed)');
    For I := 0 To StIgnored.N - 1 Do StLine(#9 + Clr(CRed, StPath(StIgnored.E^[I].Path)));
    StLine('');
  End;
  If StCommentPfx <> '' Then
  Begin
    FlatFree(L); Exit;
  End;
  If (StStaged.N = 0) And (StUnmerged.N = 0) Then
  Begin
    If StUnstaged.N > 0 Then
      StLine('no changes added to commit (use "git add" and/or "git commit -a")')
    Else If Unt Then
      StLine('nothing added to commit but untracked files present (use "git add" to track)')
    Else If Not HaveHead And (Idx.N = 0) Then
      StLine('nothing to commit (create/copy files and use "git add" to track)')
    Else If StUntrackedMode = 'no' Then
      StLine('nothing to commit (use -u to show untracked files)')
    Else StLine('nothing to commit, working tree clean');
  End;
  FlatFree(L);
End;

{ code X d'un chemin dans StStaged ; Y dans StUnstaged }
Procedure StatusShort;
Var I, K, J : LongInt; L : TFlat; P, Br, ShortS, Up, X, Y, Line, Sep : String; Lines : TFlat;
Begin
  FlatInit(L); FlatInit(Lines);
  If StNul Then Sep := #0 Else Sep := '';
  If StBranch Then
  Begin
    Br := HeadBranch;
    If HeadRef = '' Then Line := '## HEAD (no branch)'
    Else If Not HaveHead Then Line := '## No commits yet on ' + Br
    Else
    Begin
      Line := '## ' + Clr(CGreen, Br);
      If TrackInfo(Br, Lines, ShortS, Up) Then
      Begin
        Line := Line + '...' + Clr(CRed, Up);
        If ShortS <> '' Then Line := Line + ' ' + ShortS;
      End;
    End;
    If StNul Then
    Begin
      OutS(Line); OutCh(#0);
    End
    Else OutLn(Line);
  End;
  { union des chemins }
  For I := 0 To StStaged.N - 1 Do
  Begin
    K := FlatAdd(L, DpNew(StStaged.E^[I]));
    L.E^[K].Flag := StStaged.E^[I].Flag;
    L.E^[K].Mode := 0;
    L.E^[K].Old := StStaged.E^[I].Old;
    If Chr(StStaged.E^[I].Flag) = 'R' Then L.E^[K].MTime := I + 1;
  End;
  For I := 0 To StUnmerged.N - 1 Do
  Begin
    K := FlatAdd(L, StUnmerged.E^[I].Path);
    L.E^[K].Flag := 1000 + StUnmerged.E^[I].Flag;
  End;
  FlatSort(L);
  For I := 0 To StUnstaged.N - 1 Do
  Begin
    K := FlatFind(L, StUnstaged.E^[I].Path);
    If K < 0 Then
    Begin
      K := FlatAdd(L, StUnstaged.E^[I].Path);
      L.E^[K].Flag := Ord(' ');
      FlatSort(L);
      K := FlatFind(L, StUnstaged.E^[I].Path);
    End;
    L.E^[K].Mode := StUnstaged.E^[I].Flag;
  End;
  For I := 0 To L.N - 1 Do
  Begin
    If L.E^[I].Flag >= 1000 Then
    Begin
      X := UnmergedCode(L.E^[I].Flag - 1000);
      Line := Clr(CRed, X);
    End
    Else
    Begin
      X := Chr(L.E^[I].Flag);
      If L.E^[I].Mode = 0 Then Y := ' ' Else Y := Chr(L.E^[I].Mode);
      Line := '';
      If X <> ' ' Then Line := Clr(CGreen, X) Else Line := ' ';
      If Y <> ' ' Then Line := Line + Clr(CRed, Y) Else Line := Line + ' ';
    End;
    If StPorcelain Then P := L.E^[I].Path Else P := RelShow(L.E^[I].Path);
    If (L.E^[I].MTime > 0) Then
    Begin
      J := L.E^[I].MTime - 1;
      If StPorcelain Then Up := DpOld(StStaged.E^[J]) Else Up := RelShow(DpOld(StStaged.E^[J]));
      If StNul Then
      Begin
        OutS(Line + ' ' + P); OutCh(#0); OutS(Up); OutCh(#0);
      End
      Else OutLn(Line + ' ' + U(QPath(Up)) + ' -> ' + U(QPath(P)));
    End
    Else If StNul Then
    Begin
      OutS(Line + ' ' + P); OutCh(#0);
    End
    Else OutLn(Line + ' ' + U(QPath(P)));
  End;
  If StUntrackedMode <> 'no' Then
    For I := 0 To StUntracked.N - 1 Do
    Begin
      If StPorcelain Then P := StUntracked.E^[I].Path Else P := RelShow(StUntracked.E^[I].Path);
      If StNul Then
      Begin
        OutS('?? ' + P); OutCh(#0);
      End
      Else OutLn(Clr(CRed, '??') + ' ' + U(QPath(P)));
    End;
  If StIgnoredShow Then
    For I := 0 To StIgnored.N - 1 Do
    Begin
      If StPorcelain Then P := StIgnored.E^[I].Path Else P := RelShow(StIgnored.E^[I].Path);
      OutLn(Clr(CRed, '!!') + ' ' + U(QPath(P)));
    End;
  FlatFree(L); FlatFree(Lines);
End;

Procedure StatusRun;
Var Mode : LongInt;
Begin
  If StIgnoredShow Then Mode := 2
  Else If StUntrackedMode = 'no' Then Mode := 0
  Else Mode := 1;
  StatusCompute(Mode);
  If StUntrackedMode <> 'all' Then
  Begin
    CollapseUntracked(StUntracked);
    If StIgnoredShow Then CollapseUntracked(StIgnored);
  End;
  If IdxDirty Then IdxSave;
End;

Procedure CmdStatus;
Var I : LongInt; A : String;
Begin
  NeedWork;
  StShort := False; StPorcelain := False; StBranch := False; StUntrackedMode := 'normal';
  StIgnoredShow := False; StNul := False;
  If CfgB('status.short', False) Then StShort := True;
  If CfgB('status.branch', False) Then StBranch := True;
  StUntrackedMode := CfgS('status.showuntrackedfiles', 'normal');
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-s') Or (A = '--short') Then StShort := True
    Else If (A = '--long') Then StShort := False
    Else If (A = '-b') Or (A = '--branch') Then StBranch := True
    Else If (A = '--no-branch') Then StBranch := False
    Else If StartsWith(A, '--porcelain') Then
    Begin
      StPorcelain := True; StShort := True;
      If (A <> '--porcelain') And (A <> '--porcelain=v1') Then Die('unsupported porcelain version ''' + Copy(A, 13, 10) + '''');
    End
    Else If A = '-z' Then
    Begin
      StNul := True; StPorcelain := True; StShort := True;
    End
    Else If (A = '-u') Or (A = '--untracked-files') Then StUntrackedMode := 'all'
    Else If StartsWith(A, '-u') Then StUntrackedMode := Copy(A, 3, 10)
    Else If StartsWith(A, '--untracked-files=') Then StUntrackedMode := Copy(A, 19, 10)
    Else If (A = '--ignored') Or (A = '--ignored=traditional') Then StIgnoredShow := True
    Else If (A = '-v') Or (A = '--verbose') Or (A = '--no-ahead-behind') Or (A = '--ahead-behind') Then
    Else If (A = '--') Then
    Begin
      Inc(I);
      While I < NArg Do
      Begin
        PsAdd(Arg[I]); Inc(I);
      End;
      Break;
    End
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else PsAdd(A);
    Inc(I);
  End;
  If StUntrackedMode = 'false' Then StUntrackedMode := 'no';
  If StUntrackedMode = 'true' Then StUntrackedMode := 'normal';
  If StPorcelain Then UseColor := False;
  StatusRun;
  If StShort Then StatusShort Else StatusLong;
End;

{ ==================================================================== }
{ git add                                                               }
{ ==================================================================== }

Procedure PsCheckUnused;
Var I : LongInt;
Begin
  For I := 0 To PsN - 1 Do
    If Not PsUsed[I] Then Die('pathspec ''' + PsOrig[I] + ''' did not match any files');
End;

Procedure CmdAdd;
Var I, K : LongInt; A : String; All, Upd, DryRun, Verbose, Force, NoAll, Intent, Refresh, IgnErr : Boolean;
    IgnL : TFlat; P : String; H : TSha; Any, Exact : Boolean;
Begin
  NeedWork;
  All := False; Upd := False; DryRun := False; Verbose := False; Force := False;
  NoAll := False; Intent := False; Refresh := False; IgnErr := False;
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-A') Or (A = '--all') Or (A = '--no-ignore-removal') Then All := True
    Else If (A = '-u') Or (A = '--update') Then Upd := True
    Else If (A = '-n') Or (A = '--dry-run') Then DryRun := True
    Else If (A = '-v') Or (A = '--verbose') Then Verbose := True
    Else If (A = '-f') Or (A = '--force') Then Force := True
    Else If (A = '--no-all') Or (A = '--ignore-removal') Then NoAll := True
    Else If (A = '-N') Or (A = '--intent-to-add') Then Intent := True
    Else If (A = '--refresh') Then Refresh := True
    Else If (A = '--ignore-errors') Or (A = '--ignore-missing') Then IgnErr := True
    Else If (A = '-p') Or (A = '--patch') Or (A = '-i') Or (A = '--interactive') Or (A = '-e') Or (A = '--edit') Then
      Die('interactive add is not supported by Zero Git; use git add <file>')
    Else If StartsWith(A, '--chmod=') Then
    Else If A = '--' Then
    Begin
      Inc(I);
      While I < NArg Do
      Begin
        PsAdd(Arg[I]); Inc(I);
      End;
      Break;
    End
    Else If (A <> '') And (A[1] = '-') And (A <> '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else PsAdd(A);
    Inc(I);
  End;
  If (PsN = 0) And Not All And Not Upd Then
  Begin
    OutLn('Nothing specified, nothing added.');
    If CfgB('advice.addemptypathspec', True) Then
    Begin
      ErrLn('hint: Maybe you wanted to say ''git add .''?');
      ErrLn('hint: Disable this message with "git config advice.addEmptyPathspec false"');
    End;
    Quit(0);
  End;
  IdxLoad;
  ScanIgnored := Force;
  ScanWork;
  FlatInit(IgnL);
  { fichiers du dossier de travail }
  For I := 0 To WorkL.N - 1 Do
  Begin
    P := WorkL.E^[I].Path;
    If WorkL.E^[I].Mode = 1 Then
    Begin
      { depot imbrique non suivi : ajoute comme sous-module }
      If Upd Then Continue;
      Delete(P, Length(P), 1);
      If Not PsMatch(P) Then Continue;
      If DryRun Or Verbose Then OutLn('add ''' + U(P) + '''');
      If Not DryRun Then
      Begin
        Warn('adding embedded git repository: ' + U(P));
        If Not AddFile(P) Then ErrorMsg('unable to add ' + U(P));
      End;
      Continue;
    End;
    If Not PsMatch(P) Then Continue;
    If Upd And (WorkL.E^[I].Flag <> 0) Then Continue;
    If (WorkL.E^[I].Flag = 2) And Not Force Then Continue;
    K := IdxFind(P);
    If (K >= 0) And Not IdxConflicted(P) And Not WorkDirty(P) Then Continue;
    If DryRun Or Verbose Then OutLn('add ''' + U(QPath(P)) + '''');
    If Not DryRun Then
      If Not AddFile(P) Then
      Begin
        ErrorMsg('unable to index file ''' + U(P) + '''');
        If Not IgnErr Then
        Begin
          ErrLn('fatal: adding files failed'); Quit(128);
        End;
      End;
  End;
  { fichiers suivis supprimes }
  If Not NoAll Then
    For I := Idx.N - 1 DownTo 0 Do
    Begin
      If I >= Idx.N Then Continue;
      P := Idx.E^[I].Path;
      If Not PsMatch(P) Then Continue;
      If (Idx.E^[I].Mode = $E000) And DirExist(WorkPath(P)) Then Continue;
      If FlatFind(WorkL, P) >= 0 Then Continue;
      If WorkExists(P) Then Continue;
      If DryRun Or Verbose Then OutLn('remove ''' + U(QPath(P)) + '''');
      If Not DryRun Then IdxRemove(P);
    End;
  { chemins ignores nommes explicitement }
  If Not Force Then
    For K := 0 To PsN - 1 Do
      If Not PsUsed[K] And (PSp[K] <> '') And Not HasWild(PSp[K]) Then
        If WorkExists(PSp[K]) And Ignored(PSp[K], DirExist(WorkPath(PSp[K]))) Then
        Begin
          FlatAdd(IgnL, PsOrig[K]); PsUsed[K] := True;
        End;
  If IgnL.N > 0 Then
  Begin
    ErrLn('The following paths are ignored by one of your .gitignore files:');
    For I := 0 To IgnL.N - 1 Do ErrLn(U(IgnL.E^[I].Path));
    ErrLn('hint: Use -f if you really want to add them.');
    ErrLn('hint: Disable this message with "git config advice.addIgnoredFile false"');
    If Not DryRun Then IdxSave;
    Quit(1);
  End;
  For K := 0 To PsN - 1 Do
    If Not PsUsed[K] Then
    Begin
      { un chemin present et a jour ne correspond a aucun changement }
      If IdxHas(PSp[K]) Or IdxTrackedUnder(PSp[K]) Or (PSp[K] = '') Then PsUsed[K] := True;
    End;
  If Not DryRun And Not IgnErr Then PsCheckUnused;
  If Not DryRun Then IdxSave;
  FlatFree(IgnL);
End;

{ ==================================================================== }
{ git rm                                                                }
{ ==================================================================== }

Procedure CmdRm;
Var I, K, J : LongInt; A, P : String; Force, Cached, Rec, DryRun, IgnUnm, Sparse : Boolean;
    L, E1, E2, E3 : TFlat; H, W : TSha; KH : LongInt; Ok : Boolean;
Begin
  NeedWork;
  Force := False; Cached := False; Rec := False; DryRun := False; IgnUnm := False;
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-f') Or (A = '--force') Then Force := True
    Else If A = '--cached' Then Cached := True
    Else If A = '-r' Then Rec := True
    Else If (A = '-n') Or (A = '--dry-run') Then DryRun := True
    Else If (A = '-q') Or (A = '--quiet') Then Quiet := True
    Else If A = '--ignore-unmatch' Then IgnUnm := True
    Else If (A = '-rf') Or (A = '-fr') Then
    Begin
      Rec := True; Force := True;
    End
    Else If A = '--' Then
    Begin
      Inc(I);
      While I < NArg Do
      Begin
        PsAdd(Arg[I]); Inc(I);
      End;
      Break;
    End
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else PsAdd(A);
    Inc(I);
  End;
  If PsN = 0 Then
  Begin
    ErrLn('usage: git rm [-f | --force] [-n] [-r] [--cached] [--ignore-unmatch]');
    ErrLn('              [--quiet] [--pathspec-from-file=<file> [--pathspec-file-nul]]');
    ErrLn('              [--] [<pathspec>...]');
    Quit(129);
  End;
  IdxLoad;
  LoadHeadTree;
  FlatInit(L); FlatInit(E1); FlatInit(E2); FlatInit(E3);
  For I := 0 To Idx.N - 1 Do
  Begin
    P := Idx.E^[I].Path;
    If (I > 0) And (Idx.E^[I - 1].Path = P) Then Continue;
    If Not PsMatch(P) Then Continue;
    FlatAdd(L, P);
  End;
  { -r requis pour un dossier }
  If Not Rec Then
    For K := 0 To PsN - 1 Do
      If PsUsed[K] And (PSp[K] <> '') And Not IdxHas(PSp[K]) And Not HasWild(PSp[K]) And Not IdxConflicted(PSp[K]) Then
        If IdxTrackedUnder(PSp[K]) Then Die('not removing ''' + PsOrig[K] + ''' recursively without -r');
  For K := 0 To PsN - 1 Do
    If Not PsUsed[K] And Not IgnUnm Then Die('pathspec ''' + PsOrig[K] + ''' did not match any files');
  { verifications }
  If Not Force Then
    For I := 0 To L.N - 1 Do
    Begin
      P := L.E^[I].Path;
      K := IdxFind(P);
      If K < 0 Then Continue;
      KH := FlatFind(HeadT, P);
      Ok := (KH >= 0) And ShaEq(HeadT.E^[KH].Sha, Idx.E^[K].Sha);
      If WorkExists(P) And WorkSha(P, K, W) Then
      Begin
        If Not ShaEq(W, Idx.E^[K].Sha) Then
        Begin
          If Not Ok And (KH >= 0) And Not ShaEq(W, HeadT.E^[KH].Sha) Then FlatAdd(E1, P)
          Else If Not Cached Then FlatAdd(E3, P)
          Else If Not Ok Then FlatAdd(E1, P);
          Continue;
        End;
      End;
      If Not Ok And Not Cached And (KH >= 0) Then FlatAdd(E2, P)
      Else If Not Ok And Not Cached And (KH < 0) Then FlatAdd(E2, P);
    End;
  If (E1.N > 0) Or (E2.N > 0) Or (E3.N > 0) Then
  Begin
    If E1.N > 0 Then
    Begin
      If E1.N = 1 Then ErrLn('error: the following file has staged content different from both the')
      Else ErrLn('error: the following files have staged content different from both the');
      ErrLn('file and the HEAD:');
      For I := 0 To E1.N - 1 Do ErrLn('    ' + U(E1.E^[I].Path));
      ErrLn('(use -f to force removal)');
    End;
    If E2.N > 0 Then
    Begin
      If E2.N = 1 Then ErrLn('error: the following file has changes staged in the index:')
      Else ErrLn('error: the following files have changes staged in the index:');
      For I := 0 To E2.N - 1 Do ErrLn('    ' + U(E2.E^[I].Path));
      ErrLn('(use --cached to keep the file, or -f to force removal)');
    End;
    If E3.N > 0 Then
    Begin
      If E3.N = 1 Then ErrLn('error: the following file has local modifications:')
      Else ErrLn('error: the following files have local modifications:');
      For I := 0 To E3.N - 1 Do ErrLn('    ' + U(E3.E^[I].Path));
      ErrLn('(use --cached to keep the file, or -f to force removal)');
    End;
    Quit(1);
  End;
  For I := 0 To L.N - 1 Do
  Begin
    P := L.E^[I].Path;
    If Not Quiet Then OutLn('rm ''' + U(QPath(P)) + '''');
    If DryRun Then Continue;
    IdxRemove(P);
    If Not Cached Then RemoveWorkFile(P);
  End;
  If Not DryRun Then IdxSave;
  FlatFree(L); FlatFree(E1); FlatFree(E2); FlatFree(E3);
End;

{ ==================================================================== }
{ git mv                                                                }
{ ==================================================================== }

Procedure CmdMv;
Var I, K, J, NS : LongInt; A, Dst, S, D, P, NP : String; Force, Skip, DryRun, Verbose, DstDir : Boolean;
    Src : Array[0..63] Of String; E : TFlatE;
Begin
  NeedWork;
  Force := False; Skip := False; DryRun := False; Verbose := False;
  NS := 0;
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-f') Or (A = '--force') Then Force := True
    Else If A = '-k' Then Skip := True
    Else If (A = '-n') Or (A = '--dry-run') Then DryRun := True
    Else If (A = '-v') Or (A = '--verbose') Then Verbose := True
    Else If A = '--' Then
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else If NS < 64 Then
    Begin
      Src[NS] := A; Inc(NS);
    End;
    Inc(I);
  End;
  If NS < 2 Then
  Begin
    ErrLn('usage: git mv [<options>] <source>... <destination>');
    Quit(129);
  End;
  Dec(NS);
  Dst := RepoRel(Src[NS]);
  If Dst = '?' Then Die('''' + Src[NS] + ''' is outside repository');
  DstDir := (Dst = '') Or DirExist(WorkPath(Dst));
  If (NS > 1) And Not DstDir Then Die('destination ''' + Src[NS] + ''' is not a directory');
  IdxLoad;
  For J := 0 To NS - 1 Do
  Begin
    S := RepoRel(Src[J]);
    If S = '?' Then Die('''' + Src[J] + ''' is outside repository');
    While (S <> '') And (S[Length(S)] = '/') Do Delete(S, Length(S), 1);
    If DstDir Then
    Begin
      K := Length(S);
      While (K > 0) And (S[K] <> '/') Do Dec(K);
      If Dst = '' Then D := Copy(S, K + 1, 255) Else D := Dst + '/' + Copy(S, K + 1, 255);
    End
    Else D := Dst;
    If Not WorkExists(S) And Not DirExist(WorkPath(S)) Then
    Begin
      If Skip Then Continue;
      Die('bad source, source=' + RelShow(S) + ', destination=' + RelShow(D));
    End;
    If DirExist(WorkPath(S)) And Not IdxHas(S) Then
    Begin
      If Not IdxTrackedUnder(S) Then
      Begin
        If Skip Then Continue;
        Die('source directory is empty, source=' + RelShow(S) + ', destination=' + RelShow(D));
      End;
      If WorkExists(D) And Not DirExist(WorkPath(D)) Then
        Die('destination already exists, source=' + RelShow(S) + ', destination=' + RelShow(D));
      If Verbose Or DryRun Then OutLn('Renaming ' + U(RelShow(S)) + ' to ' + U(RelShow(D)));
      If DryRun Then Continue;
      MkDirs(ParentOf(WorkPath(D)));
      If Not FileRen(WorkPath(S), WorkPath(D)) Then Die('renaming ''' + S + ''' failed: Permission denied');
      I := 0;
      While I < Idx.N Do
      Begin
        P := Idx.E^[I].Path;
        If Copy(P, 1, Length(S) + 1) = S + '/' Then
        Begin
          E := Idx.E^[I];
          NP := D + Copy(P, Length(S) + 1, 255);
          IdxRemove(P);
          IdxSet(NP, E.Sha, E.Mode, E.Size, E.MTime);
          I := 0;
          Continue;
        End;
        Inc(I);
      End;
      Continue;
    End;
    K := IdxFind(S);
    If K < 0 Then
    Begin
      If Skip Then Continue;
      Die('not under version control, source=' + RelShow(S) + ', destination=' + RelShow(D));
    End;
    If IdxConflicted(S) Then Die('conflicted, source=' + RelShow(S) + ', destination=' + RelShow(D));
    If WorkExists(D) And Not Force Then
    Begin
      If Skip Then Continue;
      Die('destination exists, source=' + RelShow(S) + ', destination=' + RelShow(D));
    End;
    If Verbose Or DryRun Then OutLn('Renaming ' + U(RelShow(S)) + ' to ' + U(RelShow(D)));
    If DryRun Then Continue;
    E := Idx.E^[K];
    MkDirs(ParentOf(WorkPath(D)));
    If Not FileRen(WorkPath(S), WorkPath(D)) Then Die('renaming ''' + S + ''' failed: Permission denied');
    RmEmptyDirs(S);
    IdxRemove(S);
    IdxSet(D, E.Sha, E.Mode, E.Size, E.MTime);
  End;
  If Not DryRun Then IdxSave;
End;

{ ==================================================================== }
{ git init                                                              }
{ ==================================================================== }

{ chemin affiche a la facon de git pour Windows : C:/dossier/.git/ }
Function GitShowPath(Const P : String) : String;
Var R : String; I : LongInt;
Begin
  R := P;
  For I := 1 To Length(R) Do If R[I] = '\' Then R[I] := '/';
  If (R <> '') And (R[Length(R)] <> '/') Then R := R + '/';
  GitShowPath := R;
End;

{ cree la structure d'un depot dans G (dossier .git ou depot nu) }
Function InitStructure(Const G, Branch : String; Bare : Boolean; Var Re : Boolean) : Boolean;
Var S, OldGit, OldCom : String;
Begin
  InitStructure := False;
  Re := FileExist(G + '\HEAD');
  MkDirs(G + '\objects\pack');
  MkDirs(G + '\objects\info');
  MkDirs(G + '\refs\heads');
  MkDirs(G + '\refs\tags');
  MkDirs(G + '\info');
  MkDirs(G + '\hooks');
  If Not DirExist(G + '\objects') Then Exit;
  If Not FileExist(G + '\config') Then
  Begin
    S := '[core]'#10#9'repositoryformatversion = 0'#10#9'filemode = false'#10;
    If Bare Then S := S + #9'bare = true'#10
    Else S := S + #9'bare = false'#10#9'logallrefupdates = true'#10;
    S := S + #9'symlinks = false'#10#9'ignorecase = true'#10;
    If Not FileSaveStr(G + '\config', S) Then Exit;
  End;
  If Not FileExist(G + '\description') Then
    If FileSaveStr(G + '\description', 'Unnamed repository; edit this file ''description'' to name the repository.'#10) Then ;
  If Not FileExist(G + '\info\exclude') Then
    If FileSaveStr(G + '\info\exclude', '# git ls-files --others --exclude-from=.git/info/exclude'#10 +
      '# Lines that start with ''#'' are comments.'#10 +
      '# For a project mostly in C, the following would be a good set of'#10 +
      '# exclude patterns (uncomment them if you want to use them):'#10 +
      '# *.[oa]'#10'# *~'#10) Then ;
  If Not Re Then
    If Not FileSaveStr(G + '\HEAD', 'ref: refs/heads/' + Branch + #10) Then Exit;
  InitStructure := True;
End;

Procedure InitHint;
Begin
  If CfgHas('init.defaultbranch') Or Not CfgB('advice.defaultbranchname', True) Then Exit;
  ErrLn('hint: Using ''master'' as the name for the initial branch. This default branch name');
  ErrLn('hint: is subject to change. To configure the initial branch name to use in all');
  ErrLn('hint: of your new repositories, which will suppress this warning, call:');
  ErrLn('hint:');
  ErrLn('hint: '#9'git config --global init.defaultBranch <name>');
  ErrLn('hint:');
  ErrLn('hint: Names commonly chosen instead of ''master'' are ''main'', ''trunk'' and');
  ErrLn('hint: ''development''. The just-created branch can be renamed via this command:');
  ErrLn('hint:');
  ErrLn('hint: '#9'git branch -m <name>');
End;

{ initialise un depot (utilise par init et clone) ; Dir absolu }
Function DoInit(Const Dir, Branch0 : String; Bare, Q : Boolean) : Boolean;
Var G, Br : String; Re : Boolean;
Begin
  DoInit := False;
  Br := Branch0;
  If Br = '' Then Br := CfgS('init.defaultbranch', '');
  If Br = '' Then
  Begin
    Br := 'master';
    If Not Q Then InitHint;
  End;
  MkDirs(Dir);
  If Not DirExist(Dir) Then
  Begin
    ErrLn('fatal: cannot mkdir ' + Dir + ': No such file or directory');
    Exit;
  End;
  If Bare Then G := Dir
  Else If Length(Dir) = 2 Then G := Dir + '\.git'
  Else G := Dir + '\.git';
  If Not InitStructure(G, Br, Bare, Re) Then
  Begin
    ErrLn('fatal: could not create work tree dir ''' + Dir + '''');
    Exit;
  End;
  GitDir := G; ComDir := G;
  If Bare Then WorkDir := '' Else WorkDir := Dir;
  IsBare := Bare; HaveRepo := True;
  PacksRead := False; PackN := 0;
  CfgReload;
  If Not Q Then
  Begin
    If Re Then OutLn('Reinitialized existing Git repository in ' + GitShowPath(G))
    Else OutLn('Initialized empty Git repository in ' + GitShowPath(G));
  End;
  DoInit := True;
End;

Procedure CmdInit;
Var I : LongInt; A, Dir, Br : String; Bare, Q : Boolean;
Begin
  Bare := False; Q := Quiet; Br := ''; Dir := '';
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If A = '--bare' Then Bare := True
    Else If (A = '-q') Or (A = '--quiet') Then Q := True
    Else If (A = '-b') And (I + 1 < NArg) Then
    Begin
      Br := Arg[I + 1]; Inc(I);
    End
    Else If StartsWith(A, '--initial-branch=') Then Br := Copy(A, 18, 255)
    Else If StartsWith(A, '--template=') Or StartsWith(A, '--shared') Or StartsWith(A, '--object-format=') Then
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else Dir := A;
    Inc(I);
  End;
  If Dir = '' Then Dir := CwdAbs Else Dir := AbsPath(Dir);
  If (Length(Dir) = 3) And (Dir[3] = '\') Then Dir := Copy(Dir, 1, 2);
  If Not DoInit(Dir, Br, Bare, Q) Then Quit(128);
End;

{ ==================================================================== }
{ git commit                                                            }
{ ==================================================================== }

Function BufFromFile(Const Path : String; Var B : TBuf) : Boolean;
Begin
  B.N := 0;
  BufFromFile := FileLoad(Path, B);
End;

{ entree standard complete }
Procedure ReadStdin(Var B : TBuf);
Var Buf : Array[0..4095] Of Byte; N : LongInt;
Begin
  B.N := 0;
  Repeat
    N := 0;
    If DosRead(0, LongInt(@Buf), 4096, LongInt(@N)) <> 0 Then Break;
    If N <= 0 Then Break;
    BufMem(B, Buf, N);
  Until False;
End;

Procedure RemoveSeqFiles;
Begin
  FileDel(GitPath('MERGE_HEAD'));
  FileDel(GitPath('MERGE_MSG'));
  FileDel(GitPath('MERGE_MODE'));
  FileDel(GitPath('SQUASH_MSG'));
  FileDel(GitPath('CHERRY_PICK_HEAD'));
  FileDel(GitPath('REVERT_HEAD'));
  FileDel(GitPath('AUTO_MERGE'));
End;

{ resume affiche apres un commit : [branche abc1234] sujet + stat }
Procedure CommitSummary(Const H : TSha; Root, Amend : Boolean; Var C : TCI);
Var S, Br : String; P : TSha;
Begin
  Br := HeadBranch;
  If HeadRef = '' Then Br := 'detached HEAD';
  S := '[' + Br;
  If Root Then S := S + ' (root-commit)';
  S := S + ' ' + Short(H) + '] ' + U(C.Summary);
  OutLn(S);
  If Amend And (C.ATime <> C.CTime) Then OutLn(' Date: ' + FmtDate(C.ATime, C.ATz, 'default'));
  If C.PN > 0 Then P := C.Par[0] Else P := ShaZero;
  PsN := 0;
  DqCommits(P, H);
  If DQ.N = 0 Then OutStatSummary(0, 0, 0)
  Else OutStat(True);
  OutSummary;
End;

{ ajoute une ligne de remorque (Signed-off-by...) si absente }
Procedure AddTrailer(Var M : TBuf; Const T : String);
Var P : LongInt; S, Last : String; HasTrailer : Boolean;
Begin
  P := 0; Last := ''; HasTrailer := False;
  While BufLine(M, P, S) Do
  Begin
    If S = T Then Exit;
    If TrimS(S) <> '' Then Last := S;
  End;
  HasTrailer := (Pos(': ', Last) > 1) And (Pos(' ', Copy(Last, 1, Pos(':', Last))) = 0);
  While (M.N > 0) And (M.P^[M.N - 1] = 10) Do Dec(M.N);
  If HasTrailer Then BufStr(M, #10 + T + #10)
  Else BufStr(M, #10#10 + T + #10);
End;

{ modele de message : ligne d'aide et etat en commentaires }
Procedure WriteTemplate(Var M : TBuf; Const Path : String; Merge : Boolean);
Var T : TBuf; SaveO : Boolean; I : LongInt; SaveC : Boolean;
Begin
  BufInit(T);
  BufAppend(T, M, 0, M.N);
  If (T.N > 0) And (T.P^[T.N - 1] <> 10) Then BufByte(T, 10);
  BufStr(T, #10);
  If Merge Then
  Begin
    BufStr(T, '# It looks like you may be committing a merge.'#10);
    BufStr(T, '# If this is not correct, please run'#10);
    BufStr(T, '#'#9'git update-ref -d MERGE_HEAD'#10);
    BufStr(T, '# and try again.'#10'#'#10);
  End;
  BufStr(T, '# Please enter the commit message for your changes. Lines starting'#10);
  BufStr(T, '# with ''#'' will be ignored, and an empty message aborts the commit.'#10'#'#10);
  { etat dans le modele : sortie capturee }
  OutFlush;
  SaveC := UseColor; UseColor := False;
  StCommentPfx := '# ';
  CapOn := True; CapBuf.N := 0;
  StatusLong;
  OutFlush;
  CapOn := False;
  StCommentPfx := '';
  UseColor := SaveC;
  BufAppend(T, CapBuf, 0, CapBuf.N);
  If FileSave(Path, T, 0, T.N) Then ;
  BufFree(T);
End;

Procedure CmdCommit;
Var I, K, KH : LongInt; A, V, Msg1, Cleanup, AuthorOpt, DateOpt, ReuseOpt, FixupOpt : String;
    All, Amend, NoEdit, Edit, AllowEmpty, AllowEmptyMsg, Signoff, DryRun, ResetAuthor, HaveMsg,
    Root, IsMerge, OnlyPaths, NoVerify, Verbose, UseEditor, Short1, Porc : Boolean;
    M, X : TBuf; Tree, H, OldH, PT, RH : TSha; C, OC : TCI; AId, CId, Nm, Ml, Tz, Subj, RefMsg : String;
    T : LongInt; F : TFlat; P : String; Trail : Array[0..15] Of String; NTrail : LongInt;
Begin
  NeedWork;
  NTrail := 0;
  All := False; Amend := False; NoEdit := False; Edit := False; AllowEmpty := False;
  AllowEmptyMsg := False; Signoff := False; DryRun := False; ResetAuthor := False; HaveMsg := False;
  NoVerify := False; Verbose := False; Short1 := False; Porc := False;
  Cleanup := CfgS('commit.cleanup', 'default');
  AuthorOpt := ''; DateOpt := ''; ReuseOpt := ''; FixupOpt := '';
  BufInit(M); BufInit(X);
  UseEditor := False;
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-a') Or (A = '--all') Then All := True
    Else If (A = '-m') Or (A = '--message') Or StartsWith(A, '--message=') Or (StartsWith(A, '-m') And (Length(A) > 2)) Then
    Begin
      If A = '-m' Then
      Begin
        If I + 1 >= NArg Then Die('switch `m'' requires a value');
        V := Arg[I + 1]; Inc(I);
      End
      Else If A = '--message' Then
      Begin
        If I + 1 >= NArg Then Die('option `message'' requires a value');
        V := Arg[I + 1]; Inc(I);
      End
      Else If StartsWith(A, '--message=') Then V := Copy(A, 11, 255)
      Else V := Copy(A, 3, 255);
      If HaveMsg Then BufStr(M, #10);
      BufStr(M, ToUtf8(V) + #10);
      HaveMsg := True;
    End
    Else If (A = '-F') Or (A = '--file') Or StartsWith(A, '--file=') Then
    Begin
      If StartsWith(A, '--file=') Then V := Copy(A, 8, 255)
      Else
      Begin
        If I + 1 >= NArg Then Die('switch `F'' requires a value');
        V := Arg[I + 1]; Inc(I);
      End;
      If V = '-' Then ReadStdin(X)
      Else If Not BufFromFile(AbsPath(V), X) Then Die('could not read log file ''' + V + ''': No such file or directory');
      BufAppend(M, X, 0, X.N);
      HaveMsg := True;
    End
    Else If (A = '-C') Or (A = '-c') Or StartsWith(A, '--reuse-message=') Or StartsWith(A, '--reedit-message=') Then
    Begin
      If (A = '-C') Or (A = '-c') Then
      Begin
        If I + 1 >= NArg Then Die('switch requires a value');
        ReuseOpt := Arg[I + 1]; Inc(I);
      End
      Else ReuseOpt := Copy(A, Pos('=', A) + 1, 255);
      If (A = '-c') Or StartsWith(A, '--reedit') Then Edit := True;
    End
    Else If StartsWith(A, '--fixup=') Or StartsWith(A, '--squash=') Then FixupOpt := A
    Else If A = '--amend' Then Amend := True
    Else If A = '--no-edit' Then NoEdit := True
    Else If (A = '-e') Or (A = '--edit') Then Edit := True
    Else If A = '--allow-empty' Then AllowEmpty := True
    Else If A = '--allow-empty-message' Then AllowEmptyMsg := True
    Else If (A = '-s') Or (A = '--signoff') Then Signoff := True
    Else If A = '--no-signoff' Then Signoff := False
    Else If A = '--dry-run' Then DryRun := True
    Else If A = '--short' Then
    Begin
      DryRun := True; Short1 := True;
    End
    Else If A = '--porcelain' Then
    Begin
      DryRun := True; Porc := True;
    End
    Else If A = '--reset-author' Then ResetAuthor := True
    Else If StartsWith(A, '--author=') Then AuthorOpt := Copy(A, 10, 255)
    Else If (A = '--author') And (I + 1 < NArg) Then
    Begin
      AuthorOpt := Arg[I + 1]; Inc(I);
    End
    Else If StartsWith(A, '--date=') Then DateOpt := Copy(A, 8, 255)
    Else If StartsWith(A, '--cleanup=') Then Cleanup := Copy(A, 11, 20)
    Else If (A = '-q') Or (A = '--quiet') Then Quiet := True
    Else If (A = '-v') Or (A = '--verbose') Then Verbose := True
    Else If (A = '-n') Or (A = '--no-verify') Or (A = '--verify') Or (A = '--no-gpg-sign') Or
            (A = '--status') Or (A = '--no-status') Or (A = '-o') Or (A = '--only') Or
            (A = '-i') Or (A = '--include') Or StartsWith(A, '-S') Or StartsWith(A, '--gpg-sign') Then
    Else If StartsWith(A, '--trailer=') Then
    Begin
      If NTrail < 16 Then
      Begin
        Trail[NTrail] := Copy(A, 11, 255); Inc(NTrail);
      End;
    End
    Else If A = '--' Then
    Begin
      Inc(I);
      While I < NArg Do
      Begin
        PsAdd(Arg[I]); Inc(I);
      End;
      Break;
    End
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else PsAdd(A);
    Inc(I);
  End;
  IdxLoad;
  LoadHeadTree;
  IsMerge := MergeActive;
  If Amend And Not HaveHead Then Die('You have nothing to amend.');
  If Amend And IsMerge Then Die('You are in the middle of a merge -- cannot amend.');
  If All And (PsN > 0) Then Die('paths ''' + PsOrig[0] + ' ...'' with -a does not make sense');
  If IsMerge And (PsN > 0) Then Die('cannot do a partial commit during a merge.');
  { -a : fichiers suivis modifies ou supprimes }
  If All Then
  Begin
    For I := Idx.N - 1 DownTo 0 Do
    Begin
      If I >= Idx.N Then Continue;
      If Idx.E^[I].Flag <> 0 Then Continue;
      P := Idx.E^[I].Path;
      If (Idx.E^[I].Mode = $E000) Then Continue;
      If Not WorkExists(P) Then IdxRemove(P)
      Else If WorkDirty(P) Then
        If Not AddFile(P) Then Die('unable to index file ''' + U(P) + '''');
    End;
    { conflits resolus dans le dossier de travail }
    I := 0;
    While I < Idx.N Do
    Begin
      If Idx.E^[I].Flag <> 0 Then
      Begin
        P := Idx.E^[I].Path;
        If WorkExists(P) Then
        Begin
          If Not AddFile(P) Then Die('unable to index file ''' + U(P) + '''');
        End
        Else IdxRemove(P);
        I := 0; Continue;
      End;
      Inc(I);
    End;
  End;
  { commit de chemins precis (--only) }
  OnlyPaths := PsN > 0;
  If OnlyPaths Then
  Begin
    For I := Idx.N - 1 DownTo 0 Do
    Begin
      If I >= Idx.N Then Continue;
      P := Idx.E^[I].Path;
      If Not PsMatch(P) Then Continue;
      If Not WorkExists(P) Then IdxRemove(P)
      Else If Not AddFile(P) Then Die('unable to index file ''' + U(P) + '''');
    End;
    For K := 0 To PsN - 1 Do
      If Not PsUsed[K] Then
      Begin
        ErrLn('error: pathspec ''' + PsOrig[K] + ''' did not match any file(s) known to git');
        Quit(1);
      End;
  End;
  If IdxAnyConflict Then
  Begin
    If IsMerge Or FileExist(GitPath('CHERRY_PICK_HEAD')) Or FileExist(GitPath('REVERT_HEAD')) Or (RebaseDir <> '') Then
    Begin
      ErrLn('error: Committing is not possible because you have unmerged files.');
      ErrLn('hint: Fix them up in the work tree, and then use ''git add/rm <file>''');
      ErrLn('hint: as appropriate to mark resolution and make a commit.');
      ErrLn('fatal: Exiting because of an unresolved conflict.');
    End
    Else
    Begin
      ErrLn('error: Committing is not possible because you have unmerged files.');
      ErrLn('hint: Fix them up in the work tree, and then use ''git add/rm <file>''');
      ErrLn('hint: as appropriate to mark resolution and make a commit.');
      ErrLn('fatal: Exiting because of an unresolved conflict.');
    End;
    Quit(128);
  End;
  { arbre }
  If OnlyPaths Then
  Begin
    { HEAD + chemins choisis }
    FlatInit(F);
    FlatCopy(F, HeadT);
    For I := 0 To Idx.N - 1 Do
      If PsMatch(Idx.E^[I].Path) Then
      Begin
        K := FlatFind(F, Idx.E^[I].Path);
        If K < 0 Then
        Begin
          K := FlatAdd(F, Idx.E^[I].Path); F.E^[K] := Idx.E^[I]; FlatSort(F);
        End
        Else F.E^[K] := Idx.E^[I];
      End;
    For I := F.N - 1 DownTo 0 Do
      If PsMatch(F.E^[I].Path) And Not IdxHas(F.E^[I].Path) Then
      Begin
        Move(F.E^[I + 1], F.E^[I], (F.N - I - 1) * SizeOf(TFlatE));
        Dec(F.N);
      End;
    If Not TreeFromFlat(F, Tree) Then Die('unable to write tree');
    FlatFree(F);
  End
  Else If Not IdxWriteTree(Tree) Then Die('unable to write new index file');
  IdxSave;
  { parents }
  CommitPN := 0;
  If Amend Then
  Begin
    If Not CiRead(HeadH, OC, X) Then Die('could not parse HEAD commit');
    For I := 0 To OC.PN - 1 Do
    Begin
      CommitPar[CommitPN] := OC.Par[I]; Inc(CommitPN);
    End;
  End
  Else If HaveHead Then
  Begin
    CommitPar[0] := HeadH; CommitPN := 1;
    If IsMerge Then
    Begin
      X.N := 0;
      If FileLoad(GitPath('MERGE_HEAD'), X) Then
      Begin
        K := 0;
        While BufLine(X, K, P) Do
          If (CommitPN < 16) And ShaParse(TrimS(P), H) Then
          Begin
            CommitPar[CommitPN] := H; Inc(CommitPN);
          End;
      End;
    End;
  End;
  Root := CommitPN = 0;
  { rien a valider ? }
  If Not AllowEmpty And Not Amend And Not IsMerge Then
  Begin
    If HaveHead Then
    Begin
      PT := HeadH;
      If ToTree(PT) And ShaEq(PT, Tree) Then
      Begin
        If Not Quiet Then
        Begin
          StatusRun;
          If Short1 Or Porc Then StatusShort Else StatusLong;
        End;
        Quit(1);
      End;
    End
    Else If Idx.N = 0 Then
    Begin
      StatusRun;
      StatusLong;
      Quit(1);
    End;
  End;
  If DryRun Then
  Begin
    StatusRun;
    If Short1 Or Porc Then
    Begin
      StPorcelain := Porc; StatusShort;
    End
    Else StatusLong;
    Quit(0);
  End;
  { message }
  If ReuseOpt <> '' Then
  Begin
    CommitOrDie(ReuseOpt, RH);
    M.N := 0;
    If Not CiRead(RH, OC, M) Then Die('could not lookup commit ' + ReuseOpt);
    HaveMsg := Not Edit;
    If AuthorOpt = '' Then AuthorOpt := OC.AName + ' <' + OC.AMail + '>';
    If DateOpt = '' Then DateOpt := '@' + IStr(OC.ATime) + ' ' + OC.ATz;
  End;
  If FixupOpt <> '' Then
  Begin
    V := Copy(FixupOpt, Pos('=', FixupOpt) + 1, 255);
    CommitOrDie(V, RH);
    X.N := 0;
    If Not CiRead(RH, OC, X) Then Die('could not lookup commit ' + V);
    If StartsWith(FixupOpt, '--fixup=') Then
    Begin
      M.N := 0; BufStr(M, 'fixup! ' + OC.Summary + #10); HaveMsg := True;
    End
    Else
    Begin
      X.N := 0;
      BufStr(X, 'squash! ' + OC.Summary + #10#10);
      BufAppend(X, M, 0, M.N);
      M.N := 0; BufAppend(M, X, 0, X.N);
    End;
  End;
  If Not HaveMsg And Amend Then
  Begin
    M.N := 0;
    If Not CiRead(HeadH, OC, M) Then Die('could not parse HEAD commit');
    HaveMsg := NoEdit;
  End;
  If Not HaveMsg And IsMerge And FileExist(GitPath('MERGE_MSG')) Then
  Begin
    If BufFromFile(GitPath('MERGE_MSG'), M) Then ;
    HaveMsg := NoEdit;
  End
  Else If Not HaveMsg And FileExist(GitPath('SQUASH_MSG')) And (M.N = 0) Then
  Begin
    If BufFromFile(GitPath('SQUASH_MSG'), M) Then ;
  End
  Else If Not HaveMsg And (M.N = 0) And FileExist(GitPath('MERGE_MSG')) Then
  Begin
    If BufFromFile(GitPath('MERGE_MSG'), M) Then ;
    HaveMsg := NoEdit;
  End;
  If Not HaveMsg And (M.N = 0) And (CfgS('commit.template', '') <> '') Then
    If BufFromFile(AbsPath(OsPath(CfgS('commit.template', ''))), M) Then ;
  UseEditor := (Not HaveMsg) Or Edit;
  If NoEdit And Not Edit Then UseEditor := False;
  For K := 0 To NTrail - 1 Do
    If Pos('=', Trail[K]) > 0 Then AddTrailer(M, Copy(Trail[K], 1, Pos('=', Trail[K]) - 1) + ': ' + Copy(Trail[K], Pos('=', Trail[K]) + 1, 255))
    Else AddTrailer(M, Trail[K]);
  If Signoff Then AddTrailer(M, 'Signed-off-by: ' + WhoAmI(True));
  If UseEditor Then
  Begin
    WriteTemplate(M, GitPath('COMMIT_EDITMSG'), IsMerge);
    If Not EditFile(GitPath('COMMIT_EDITMSG')) Then
    Begin
      ErrLn('Please supply the message using either -m or -F option.');
      Quit(1);
    End;
    M.N := 0;
    If BufFromFile(GitPath('COMMIT_EDITMSG'), M) Then ;
    If Cleanup = 'default' Then Cleanup := 'strip';
  End
  Else
  Begin
    If Cleanup = 'default' Then Cleanup := 'whitespace';
    If FileSave(GitPath('COMMIT_EDITMSG'), M, 0, M.N) Then ;
  End;
  CleanMsg(M, Cleanup);
  If (M.N = 0) And Not AllowEmptyMsg Then
  Begin
    ErrLn('Aborting commit due to empty commit message.');
    Quit(1);
  End;
  { identites }
  If AuthorOpt <> '' Then
  Begin
    SplitIdent(AuthorOpt, Nm, Ml, T, Tz);
    If Ml = '' Then Die('--author ''' + AuthorOpt + ''' is not ''Name <email>'' and matches no existing author');
    AId := ToUtf8(Nm) + ' <' + Ml + '> ';
    If DateOpt <> '' Then
    Begin
      If Not ParseDate(DateOpt, T, Tz) Then Die('invalid date format: ' + DateOpt);
      AId := AId + IStr(T) + ' ' + Tz;
    End
    Else AId := AId + IdentDate('GIT_AUTHOR_DATE');
  End
  Else If Amend And Not ResetAuthor Then
  Begin
    AId := OC.AName + ' <' + OC.AMail + '> ' + IStr(OC.ATime) + ' ' + OC.ATz;
    If DateOpt <> '' Then
    Begin
      If Not ParseDate(DateOpt, T, Tz) Then Die('invalid date format: ' + DateOpt);
      AId := OC.AName + ' <' + OC.AMail + '> ' + IStr(T) + ' ' + Tz;
    End;
  End
  Else
  Begin
    AId := AuthorIdent;
    If DateOpt <> '' Then
    Begin
      If Not ParseDate(DateOpt, T, Tz) Then Die('invalid date format: ' + DateOpt);
      AId := WhoAmI(False) + ' ' + IStr(T) + ' ' + Tz;
    End;
  End;
  CId := CommitterIdent;
  If Not MakeCommit(Tree, AId, CId, M, H) Then Die('failed to write commit object');
  Subj := MsgSubject(M);
  If Amend Then RefMsg := 'commit (amend): ' + Subj
  Else If Root Then RefMsg := 'commit (initial): ' + Subj
  Else If IsMerge Then RefMsg := 'commit (merge): ' + Subj
  Else RefMsg := 'commit: ' + Subj;
  If Not UpdateRef('HEAD', H, RefMsg) Then Die('cannot lock ref ''HEAD''');
  RemoveSeqFiles;
  If Not Quiet Then
  Begin
    X.N := 0;
    If CiRead(H, C, X) Then CommitSummary(H, Root, Amend, C);
  End;
  BufFree(M); BufFree(X);
End;

Procedure OutShowTag(Var M : TBuf); Forward;
Procedure ListTreeNames(Const H : TSha); Forward;
Procedure OutPatchNoIndex; Forward;
Function StoreAbs(Const P : String; Var H : TSha) : Boolean; Forward;

Var
  ShlL : TFlat;                        { shortlog : cle #1 sujet }

Procedure ShlAdd(K : LongInt; Var L : TFlat; Const Subj : String);
Var J : LongInt;
Begin
  J := FlatAdd(ShlL, L.E^[K].Path + #1 + Subj);
End;

Procedure ShlOut(Const Key : String);
Var I : LongInt; P : String;
Begin
  P := Key + #1;
  For I := 0 To ShlL.N - 1 Do
    If Copy(ShlL.E^[I].Path, 1, Length(P)) = P Then
      OutLn('      ' + U(Copy(ShlL.E^[I].Path, Length(P) + 1, 255)));
End;

{ ==================================================================== }
{ Arguments : revisions ou chemins                                      }
{ ==================================================================== }

Procedure Ambiguous(Const A : String);
Begin
  ErrLn('fatal: ambiguous argument ''' + A + ''': unknown revision or path not in the working tree.');
  ErrLn('Use ''--'' to separate paths from revisions, like this:');
  ErrLn('''git <command> [<revision>...] -- [<file>...]''');
  Quit(128);
End;

Function PathExistsArg(Const A : String) : Boolean;
Var R : String;
Begin
  PathExistsArg := False;
  If WorkDir = '' Then Exit;
  R := RepoRel(A);
  If R = '?' Then Exit;
  If (R = '') Or WorkExists(R) Or DirExist(WorkPath(R)) Then PathExistsArg := True
  Else
  Begin
    IdxLoad;
    PathExistsArg := IdxHas(R) Or IdxTrackedUnder(R) Or HasWild(A) Or StartsWith(A, ':/');
  End;
End;

Function IsRevSpec(Const A : String) : Boolean;
Var H : TSha; K : LongInt;
Begin
  K := Pos('..', A);
  If K > 0 Then
  Begin
    IsRevSpec := True; Exit;
  End;
  If (A <> '') And (A[1] = '^') Then IsRevSpec := RevParse(Copy(A, 2, 255), H)
  Else IsRevSpec := RevParse(A, H);
End;

{ ==================================================================== }
{ git log                                                               }
{ ==================================================================== }

Procedure DecoAuto;
Var S : String;
Begin
  S := LowStr(CfgS('log.decorate', 'auto'));
  If (S = 'short') Or (S = 'true') Or (S = 'yes') Or (S = '1') Then DecoOn := True
  Else If S = 'full' Then
  Begin
    DecoOn := True; DecoFull := True;
  End
  Else If (S = 'auto') Then DecoOn := OutTty
  Else DecoOn := False;
End;

Procedure LogWalkReflog(Const Spec : String);
Var I, N : LongInt; Ref : String; H : TSha; Full : String;
Begin
  Ref := Spec;
  If Ref = '' Then Ref := 'HEAD';
  If Ref <> 'HEAD' Then
  Begin
    If Not DwimRef(Ref, Full, H) Then Die('ambiguous argument ''' + Spec + '''');
  End
  Else Full := 'HEAD';
  RlLoad(Full);
  LgReflogSel := Ref;
  N := RlN;
  If (RvMax >= 0) And (RvMax < N) Then N := RvMax;
  For I := 0 To N - 1 Do
  Begin
    H := Rl^[I].New;
    If ShaIsZero(H) Then Continue;
    LgShow(H, -1, I);
  End;
End;

Procedure CmdLog(Show, Whatchanged : Boolean);
Var I, K : LongInt; A : String; H, X : TSha; Paths, AnyRev, Follow, WalkRl : Boolean; RlSpec : String;
    TT : LongInt; C : TCI; M, B : TBuf; T : TFlat; Mode : LongInt; PatchExp, NoPatch1 : Boolean;
Begin
  NeedRepo;
  PatchExp := False; NoPatch1 := False;
  RvReset; LgDefaults;
  DecoOn := False; DecoFull := False;
  If Show Then
  Begin
    LgPatch := True; RvNoWalk := True; LgFmt := 'medium';
  End;
  If Whatchanged Then LgNameStatus := True;
  DecoAuto;
  Paths := False; AnyRev := False; WalkRl := False; RlSpec := '';
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If A = '--' Then
    Begin
      Inc(I);
      While I < NArg Do
      Begin
        PsAdd(Arg[I]); Inc(I);
      End;
      Paths := True;
      Break;
    End;
    If (A <> '') And (A[1] = '-') And (A <> '-') Then
    Begin
      If (A = '-p') Or (A = '-u') Or (A = '--patch') Then PatchExp := True;
      If (A = '--stat') Or StartsWith(A, '--stat=') Or (A = '--numstat') Or (A = '--shortstat') Or (A = '--name-only') Or
         (A = '--name-status') Or (A = '--summary') Or (A = '--raw') Or (A = '--dirstat') Then NoPatch1 := True;
      If LgOption(A) Then
      Else If RvOption(I) Then
      Begin
        If (A = '--all') Or (A = '--branches') Or (A = '--tags') Or (A = '--remotes') Then AnyRev := True;
      End
      Else If (A = '-g') Or (A = '--walk-reflogs') Then WalkRl := True
      Else If A = '--follow' Then
      Else If (A = '--color') Or (A = '--color=always') Then UseColor := True
      Else If (A = '--no-color') Or (A = '--color=never') Then UseColor := False
      Else If StartsWith(A, '--color=') Then
      Else If (A = '--no-pager') Or (A = '--source') Or (A = '--full-history') Or (A = '--simplify-merges') Or
              (A = '--no-show-signature') Or (A = '--show-signature') Or (A = '--no-renames') Or
              (A = '-M') Or StartsWith(A, '--find-renames') Or (A = '--no-expand-tabs') Or
              (A = '--cc') Or (A = '-c') Or StartsWith(A, '--diff-merges') Or (A = '--log-size') Then
      Begin
        If (A = '--cc') Or (A = '-c') Or (A = '--diff-merges=on') Or (A = '--diff-merges=m') Then LgMergeDiff := True;
      End
      Else If StartsWith(A, '--abbrev=') Then AbbrevLen := StrToIntDef(Copy(A, 10, 5), 7)
      Else If A = '--parents' Then
      Else Die('unrecognized argument: ' + A);
      Inc(I); Continue;
    End;
    { revision ou chemin }
    If Show And (Pos(':', A) > 0) And Not IsRevSpec(A) Then Die('invalid object name ''' + A + '''.');
    If WalkRl Then
    Begin
      RlSpec := A; AnyRev := True;
    End
    Else If RvArg(A, False) Then AnyRev := True
    Else If Show And RevParse(A, X) Then
    Begin
      ListAdd(RvInc, X); AnyRev := True;
    End
    Else If PathExistsArg(A) Then
    Begin
      While I < NArg Do
      Begin
        If Arg[I] <> '--' Then PsAdd(Arg[I]);
        Inc(I);
      End;
      Paths := True;
      Break;
    End
    Else Ambiguous(A);
    Inc(I);
  End;
  If Show And NoPatch1 And Not PatchExp Then LgPatch := False;
  If PsN > 0 Then RvPaths := True;
  If WalkRl Then
  Begin
    LgReflog := True;
    If LgFmt = 'medium' Then ;
    LogWalkReflog(RlSpec);
    Exit;
  End;
  If Not AnyRev Then
  Begin
    If Not RefRead('HEAD', H) Then
    Begin
      If HeadBranch <> '' Then Die('your current branch ''' + HeadBranch + ''' does not have any commits yet')
      Else Die('bad default revision ''HEAD''');
    End;
    If Show Then ListAdd(RvInc, H)
    Else
    Begin
      X := H;
      If ToCommit(X) Then ListAdd(RvInc, X);
    End;
  End;
  If Show Then
  Begin
    { objets de toute nature }
    BufInit(M);
    For I := 0 To RvInc.N - 1 Do
    Begin
      H := RvInc.H^[I];
      TT := ObjType(H);
      If TT = OtCommit Then LgShow(H, -1, -1)
      Else If TT = OtTag Then
      Begin
        M.N := 0;
        If ReadObject(H, TT, M) Then
        Begin
          K := 0;
          OutShowTag(M);
          X := H;
          If Peel(X) = OtCommit Then
          Begin
            LgFirst := True;
            LgShow(X, -1, -1);
          End;
        End;
      End
      Else If TT = OtTree Then
      Begin
        FlatInit(T);
        OutLn(Clr(CYellow, 'tree ' + ShaHex(H)));
        OutLn('');
        ListTreeNames(H);
        FlatFree(T);
      End
      Else If TT = OtBlob Then
      Begin
        M.N := 0;
        If BlobLoad(H, M) Then
        Begin
          OutMem(M, 0, M.N);
        End;
      End;
      LgFirst := False;
    End;
    BufFree(M);
    Exit;
  End;
  RvWalk;
  If GrOn Then GrReset;
  For I := 0 To RvN - 1 Do
    LgShow(Nd^[RvOut^[I]].Sha, RvOut^[I], -1);
  If (PsN > 0) Then ;
End;

{ en-tete d'une etiquette annotee (git show v1.0) }
Procedure OutShowTag(Var M : TBuf);
Var P, T : LongInt; S, Name, Tagger, Nm, Ml, Tz : String; Body : Boolean;
Begin
  P := 0; Name := ''; Tagger := ''; Body := False;
  While BufLine(M, P, S) Do
  Begin
    If S = '' Then
    Begin
      Body := True; Break;
    End;
    If StartsWith(S, 'tag ') Then Name := Copy(S, 5, 255)
    Else If StartsWith(S, 'tagger ') Then Tagger := Copy(S, 8, 255);
  End;
  OutLn(Clr(CYellow, 'tag ' + U(Name)));
  If Tagger <> '' Then
  Begin
    SplitIdent(Tagger, Nm, Ml, T, Tz);
    OutLn('Tagger: ' + U(Nm) + ' <' + Ml + '>');
    OutLn('Date:   ' + FmtDate(T, Tz, LgDate));
  End;
  OutLn('');
  While BufLine(M, P, S) Do OutLn(U(S));
  OutLn('');
End;

{ noms d'un arbre (git show <arbre>) }
Procedure ListTreeNames(Const H : TSha);
Var B : TBuf; T, P, Q, Md : LongInt; Nm : String;
Begin
  BufInit(B);
  If ReadObject(H, T, B) And (T = OtTree) Then
  Begin
    P := 0;
    While P < B.N Do
    Begin
      Q := P;
      While (Q < B.N) And (B.P^[Q] <> 32) Do Inc(Q);
      Md := OctVal(BufStrAt(B, P, Q - P));
      P := Q + 1; Q := P;
      While (Q < B.N) And (B.P^[Q] <> 0) Do Inc(Q);
      Nm := BufStrAt(B, P, Q - P);
      P := Q + 21;
      If Md = $4000 Then OutLn(U(Nm) + '/') Else OutLn(U(Nm));
    End;
  End;
  BufFree(B);
End;

{ ==================================================================== }
{ git diff                                                              }
{ ==================================================================== }

Var
  DfOutStat, DfOutNumStat, DfOutShortStat, DfOutNameOnly, DfOutNameStatus, DfOutSummary,
  DfOutRaw, DfOutPatch, DfQuiet, DfExitCode, DfReverse, DfNoPatch, DfFullIndex : Boolean;
  DfFilter : String;

Procedure DfDefaults;
Begin
  DfOutStat := False; DfOutNumStat := False; DfOutShortStat := False; DfOutNameOnly := False;
  DfOutNameStatus := False; DfOutSummary := False; DfOutRaw := False; DfOutPatch := False;
  DfQuiet := False; DfExitCode := False; DfReverse := False; DfNoPatch := False; DfFullIndex := False;
  DfFilter := '';
  DiffSrcP := 'a/'; DiffDstP := 'b/';
End;

Function DfOption(Const A : String) : Boolean;
Begin
  DfOption := True;
  If (A = '-p') Or (A = '-u') Or (A = '--patch') Then DfOutPatch := True
  Else If (A = '-s') Or (A = '--no-patch') Then DfNoPatch := True
  Else If StartsWith(A, '--stat') Then DfOutStat := True
  Else If A = '--numstat' Then DfOutNumStat := True
  Else If A = '--shortstat' Then DfOutShortStat := True
  Else If A = '--name-only' Then DfOutNameOnly := True
  Else If A = '--name-status' Then DfOutNameStatus := True
  Else If A = '--summary' Then DfOutSummary := True
  Else If A = '--raw' Then DfOutRaw := True
  Else If A = '--patch-with-stat' Then
  Begin
    DfOutPatch := True; DfOutStat := True;
  End
  Else If A = '--quiet' Then
  Begin
    DfQuiet := True; DfExitCode := True;
  End
  Else If A = '--exit-code' Then DfExitCode := True
  Else If A = '-R' Then DfReverse := True
  Else If A = '--full-index' Then DfFullIndex := True
  Else If StartsWith(A, '--diff-filter=') Then DfFilter := Copy(A, 15, 20)
  Else If StartsWith(A, '-U') Then DfCtxN := StrToIntDef(Copy(A, 3, 10), 3)
  Else If StartsWith(A, '--unified=') Then DfCtxN := StrToIntDef(Copy(A, 11, 10), 3)
  Else If A = '--no-prefix' Then
  Begin
    DiffSrcP := ''; DiffDstP := '';
  End
  Else If StartsWith(A, '--src-prefix=') Then DiffSrcP := Copy(A, 14, 100)
  Else If StartsWith(A, '--dst-prefix=') Then DiffDstP := Copy(A, 14, 100)
  Else If (A = '--color') Or (A = '--color=always') Then UseColor := True
  Else If (A = '--no-color') Or (A = '--color=never') Then UseColor := False
  Else If StartsWith(A, '--color=') Then
  Else If (A = '-M') Or StartsWith(A, '--find-renames') Or (A = '--no-renames') Or (A = '-w') Or
          (A = '--ignore-all-space') Or (A = '-b') Or (A = '--ignore-space-change') Or
          (A = '--minimal') Or (A = '--patience') Or (A = '--histogram') Or (A = '-a') Or (A = '--text') Or
          (A = '--ignore-cr-at-eol') Or StartsWith(A, '--diff-algorithm=') Or (A = '--no-ext-diff') Or
          (A = '--binary') Or (A = '--ignore-submodules') Or StartsWith(A, '--ignore-submodules=') Or
          (A = '--no-pager') Or (A = '--compact-summary') Or StartsWith(A, '--word-diff') Or
          StartsWith(A, '--abbrev') Then
  Else If (A = '-W') Or (A = '--function-context') Then DiffFuncCtx := True
  Else DfOption := False;
End;

{ filtre --diff-filter (lettres majuscules : inclure, minuscules : exclure) }
Procedure DfApplyFilter;
Var I, K : LongInt; C : Char; Keep : Boolean;
Begin
  If DfFilter = '' Then Exit;
  K := 0;
  For I := 0 To DQ.N - 1 Do
  Begin
    C := DpCode(DQ.E^[I]);
    If DfFilter = UpStr(DfFilter) Then Keep := Pos(C, DfFilter) > 0
    Else Keep := Pos(LowStr(C), DfFilter) = 0;
    If Keep Then
    Begin
      DQ.E^[K] := DQ.E^[I]; Inc(K);
    End;
  End;
  DQ.N := K;
End;

Procedure DfSwap;
Var I : LongInt; H : TSha; M : LongInt; C : Char; P : String;
Begin
  For I := 0 To DQ.N - 1 Do
  Begin
    H := DQ.E^[I].Old; DQ.E^[I].Old := DQ.E^[I].Sha; DQ.E^[I].Sha := H;
    M := DQ.E^[I].Size; DQ.E^[I].Size := DQ.E^[I].Mode; DQ.E^[I].Mode := M;
    C := DpCode(DQ.E^[I]);
    If C = 'A' Then C := 'D' Else If C = 'D' Then C := 'A';
    DQ.E^[I].Flag := (DQ.E^[I].Flag And Not 255) Or Ord(C);
    If C = 'R' Then
    Begin
      P := DpOld(DQ.E^[I]) + #1 + DpNew(DQ.E^[I]);
      DQ.E^[I].Path := P;
    End;
    { le fichier de travail passe du cote ancien : non gere (rare) }
    DQ.E^[I].Flag := DQ.E^[I].Flag And Not DfWork;
  End;
End;

{ --raw : :100644 100644 abc... def... M<tab>chemin }
Procedure OutRaw(Full : Boolean);
Var I : LongInt; S, A, B : String; C : Char;
Begin
  For I := 0 To DQ.N - 1 Do
  Begin
    C := DpCode(DQ.E^[I]);
    If C = 'U' Then
    Begin
      OutLn(':000000 000000 ' + Copy(ShaHex(ShaZero), 1, 40) + ' ' + ShaHex(ShaZero) + ' U'#9 + U(QPath(DQ.E^[I].Path)));
      Continue;
    End;
    If Full Or DfFullIndex Then
    Begin
      A := ShaHex(DQ.E^[I].Old); B := ShaHex(DQ.E^[I].Sha);
    End
    Else
    Begin
      A := Copy(ShaHex(DQ.E^[I].Old), 1, AbbrevLen); B := Copy(ShaHex(DQ.E^[I].Sha), 1, AbbrevLen);
    End;
    If (DQ.E^[I].Flag And DfWork) <> 0 Then
    Begin
      If Full Then B := ShaHex(ShaZero) Else B := Copy(ShaHex(ShaZero), 1, AbbrevLen);
    End;
    S := ':' + ModeStr(DQ.E^[I].Size) + ' ' + ModeStr(DQ.E^[I].Mode) + ' ' + A + ' ' + B + ' ';
    If C = 'R' Then S := S + 'R100'#9 + U(QPath(DpOld(DQ.E^[I]))) + #9 + U(QPath(DpNew(DQ.E^[I])))
    Else S := S + C + #9 + U(QPath(DQ.E^[I].Path));
    OutLn(S);
  End;
End;

{ sortie de la file selon les options ; rend vrai s'il y a des differences }
Function DfOutput(DefPatch, FullRaw : Boolean) : Boolean;
Var Any : Boolean;
Begin
  DfApplyFilter;
  If DfReverse Then DfSwap;
  DfOutput := DQ.N > 0;
  If DfQuiet Then Exit;
  Any := DfOutRaw Or DfOutStat Or DfOutNumStat Or DfOutShortStat Or DfOutNameOnly Or DfOutNameStatus Or DfOutSummary;
  If DfOutRaw Then OutRaw(FullRaw);
  If DfOutNumStat Then OutNumStat;
  If DfOutStat Then OutStat(False)
  Else If DfOutShortStat Then OutStat(True);
  If DfOutSummary Then OutSummary;
  If DfOutNameOnly Then OutNameOnly;
  If DfOutNameStatus Then OutNameStatus;
  If DfNoPatch Then Exit;
  If DfOutPatch Or (Not Any And DefPatch) Then
  Begin
    If (DfOutStat Or DfOutNumStat) And (DQ.N > 0) Then OutLn('');
    OutPatch;
  End;
End;

{ git diff --no-index a b }
Procedure DiffNoIndex(Const A, B : String);
Var HA, HB : TSha; K : LongInt; PA, PB : String;
Begin
  If Not FileExist(AbsPath(A)) Then Die('Could not access ''' + A + '''');
  If Not FileExist(AbsPath(B)) Then Die('Could not access ''' + B + '''');
  If Not HashFile(AbsPath(A), OtBlob, HA) Or Not HashFile(AbsPath(B), OtBlob, HB) Then Die('cannot read files');
  If ShaEq(HA, HB) Then Quit(0);
  If Not StoreAbs(AbsPath(A), HA) Or Not StoreAbs(AbsPath(B), HB) Then
  Begin
    { sans depot : objets temporaires impossibles }
    Die('--no-index needs a repository in Zero Git');
  End;
  PA := A; PB := B;
  For K := 1 To Length(PA) Do If PA[K] = '\' Then PA[K] := '/';
  For K := 1 To Length(PB) Do If PB[K] = '\' Then PB[K] := '/';
  DQ.N := 0;
  K := FlatAdd(DQ, PB + #1 + PA);
  DQ.E^[K].Flag := Ord('M');
  DQ.E^[K].Old := HA; DQ.E^[K].Sha := HB;
  DQ.E^[K].Size := $81A4; DQ.E^[K].Mode := $81A4;
  If PA = PB Then DQ.E^[K].Path := PA;
  OutPatchNoIndex;
  Quit(1);
End;

Procedure OutPatchNoIndex;
Var E : TFlatE; A, B : String;
Begin
  E := DQ.E^[0];
  A := DpOld(E); B := DpNew(E);
  E.Path := B;
  OutMeta('diff --git ' + DiffSrcP + A + ' ' + DiffDstP + B);
  OutMeta('index ' + Copy(ShaHex(E.Old), 1, AbbrevLen) + '..' + Copy(ShaHex(E.Sha), 1, AbbrevLen) + ' ' + ModeStr(E.Mode));
  If Not DpPrepare(E) Then
  Begin
    OutLn('Binary files ' + DiffSrcP + A + ' and ' + DiffDstP + B + ' differ'); Exit;
  End;
  OutMeta('--- ' + DiffSrcP + A);
  OutMeta('+++ ' + DiffDstP + B);
  OutHunks;
End;

{ objet d'un fichier quelconque (chemin absolu) }
Function StoreAbs(Const P : String; Var H : TSha) : Boolean;
Begin
  StoreAbs := False;
  If Not HaveRepo Then Exit;
  StoreAbs := WriteObjectFile(OtBlob, P, H);
End;

Procedure CmdDiff;
Var I, NR, K : LongInt; A, S1, S2 : String; Cached, NoIdx, Paths : Boolean; R : Array[0..3] Of String;
    HA, HB, Bs : TSha; FA, FB : TFlat; Diff : Boolean;
Begin
  DfDefaults;
  Cached := False; NoIdx := False; NR := 0; Paths := False;
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If A = '--' Then
    Begin
      Inc(I);
      While I < NArg Do
      Begin
        If NoIdx Then
        Begin
          If NR < 4 Then
          Begin
            R[NR] := Arg[I]; Inc(NR);
          End;
        End
        Else PsAdd(Arg[I]);
        Inc(I);
      End;
      Break;
    End;
    If (A = '--cached') Or (A = '--staged') Then Cached := True
    Else If A = '--no-index' Then NoIdx := True
    Else If (A <> '') And (A[1] = '-') And (A <> '-') Then
    Begin
      If Not DfOption(A) Then Die('invalid option: ' + A);
    End
    Else If NoIdx Then
    Begin
      If NR < 4 Then
      Begin
        R[NR] := A; Inc(NR);
      End;
    End
    Else If HaveRepo And IsRevSpec(A) And Not ((WorkDir <> '') And WorkExists(RepoRel(A)) And Not IsRevSpec(A)) Then
    Begin
      If NR < 4 Then
      Begin
        R[NR] := A; Inc(NR);
      End;
    End
    Else If HaveRepo And PathExistsArg(A) Then
    Begin
      While I < NArg Do
      Begin
        If Arg[I] <> '--' Then PsAdd(Arg[I]);
        Inc(I);
      End;
      Break;
    End
    Else If Not HaveRepo Then
    Begin
      If NR < 4 Then
      Begin
        R[NR] := A; Inc(NR);
      End;
      NoIdx := True;
    End
    Else Ambiguous(A);
    Inc(I);
  End;
  If NoIdx Then
  Begin
    If NR <> 2 Then
    Begin
      ErrLn('usage: git diff --no-index [<options>] <path> <path>');
      Quit(129);
    End;
    If HaveRepo Then DiffNoIndex(R[0], R[1])
    Else Die('Zero Git: git diff --no-index requires a repository (object storage)');
  End;
  NeedRepo;
  DQ.N := 0;
  FlatInit(FA); FlatInit(FB);
  { A..B, A...B }
  If (NR = 1) And (Pos('..', R[0]) > 0) Then
  Begin
    K := Pos('...', R[0]);
    If K > 0 Then
    Begin
      S1 := Copy(R[0], 1, K - 1); S2 := Copy(R[0], K + 3, 255);
      If S1 = '' Then S1 := 'HEAD';
      If S2 = '' Then S2 := 'HEAD';
      CommitOrDie(S1, HA); CommitOrDie(S2, HB);
      If Not MergeBase1(HA, HB, Bs) Then Die(R[0] + ': no merge base');
      HA := Bs;
    End
    Else
    Begin
      K := Pos('..', R[0]);
      S1 := Copy(R[0], 1, K - 1); S2 := Copy(R[0], K + 2, 255);
      If S1 = '' Then S1 := 'HEAD';
      If S2 = '' Then S2 := 'HEAD';
      RevOrDie(S1, HA); RevOrDie(S2, HB);
    End;
    R[0] := ShaHex(HA); R[1] := ShaHex(HB); NR := 2;
  End;
  If NR = 0 Then
  Begin
    If Cached Then
    Begin
      If RefRead('HEAD', HA) Then FlatOf(HA, FA);
      DqTreeIndex(FA);
      DqRenames;
    End
    Else
    Begin
      NeedWork;
      DqIndexWork;
    End;
  End
  Else If NR = 1 Then
  Begin
    RevOrDie(R[0], HA);
    If Not ToTree(HA) Then Die('bad revision ''' + R[0] + '''');
    If Not TreeFlat(HA, '', FA) Then Die('unable to read tree');
    FlatSort(FA);
    If Cached Then DqTreeIndex(FA)
    Else
    Begin
      NeedWork; DqTreeWork(FA);
    End;
    DqRenames;
  End
  Else
  Begin
    RevOrDie(R[0], HA); RevOrDie(R[1], HB);
    If (ObjType(HA) = OtBlob) And (ObjType(HB) = OtBlob) Then
    Begin
      K := FlatAdd(DQ, R[1] + #1 + R[0]);
      DQ.E^[K].Flag := Ord('M'); DQ.E^[K].Old := HA; DQ.E^[K].Sha := HB;
      DQ.E^[K].Size := $81A4; DQ.E^[K].Mode := $81A4;
    End
    Else
    Begin
      If Not ToTree(HA) Then Die('bad revision ''' + R[0] + '''');
      If Not ToTree(HB) Then Die('bad revision ''' + R[1] + '''');
      If Not TreeFlat(HA, '', FA) Or Not TreeFlat(HB, '', FB) Then Die('unable to read tree');
      FlatSort(FA); FlatSort(FB);
      DqTrees(FA, FB);
      DqRenames;
    End;
  End;
  Diff := DfOutput(True, False);
  If IdxDirty Then IdxSave;
  FlatFree(FA); FlatFree(FB);
  If DfExitCode And Diff Then Quit(1);
End;

{ ==================================================================== }
{ git shortlog                                                          }
{ ==================================================================== }

Procedure CmdShortlog;
Var I, J, K, N : LongInt; A : String; Numbered, Summary, Email, ByCommitter, AnyRev : Boolean;
    L : TFlat; C : TCI; M : TBuf; Key, Ln : String; H : TSha; W : String;
    Ord1 : ^TLongA; T : LongInt;
Begin
  NeedRepo;
  RvReset; LgDefaults;
  Numbered := False; Summary := False; Email := False; ByCommitter := False; AnyRev := False;
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-n') Or (A = '--numbered') Then Numbered := True
    Else If (A = '-s') Or (A = '--summary') Then Summary := True
    Else If (A = '-e') Or (A = '--email') Then Email := True
    Else If (A = '-c') Or (A = '--committer') Then ByCommitter := True
    Else If (A = '-sn') Or (A = '-ns') Then
    Begin
      Summary := True; Numbered := True;
    End
    Else If (A = '-sne') Or (A = '-nse') Then
    Begin
      Summary := True; Numbered := True; Email := True;
    End
    Else If A = '--' Then
    Begin
      Inc(I);
      While I < NArg Do
      Begin
        PsAdd(Arg[I]); Inc(I);
      End;
      Break;
    End
    Else If (A <> '') And (A[1] = '-') Then
    Begin
      If Not RvOption(I) Then Die('unrecognized argument: ' + A);
      If (A = '--all') Or (A = '--branches') Or (A = '--tags') Then AnyRev := True;
    End
    Else If RvArg(A, False) Then AnyRev := True
    Else Ambiguous(A);
    Inc(I);
  End;
  If PsN > 0 Then RvPaths := True;
  If Not AnyRev Then
  Begin
    If Not InTty And Not HaveRepo Then Die('no input');
    If Not RefRead('HEAD', H) Then Die('your current branch does not have any commits yet');
    ListAdd(RvInc, H);
  End;
  RvWalk;
  FlatInit(L);
  BufInit(M);
  For I := RvN - 1 DownTo 0 Do
  Begin
    M.N := 0;
    If Not CiRead(Nd^[RvOut^[I]].Sha, C, M) Then Continue;
    If ByCommitter Then
    Begin
      Key := C.CName; If Email Then Key := Key + ' <' + C.CMail + '>';
    End
    Else
    Begin
      Key := C.AName; If Email Then Key := Key + ' <' + C.AMail + '>';
    End;
    K := FlatFind(L, Key);
    If K < 0 Then
    Begin
      K := FlatAdd(L, Key);
      L.E^[K].Size := 0;
      L.E^[K].MTime := 0;
      FlatSort(L);
      K := FlatFind(L, Key);
    End;
    Inc(L.E^[K].Size);
    { sujets : liste chainee dans un tampon global }
    ShlAdd(K, L, C.Summary);
  End;
  N := L.N;
  If N = 0 Then
  Begin
    FlatFree(L); BufFree(M); Exit;
  End;
  GetMem(Ord1, N * 4);
  For I := 0 To N - 1 Do Ord1^[I] := I;
  If Numbered Then
    For I := 0 To N - 2 Do
      For J := I + 1 To N - 1 Do
        If L.E^[Ord1^[J]].Size > L.E^[Ord1^[I]].Size Then
        Begin
          T := Ord1^[I]; Ord1^[I] := Ord1^[J]; Ord1^[J] := T;
        End;
  For I := 0 To N - 1 Do
  Begin
    K := Ord1^[I];
    If Summary Then OutLn(PadL(IStr(L.E^[K].Size), 6) + #9 + U(L.E^[K].Path))
    Else
    Begin
      OutLn(U(L.E^[K].Path) + ' (' + IStr(L.E^[K].Size) + '):');
      ShlOut(L.E^[K].Path);
      OutLn('');
    End;
  End;
  FreeMem(Ord1, N * 4);
  FlatFree(L); BufFree(M);
  ShlL.N := 0;
End;

Procedure LocalCfgSet(Const K, V : String); Forward;
Function GitShowPath2(Const P : String) : String; Forward;
Function TrimRight(Const S : String) : String; Forward;

{ ==================================================================== }
{ Noms de references                                                    }
{ ==================================================================== }

Function ValidRefName(Const N : String) : Boolean;
Var I : LongInt; C : Char; Ok : Boolean;
Begin
  Ok := (N <> '') And (N <> '@') And (N[1] <> '-') And (N[1] <> '.') And (N[1] <> '/') And
    (N[Length(N)] <> '/') And (N[Length(N)] <> '.') And Not EndsWith(N, '.lock') And
    (Pos('..', N) = 0) And (Pos('@{', N) = 0) And (Pos('//', N) = 0) And (Pos('/.', N) = 0);
  If Ok Then
    For I := 1 To Length(N) Do
    Begin
      C := N[I];
      If (C <= ' ') Or (C = '~') Or (C = '^') Or (C = ':') Or (C = '?') Or (C = '*') Or
         (C = '[') Or (C = '\') Or (C = #127) Then Ok := False;
    End;
  ValidRefName := Ok;
End;

Procedure NeedBranchName(Const N : String);
Begin
  If Not ValidRefName(N) Or (N = 'HEAD') Then Die('''' + N + ''' is not a valid branch name');
End;

{ branche verifiee par un autre arbre de travail : chemin, sinon '' }
Function BranchInWorktree(Const Ref : String) : String;
Var L : TFlat; I : LongInt; D, R, G : String; B : TBuf;
Begin
  R := '';
  { arbre principal }
  If ComDir <> GitDir Then
  Begin
    BufInit(B);
    If FileLoad(ComDir + '\HEAD', B) Then
      If TrimS(FirstLine(B)) = 'ref: ' + Ref Then R := ParentOf(ComDir);
    BufFree(B);
  End;
  If R = '' Then
  Begin
    FlatInit(L);
    DirList(ComDir + '\worktrees', L, False);
    BufInit(B);
    For I := 0 To L.N - 1 Do
    Begin
      D := ComDir + '\worktrees\' + L.E^[I].Path;
      If UpStr(D) = UpStr(GitDir) Then Continue;
      B.N := 0;
      If FileLoad(D + '\HEAD', B) And (TrimS(FirstLine(B)) = 'ref: ' + Ref) Then
      Begin
        B.N := 0;
        If FileLoad(D + '\gitdir', B) Then
        Begin
          G := TrimS(FirstLine(B));
          R := ParentOf(OsPath(G));
        End;
        Break;
      End;
    End;
    BufFree(B);
    FlatFree(L);
  End;
  BranchInWorktree := R;
End;

{ configure l'amont de Branch d'apres la reference complete Up }
Procedure SetTracking(Const Branch, Up : String; Say : Boolean);
Var Rm, Br, Rest : String; K : LongInt;
Begin
  If StartsWith(Up, 'refs/remotes/') Then
  Begin
    Rest := Copy(Up, 14, 255);
    K := Pos('/', Rest);
    Rm := Copy(Rest, 1, K - 1); Br := Copy(Rest, K + 1, 255);
    LocalCfgSet('branch.' + Branch + '.remote', Rm);
    LocalCfgSet('branch.' + Branch + '.merge', 'refs/heads/' + Br);
    If Say And Not Quiet Then OutLn('branch ''' + Branch + ''' set up to track ''' + Rm + '/' + Br + '''.');
  End
  Else If StartsWith(Up, 'refs/heads/') Then
  Begin
    LocalCfgSet('branch.' + Branch + '.remote', '.');
    LocalCfgSet('branch.' + Branch + '.merge', Up);
    If Say And Not Quiet Then OutLn('branch ''' + Branch + ''' set up to track ''' + Copy(Up, 12, 255) + '''.');
  End;
End;

Procedure LocalCfgSet(Const K, V : String);
Begin
  CfgSetLocal(K, V);
End;

{ cree une branche ; Start = nom donne (pour le journal et le suivi) }
Procedure CreateBranch(Const Name, Start : String; Force, Track, NoTrack : Boolean);
Var H, Old : TSha; Full, SN : String; Exists : Boolean;
Begin
  NeedBranchName(Name);
  Exists := RefRead('refs/heads/' + Name, Old);
  If Exists And Not Force Then Die('a branch named ''' + Name + ''' already exists');
  If Exists And (HeadRef = 'refs/heads/' + Name) Then
    Die('cannot force update the branch ''' + Name + ''' used by worktree at ''' + GitShowPath2(WorkDir) + '''');
  SN := Start;
  If SN = '' Then SN := 'HEAD';
  If Not RevParse(SN, H) Then Die('not a valid object name: ''' + SN + '''');
  If Not ToCommit(H) Then Die('not a valid branch point: ''' + SN + '''');
  If Exists Then
  Begin
    If Not UpdateRef('refs/heads/' + Name, H, 'branch: Reset to ' + SN) Then Die('cannot update ref');
  End
  Else If Not UpdateRef('refs/heads/' + Name, H, 'branch: Created from ' + SN) Then
    Die('cannot lock ref ''refs/heads/' + Name + '''');
  If NoTrack Then Exit;
  Full := '';
  If Start <> '' Then
  Begin
    If DwimRef(Start, Full, H) Then ;
  End;
  If (Full <> '') And (StartsWith(Full, 'refs/remotes/') Or (Track And StartsWith(Full, 'refs/heads/'))) Then
  Begin
    If Track Or StrBool(CfgS('branch.autosetupmerge', 'true'), True) Then SetTracking(Name, Full, True);
  End;
End;

Function GitShowPath2(Const P : String) : String;
Var R : String; I : LongInt;
Begin
  R := P;
  For I := 1 To Length(R) Do If R[I] = '\' Then R[I] := '/';
  GitShowPath2 := R;
End;

{ ==================================================================== }
{ git branch                                                            }
{ ==================================================================== }

Procedure BranchList(Remotes, All, Verbose, VV : Boolean; Var Pats : TFlat; Contains, Merged, NoMerged : String; ShowCur : Boolean);
Var L : TFlat; I, K, W : LongInt; Cur, Nm, S, Line, Up, ShortS, UpName, Sym : String; H, X, CH, MH : TSha; C : TCI;
    M : TBuf; Lines : TFlat; Ok : Boolean; Detached : Boolean;
Begin
  FlatInit(L); FlatInit(Lines); BufInit(M);
  Cur := HeadRef;
  Detached := (Cur = '') And RefRead('HEAD', H);
  If Contains <> '' Then CommitOrDie(Contains, CH);
  If Merged <> '' Then CommitOrDie(Merged, MH);
  If NoMerged <> '' Then CommitOrDie(NoMerged, MH);
  If Detached Then
  Begin
    K := FlatAdd(L, '(' + DetachName(H) + ')');
    L.E^[K].Sha := H; L.E^[K].Flag := 3;
  End;
  If Not Remotes Then
  Begin
    RefsList(RefsT, 'refs/heads/');
    For I := 0 To RefsT.N - 1 Do
    Begin
      K := FlatAdd(L, Copy(RefsT.Name[I], 12, 255));
      L.E^[K].Sha := RefsT.Sha[I];
      If RefsT.Name[I] = Cur Then L.E^[K].Flag := 1 Else L.E^[K].Flag := 0;
    End;
  End;
  If Remotes Or All Then
  Begin
    RefsList(RefsT, 'refs/remotes/');
    For I := 0 To RefsT.N - 1 Do
    Begin
      If All Then K := FlatAdd(L, 'remotes/' + Copy(RefsT.Name[I], 14, 255))
      Else K := FlatAdd(L, Copy(RefsT.Name[I], 14, 255));
      L.E^[K].Sha := RefsT.Sha[I]; L.E^[K].Flag := 2;
      L.E^[K].MTime := I;
    End;
  End;
  { filtres }
  K := 0;
  For I := 0 To L.N - 1 Do
  Begin
    Ok := True;
    If Pats.N > 0 Then
    Begin
      Ok := False;
      For W := 0 To Pats.N - 1 Do If Wild(Pats.E^[W].Path, L.E^[I].Path) Then Ok := True;
    End;
    If Ok And (Contains <> '') Then Ok := IsAncestor(CH, L.E^[I].Sha);
    If Ok And (Merged <> '') Then Ok := IsAncestor(L.E^[I].Sha, MH);
    If Ok And (NoMerged <> '') Then Ok := Not IsAncestor(L.E^[I].Sha, MH);
    If Ok Then
    Begin
      L.E^[K] := L.E^[I]; Inc(K);
    End;
  End;
  L.N := K;
  W := 0;
  For I := 0 To L.N - 1 Do If Length(L.E^[I].Path) > W Then W := Length(L.E^[I].Path);
  For I := 0 To L.N - 1 Do
  Begin
    Nm := L.E^[I].Path;
    Sym := '';
    If L.E^[I].Flag = 2 Then
    Begin
      { remotes/origin/HEAD -> origin/main }
      S := 'refs/remotes/' + Nm;
      If All Then S := 'refs/' + Nm;
      S := SymRef(S);
      If S <> '' Then Sym := ' -> ' + ShortRef(S);
    End;
    If (L.E^[I].Flag = 1) Or (L.E^[I].Flag = 3) Then Line := '* ' Else
    Begin
      If (L.E^[I].Flag = 0) And (BranchInWorktree('refs/heads/' + Nm) <> '') Then Line := '+ ' Else Line := '  ';
    End;
    If (L.E^[I].Flag = 1) Then S := Clr(CGreen, Nm)
    Else If L.E^[I].Flag = 3 Then S := Clr(CGreen, Nm)
    Else If L.E^[I].Flag = 2 Then S := Clr(CRed, Nm)
    Else If Line = '+ ' Then S := Clr(CCyan, Nm)
    Else S := Nm;
    If Verbose And (Sym = '') Then
    Begin
      S := S + Spaces(W - Length(Nm)) + ' ' + Short(L.E^[I].Sha) + ' ';
      If L.E^[I].Flag = 0 Then
        If TrackInfo(Nm, Lines, ShortS, UpName) Or (L.E^[I].Flag = 1) Then ;
      If L.E^[I].Flag = 1 Then If TrackInfo(Nm, Lines, ShortS, UpName) Then ;
      If (L.E^[I].Flag <= 1) And (UpName <> '') And (UpstreamOf(Nm) <> '') Then
      Begin
        ShortS := Copy(ShortS, 2, Length(ShortS) - 2);
        If VV Then
        Begin
          If ShortS <> '' Then S := S + '[' + Clr(CBlue, UpName) + ': ' + ShortS + '] '
          Else S := S + '[' + Clr(CBlue, UpName) + '] ';
        End
        Else If ShortS <> '' Then S := S + '[' + ShortS + '] ';
      End;
      M.N := 0;
      If CiRead(L.E^[I].Sha, C, M) Then S := S + U(C.Summary);
      UpName := '';
    End
    Else S := S + Sym;
    OutLn(Line + S);
  End;
  FlatFree(L); FlatFree(Lines); BufFree(M);
End;

Procedure DeleteBranch(Const Name : String; Force, Remote : Boolean);
Var H, HH, U : TSha; Ref, Up, W : String; Ok : Boolean;
Begin
  If Remote Then Ref := 'refs/remotes/' + Name Else Ref := 'refs/heads/' + Name;
  If Not RefRead(Ref, H) Then
  Begin
    If Remote Then ErrLn('error: remote-tracking branch ''' + Name + ''' not found.')
    Else ErrLn('error: branch ''' + Name + ''' not found.');
    ExitCode := 1; Exit;
  End;
  If Not Remote Then
  Begin
    If HeadRef = Ref Then
    Begin
      ErrLn('error: cannot delete branch ''' + Name + ''' used by worktree at ''' + GitShowPath2(WorkDir) + '''');
      ExitCode := 1; Exit;
    End;
    W := BranchInWorktree(Ref);
    If W <> '' Then
    Begin
      ErrLn('error: cannot delete branch ''' + Name + ''' used by worktree at ''' + GitShowPath2(W) + '''');
      ExitCode := 1; Exit;
    End;
    If Not Force Then
    Begin
      Up := UpstreamOf(Name);
      Ok := False;
      If (Up <> '') And RefRead(Up, U) Then Ok := IsAncestor(H, U)
      Else If RefRead('HEAD', HH) Then Ok := IsAncestor(H, HH);
      If Not Ok Then
      Begin
        ErrLn('error: the branch ''' + Name + ''' is not fully merged.');
        ErrLn('hint: If you are sure you want to delete it, run ''git branch -D ' + Name + '''');
        ErrLn('hint: Disable this message with "git config advice.forceDeleteBranch false"');
        ExitCode := 1; Exit;
      End;
    End;
  End;
  DeleteRef(Ref);
  If Not Remote Then Dummy0 := Ord(CfgSection(LocalCfg, 'branch.' + Name, ''));
  If Remote Then OutLn('Deleted remote-tracking branch ' + Name + ' (was ' + Short(H) + ').')
  Else OutLn('Deleted branch ' + Name + ' (was ' + Short(H) + ').');
End;

Procedure RenameBranch(Const Old0, New : String; Force, Copy1 : Boolean);
Var H, X : TSha; Old : String; B : TBuf;
Begin
  Old := Old0;
  If Old = '' Then Old := HeadBranch;
  If Old = '' Then Die('cannot rename the current branch while not on any');
  NeedBranchName(New);
  If Not RefRead('refs/heads/' + Old, H) Then
  Begin
    If (HeadRef = 'refs/heads/' + Old) Then
    Begin
      { branche sans commit : seul HEAD change }
      If Not Copy1 Then SetHead('refs/heads/' + New);
      Exit;
    End;
    Die('no branch named ''' + Old + '''');
  End;
  If RefRead('refs/heads/' + New, X) And Not Force And (Old <> New) Then
    Die('a branch named ''' + New + ''' already exists');
  BufInit(B);
  If FileLoad(GitPath('logs/refs/heads/' + Old), B) Then
  Begin
    MkDirs(ParentOf(GitPath('logs/refs/heads/' + New)));
    If FileSave(GitPath('logs/refs/heads/' + New), B, 0, B.N) Then ;
  End;
  BufFree(B);
  If Copy1 Then
  Begin
    If Not UpdateRef('refs/heads/' + New, H, 'Branch: copied refs/heads/' + Old + ' to refs/heads/' + New) Then Die('cannot copy branch');
  End
  Else
  Begin
    If Not RefWrite('refs/heads/' + New, H) Then Die('unable to write ref');
    LogRef('refs/heads/' + New, H, H, 'Branch: renamed refs/heads/' + Old + ' to refs/heads/' + New);
    If Old <> New Then
    Begin
      DeleteRef('refs/heads/' + Old);
      FileDel(GitPath('logs/refs/heads/' + Old));
    End;
    If HeadRef = 'refs/heads/' + Old Then
    Begin
      SetHead('refs/heads/' + New);
      LogRef('HEAD', H, H, 'Branch: renamed refs/heads/' + Old + ' to refs/heads/' + New);
    End;
    Dummy0 := Ord(CfgSection(LocalCfg, 'branch.' + Old, 'branch.' + New));
  End;
  CfgReload;
End;

Procedure CmdBranch;
Var I : LongInt; A, Mode, Contains, Merged, NoMerged, UpTo, V : String; Force, Remotes, All, Verbose, VV, Track, NoTrack, ListMode : Boolean;
    Names : TFlat; H : TSha; Br : String;
Begin
  NeedRepo;
  FlatInit(Names);
  Mode := ''; Force := False; Remotes := False; All := False; Verbose := False; VV := False;
  Track := False; NoTrack := False; ListMode := False;
  Contains := ''; Merged := ''; NoMerged := ''; UpTo := '';
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-d') Or (A = '--delete') Then Mode := 'd'
    Else If A = '-D' Then
    Begin
      Mode := 'd'; Force := True;
    End
    Else If (A = '-m') Or (A = '--move') Then Mode := 'm'
    Else If A = '-M' Then
    Begin
      Mode := 'm'; Force := True;
    End
    Else If (A = '-c') Or (A = '--copy') Then Mode := 'c'
    Else If A = '-C' Then
    Begin
      Mode := 'c'; Force := True;
    End
    Else If (A = '-f') Or (A = '--force') Then Force := True
    Else If (A = '-r') Or (A = '--remotes') Then Remotes := True
    Else If (A = '-a') Or (A = '--all') Then All := True
    Else If (A = '-v') Or (A = '--verbose') Then
    Begin
      If Verbose Then VV := True;
      Verbose := True;
    End
    Else If A = '-vv' Then
    Begin
      Verbose := True; VV := True;
    End
    Else If (A = '-l') Or (A = '--list') Then ListMode := True
    Else If A = '--show-current' Then Mode := 'show'
    Else If (A = '-t') Or (A = '--track') Or StartsWith(A, '--track=') Then Track := True
    Else If A = '--no-track' Then NoTrack := True
    Else If (A = '-u') And (I + 1 < NArg) Then
    Begin
      Mode := 'u'; UpTo := Arg[I + 1]; Inc(I);
    End
    Else If StartsWith(A, '--set-upstream-to=') Then
    Begin
      Mode := 'u'; UpTo := Copy(A, 19, 255);
    End
    Else If A = '--unset-upstream' Then Mode := 'uu'
    Else If A = '--contains' Then
    Begin
      If (I + 1 < NArg) And (Arg[I + 1][1] <> '-') Then
      Begin
        Contains := Arg[I + 1]; Inc(I);
      End
      Else Contains := 'HEAD';
      ListMode := True;
    End
    Else If StartsWith(A, '--contains=') Then
    Begin
      Contains := Copy(A, 12, 255); ListMode := True;
    End
    Else If A = '--merged' Then
    Begin
      If (I + 1 < NArg) And (Arg[I + 1][1] <> '-') Then
      Begin
        Merged := Arg[I + 1]; Inc(I);
      End
      Else Merged := 'HEAD';
      ListMode := True;
    End
    Else If A = '--no-merged' Then
    Begin
      If (I + 1 < NArg) And (Arg[I + 1][1] <> '-') Then
      Begin
        NoMerged := Arg[I + 1]; Inc(I);
      End
      Else NoMerged := 'HEAD';
      ListMode := True;
    End
    Else If (A = '-q') Or (A = '--quiet') Then Quiet := True
    Else If (A = '--color') Or (A = '--no-color') Or StartsWith(A, '--color=') Or StartsWith(A, '--sort=') Or
            (A = '--column') Or (A = '--no-column') Or StartsWith(A, '--abbrev=') Or (A = '-i') Or (A = '--ignore-case') Then
    Begin
      If A = '--no-color' Then UseColor := False;
    End
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else FlatAdd(Names, A);
    Inc(I);
  End;
  If Mode = 'show' Then
  Begin
    OutLn(HeadBranch); Exit;
  End;
  If Mode = 'd' Then
  Begin
    If Names.N = 0 Then Die('branch name required');
    For I := 0 To Names.N - 1 Do DeleteBranch(Names.E^[I].Path, Force, Remotes);
    Quit(ExitCode);
  End;
  If (Mode = 'm') Or (Mode = 'c') Then
  Begin
    If Names.N = 1 Then RenameBranch('', Names.E^[0].Path, Force, Mode = 'c')
    Else If Names.N = 2 Then RenameBranch(Names.E^[0].Path, Names.E^[1].Path, Force, Mode = 'c')
    Else Die('too many arguments for a rename operation');
    Exit;
  End;
  If Mode = 'u' Then
  Begin
    If Names.N > 0 Then Br := Names.E^[0].Path Else Br := HeadBranch;
    If Br = '' Then Die('could not set upstream of HEAD to ' + UpTo + ' when it does not point to any branch');
    If Not RefExists('refs/heads/' + Br) Then Die('branch ''' + Br + ''' does not exist');
    If Not DwimRef(UpTo, V, H) Then
    Begin
      ErrLn('fatal: the requested upstream branch ''' + UpTo + ''' does not exist');
      Quit(128);
    End;
    SetTracking(Br, V, True);
    Exit;
  End;
  If Mode = 'uu' Then
  Begin
    If Names.N > 0 Then Br := Names.E^[0].Path Else Br := HeadBranch;
    If CfgS('branch.' + Br + '.merge', '') = '' Then Die('branch ''' + Br + ''' has no upstream information');
    CfgUnsetLocal('branch.' + Br + '.remote');
    CfgUnsetLocal('branch.' + Br + '.merge');
    Exit;
  End;
  If ListMode Or (Names.N = 0) Or All Or Remotes Or Verbose Then
  Begin
    BranchList(Remotes, All, Verbose, VV, Names, Contains, Merged, NoMerged, False);
    Exit;
  End;
  { creation }
  If Names.N > 2 Then Die('too many arguments');
  If Names.N = 2 Then CreateBranch(Names.E^[0].Path, Names.E^[1].Path, Force, Track, NoTrack)
  Else
  Begin
    If Not RefRead('HEAD', H) Then Die('not a valid object name: ''' + HeadBranch + '''');
    CreateBranch(Names.E^[0].Path, '', Force, Track, NoTrack);
  End;
End;

{ ==================================================================== }
{ git tag                                                               }
{ ==================================================================== }

Function MakeTag(Const Name : String; Const Obj : TSha; Var Msg : TBuf; Var H : TSha) : Boolean;
Var D : TBuf; T : LongInt; TN : String;
Begin
  T := ObjType(Obj);
  Case T Of
    OtCommit : TN := 'commit';
    OtTree : TN := 'tree';
    OtBlob : TN := 'blob';
    OtTag : TN := 'tag';
  Else
    TN := 'commit';
  End;
  BufInit(D);
  BufStr(D, 'object ' + ShaHex(Obj) + #10 + 'type ' + TN + #10 + 'tag ' + Name + #10);
  BufStr(D, 'tagger ' + CommitterIdent + #10#10);
  BufAppend(D, Msg, 0, Msg.N);
  MakeTag := WriteObject(OtTag, D, H);
  BufFree(D);
End;

Procedure TagList(Var Pats : TFlat; Lines : LongInt; Contains, PointsAt : String);
Var I, J, P, T, W : LongInt; Ok : Boolean; H, X, CH, PH : TSha; M : TBuf; S, Nm : String; C : TCI;
Begin
  RefsList(RefsT, 'refs/tags/');
  BufInit(M);
  If Contains <> '' Then CommitOrDie(Contains, CH);
  If PointsAt <> '' Then RevOrDie(PointsAt, PH);
  W := 0;
  For I := 0 To RefsT.N - 1 Do
    If Length(RefsT.Name[I]) - 10 > W Then W := Length(RefsT.Name[I]) - 10;
  For I := 0 To RefsT.N - 1 Do
  Begin
    Nm := Copy(RefsT.Name[I], 11, 255);
    Ok := True;
    If Pats.N > 0 Then
    Begin
      Ok := False;
      For J := 0 To Pats.N - 1 Do If Wild(Pats.E^[J].Path, Nm) Then Ok := True;
    End;
    If Ok And (Contains <> '') Then
    Begin
      X := RefsT.Sha[I];
      Ok := ToCommit(X) And IsAncestor(CH, X);
    End;
    If Ok And (PointsAt <> '') Then
    Begin
      X := RefsT.Sha[I];
      Ok := ShaEq(X, PH);
      If Not Ok Then
        If Peel(X) <> 0 Then Ok := ShaEq(X, PH);
    End;
    If Not Ok Then Continue;
    If Lines <= 0 Then
    Begin
      OutLn(U(Nm)); Continue;
    End;
    S := PadR(U(Nm), 15) + ' ';
    H := RefsT.Sha[I];
    M.N := 0;
    If ReadObject(H, T, M) Then
    Begin
      If T = OtTag Then
      Begin
        P := 0;
        While BufLine(M, P, Nm) Do If Nm = '' Then Break;
      End
      Else If T = OtCommit Then
      Begin
        P := 0;
        While BufLine(M, P, Nm) Do If Nm = '' Then Break;
      End
      Else P := M.N;
      J := 0;
      While (J < Lines) And BufLine(M, P, Nm) Do
      Begin
        If J = 0 Then OutLn(S + U(Nm)) Else OutLn('    ' + U(Nm));
        Inc(J);
      End;
      If J = 0 Then OutLn(TrimRight(S));
    End;
  End;
  BufFree(M);
End;

Function TrimRight(Const S : String) : String;
Var R : String;
Begin
  R := S;
  While (R <> '') And (R[Length(R)] = ' ') Do Delete(R, Length(R), 1);
  TrimRight := R;
End;

Procedure CmdTag;
Var I, Lines : LongInt; A, Mode, Contains, PointsAt, V, Name, Target, Cleanup : String; Annot, Force, HaveMsg, ListMode, Edit : Boolean;
    Names : TFlat; M, X : TBuf; H, Old, T : TSha;
Begin
  NeedRepo;
  FlatInit(Names); BufInit(M); BufInit(X);
  Mode := ''; Annot := False; Force := False; HaveMsg := False; ListMode := False; Edit := False;
  Lines := 0; Contains := ''; PointsAt := ''; Cleanup := 'strip'; Old := ShaZero;
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-a') Or (A = '--annotate') Then Annot := True
    Else If (A = '-s') Or (A = '--sign') Or StartsWith(A, '-u') Then Annot := True
    Else If (A = '-m') Or StartsWith(A, '--message=') Or (StartsWith(A, '-m') And (Length(A) > 2)) Then
    Begin
      If A = '-m' Then
      Begin
        If I + 1 >= NArg Then Die('switch `m'' requires a value');
        V := Arg[I + 1]; Inc(I);
      End
      Else If StartsWith(A, '--message=') Then V := Copy(A, 11, 255)
      Else V := Copy(A, 3, 255);
      If HaveMsg Then BufStr(M, #10);
      BufStr(M, ToUtf8(V) + #10);
      HaveMsg := True; Annot := True;
    End
    Else If (A = '-F') Or StartsWith(A, '--file=') Then
    Begin
      If A = '-F' Then
      Begin
        If I + 1 >= NArg Then Die('switch `F'' requires a value');
        V := Arg[I + 1]; Inc(I);
      End
      Else V := Copy(A, 8, 255);
      If V = '-' Then ReadStdin(X)
      Else If Not BufFromFile(AbsPath(V), X) Then Die('could not open or read ''' + V + ''': No such file or directory');
      BufAppend(M, X, 0, X.N);
      HaveMsg := True; Annot := True;
    End
    Else If (A = '-d') Or (A = '--delete') Then Mode := 'd'
    Else If (A = '-v') Or (A = '--verify') Then Mode := 'v'
    Else If (A = '-f') Or (A = '--force') Then Force := True
    Else If (A = '-l') Or (A = '--list') Then ListMode := True
    Else If (A = '-e') Or (A = '--edit') Then Edit := True
    Else If StartsWith(A, '-n') Then
    Begin
      Lines := StrToIntDef(Copy(A, 3, 5), 1);
      If Lines = 0 Then Lines := 1;
      ListMode := True;
    End
    Else If A = '--contains' Then
    Begin
      If (I + 1 < NArg) And (Arg[I + 1][1] <> '-') Then
      Begin
        Contains := Arg[I + 1]; Inc(I);
      End
      Else Contains := 'HEAD';
      ListMode := True;
    End
    Else If A = '--points-at' Then
    Begin
      If (I + 1 < NArg) And (Arg[I + 1][1] <> '-') Then
      Begin
        PointsAt := Arg[I + 1]; Inc(I);
      End
      Else PointsAt := 'HEAD';
      ListMode := True;
    End
    Else If StartsWith(A, '--cleanup=') Then Cleanup := Copy(A, 11, 20)
    Else If StartsWith(A, '--sort=') Or (A = '--column') Or (A = '--no-column') Or (A = '-i') Then
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else FlatAdd(Names, A);
    Inc(I);
  End;
  If Mode = 'd' Then
  Begin
    For I := 0 To Names.N - 1 Do
    Begin
      If Not RefRead('refs/tags/' + Names.E^[I].Path, H) Then
      Begin
        ErrLn('error: tag ''' + Names.E^[I].Path + ''' not found.');
        ExitCode := 1;
        Continue;
      End;
      DeleteRef('refs/tags/' + Names.E^[I].Path);
      OutLn('Deleted tag ''' + Names.E^[I].Path + ''' (was ' + Short(H) + ')');
    End;
    Quit(ExitCode);
  End;
  If Mode = 'v' Then
  Begin
    For I := 0 To Names.N - 1 Do
    Begin
      RevOrDie(Names.E^[I].Path, H);
      If ObjType(H) <> OtTag Then
      Begin
        ErrLn('error: ' + Names.E^[I].Path + ': cannot verify a non-tag object of type commit.');
        ExitCode := 1;
      End
      Else
      Begin
        ErrLn('error: no signature found');
        ExitCode := 1;
      End;
    End;
    Quit(ExitCode);
  End;
  If ListMode Or (Names.N = 0) Then
  Begin
    TagList(Names, Lines, Contains, PointsAt);
    Exit;
  End;
  Name := Names.E^[0].Path;
  If Names.N > 2 Then Die('too many arguments');
  If Names.N = 2 Then Target := Names.E^[1].Path Else Target := 'HEAD';
  If Not ValidRefName('refs/tags/' + Name) Or Not ValidRefName(Name) Then Die('''' + Name + ''' is not a valid tag name.');
  If RefRead('refs/tags/' + Name, Old) And Not Force Then Die('tag ''' + Name + ''' already exists');
  If Not RevParse(Target, T) Then Die('Failed to resolve ''' + Target + ''' as a valid ref.');
  If Annot Then
  Begin
    If Not HaveMsg Or Edit Then
    Begin
      X.N := 0;
      BufAppend(X, M, 0, M.N);
      BufStr(X, #10'#'#10'# Write a message for tag:'#10'#   ' + Name + #10 +
        '# Lines starting with ''#'' will be ignored.'#10);
      If FileSave(GitPath('TAG_EDITMSG'), X, 0, X.N) Then ;
      If Not EditFile(GitPath('TAG_EDITMSG')) Then Die('could not run editor');
      M.N := 0;
      If BufFromFile(GitPath('TAG_EDITMSG'), M) Then ;
      CleanMsg(M, Cleanup);
      If M.N = 0 Then Die('no tag message?');
    End
    Else CleanMsg(M, 'whitespace');
    If Not MakeTag(Name, T, M, H) Then Die('unable to write tag file');
  End
  Else H := T;
  If Not RefWrite('refs/tags/' + Name, H) Then Die('cannot write tag');
  If RefRead('refs/tags/' + Name, H) And Force And Not ShaIsZero(Old) And Not ShaEq(Old, H) Then
    OutLn('Updated tag ''' + Name + ''' (was ' + Short(Old) + ')');
  BufFree(M); BufFree(X);
End;

Procedure RecreateConflict(Const P : String); Forward;
Function TargetKind(Const T : String) : String; Forward;
Function RevParseOk(Const S : String) : Boolean; Forward;

{ ==================================================================== }
{ Changement de branche (checkout / switch)                             }
{ ==================================================================== }

Procedure SayErr(Const S : String);
Begin
  If Not Quiet Then ErrLn(S);
End;

Function SubjectOf(Const H : TSha) : String;
Var C : TCI; R : String;
Begin
  R := '';
  If CiHead(H, C) Then R := U(C.Summary);
  SubjectOf := R;
End;

Procedure DetachedAdvice(Const Name : String);
Begin
  If Quiet Then Exit;
  ErrLn('Note: switching to ''' + Name + '''.');
  ErrLn('');
  If Not CfgB('advice.detachedhead', True) Then Exit;
  ErrLn('You are in ''detached HEAD'' state. You can look around, make experimental');
  ErrLn('changes and commit them, and you can discard any commits you make in this');
  ErrLn('state without impacting any branches by switching back to a branch.');
  ErrLn('');
  ErrLn('If you want to create a new branch to retain commits you create, you may');
  ErrLn('do so (now or later) by using -c with the switch command. Example:');
  ErrLn('');
  ErrLn('  git switch -c <new-branch-name>');
  ErrLn('');
  ErrLn('Or undo this operation with:');
  ErrLn('');
  ErrLn('  git switch -');
  ErrLn('');
  ErrLn('Turn off this advice by setting config variable advice.detachedHead to false');
  ErrLn('');
End;

{ nom de HEAD pour le journal "checkout: moving from X to Y" }
Function HeadLabel : String;
Var H : TSha; R : String;
Begin
  If HeadRef <> '' Then R := HeadBranch
  Else If RefRead('HEAD', H) Then R := ShaHex(H)
  Else R := 'HEAD';
  HeadLabel := R;
End;

{ passe sur H ; NewRef : branche (refs/heads/x) ou '' (HEAD detachee) ;
  Spec : nom donne par l'utilisateur }
Function DoSwitch(Const H : TSha; Const NewRef, Spec : String; Force, Created : Boolean) : Boolean;
Var Old : TSha; HadOld, WasDetached, Same : Boolean; From, Br, ShortS, UpName : String; Lines : TFlat; I : LongInt;
Begin
  DoSwitch := False;
  HadOld := RefRead('HEAD', Old);
  WasDetached := HeadRef = '';
  From := HeadLabel;
  If HadOld Then
  Begin
    If Not CheckoutCommit(H, Force, 'checkout') Then Exit;
  End
  Else
  Begin
    FlatInit(Lines);
    FlatOf(H, Lines);
    LoadHeadTree;
    If Not SwitchTrees(HeadT, Lines, Force, 'checkout') Then Exit;
    FlatFree(Lines);
  End;
  Same := (NewRef <> '') And (NewRef = HeadRef);
  If NewRef <> '' Then
  Begin
    If WasDetached And HadOld And Not ShaEq(Old, H) Then
      SayErr('Previous HEAD position was ' + Short(Old) + ' ' + SubjectOf(Old));
    SetHead(NewRef);
    LogRef('HEAD', Old, H, 'checkout: moving from ' + From + ' to ' + ShortRef(NewRef));
    If Same Then SayErr('Already on ''' + ShortRef(NewRef) + '''')
    Else If Created Then SayErr('Switched to a new branch ''' + ShortRef(NewRef) + '''')
    Else If Force And Same Then SayErr('Reset branch ''' + ShortRef(NewRef) + '''')
    Else SayErr('Switched to branch ''' + ShortRef(NewRef) + '''');
    { suivi }
    Br := ShortRef(NewRef);
    FlatInit(Lines);
    If Not Quiet And TrackInfo(Br, Lines, ShortS, UpName) Then
      For I := 0 To Lines.N - 1 Do OutLn(Lines.E^[I].Path);
    FlatFree(Lines);
  End
  Else
  Begin
    If WasDetached And HadOld And ShaEq(Old, H) Then
    Begin
      DetachHead(H, 'checkout: moving from ' + From + ' to ' + Spec);
      SayErr('HEAD is now at ' + Short(H) + ' ' + SubjectOf(H));
    End
    Else
    Begin
      If WasDetached And HadOld Then
        SayErr('Previous HEAD position was ' + Short(Old) + ' ' + SubjectOf(Old))
      Else DetachedAdvice(Spec);
      DetachHead(H, 'checkout: moving from ' + From + ' to ' + Spec);
      SayErr('HEAD is now at ' + Short(H) + ' ' + SubjectOf(H));
    End;
  End;
  DoSwitch := True;
End;

{ branche distante unique de ce nom (origin/x) ; '' sinon }
Function GuessRemote(Const Name : String) : String;
Var I, N : LongInt; R : String;
Begin
  R := ''; N := 0;
  RefsList(RefsT, 'refs/remotes/');
  For I := 0 To RefsT.N - 1 Do
    If EndsWith(RefsT.Name[I], '/' + Name) And (Pos('/', Copy(RefsT.Name[I], 14, 255)) = Length(Copy(RefsT.Name[I], 14, 255)) - Length(Name)) Then
    Begin
      R := RefsT.Name[I]; Inc(N);
    End;
  If N <> 1 Then R := '';
  GuessRemote := R;
End;

{ restaure des chemins : depuis l'index (Src vide) ou depuis un commit ;
  Stage : 2 ours / 3 theirs ; ToIdx : met aussi l'index a jour }
Function RestorePaths(Const Src : String; ToWork, ToIdx : Boolean; Stage : LongInt; Var Count : LongInt; Merge : Boolean) : Boolean;
Var T, H : TSha; F : TFlat; I, K, M : LongInt; P : String; Done : TFlat;
Begin
  RestorePaths := False;
  Count := 0;
  IdxLoad;
  FlatInit(F); FlatInit(Done);
  If Src <> '' Then
  Begin
    RevOrDie(Src, T);
    If Not ToTree(T) Then Die('reference is not a tree: ' + Src);
    If Not TreeFlat(T, '', F) Then Die('unable to read tree');
    FlatSort(F);
    { chemins de l'arbre source }
    For I := 0 To F.N - 1 Do
    Begin
      P := F.E^[I].Path;
      If Not PsMatch(P) Then Continue;
      If ToIdx Then IdxRemove(P);
      If ToWork Then
      Begin
        If Not WriteWorkOnly(P, F.E^[I].Sha, F.E^[I].Mode) Then ErrorMsg('unable to write ' + U(P));
      End;
      If ToIdx Then
      Begin
        If ToWork Then
        Begin
          If Not CheckoutFile(P, F.E^[I].Sha, F.E^[I].Mode) Then ;
        End
        Else IdxSet(P, F.E^[I].Sha, F.E^[I].Mode, 0, 0);
      End;
      Inc(Count);
    End;
    { chemins absents de la source : supprimes (restore --source, --staged) }
    If ToIdx Or Not ToWork Or True Then
    Begin
      For I := Idx.N - 1 DownTo 0 Do
      Begin
        If I >= Idx.N Then Continue;
        P := Idx.E^[I].Path;
        If Not PsMatch(P) Then Continue;
        If FlatFind(F, P) >= 0 Then Continue;
        If ToIdx Then
        Begin
          IdxRemove(P);
          If ToWork Then RemoveWorkFile(P);
          Inc(Count);
        End
        Else If ToWork And (CmdName = 'restore') Then
        Begin
          RemoveWorkFile(P); Inc(Count);
        End;
      End;
    End;
  End
  Else
  Begin
    { depuis l'index }
    I := 0;
    While I < Idx.N Do
    Begin
      P := Idx.E^[I].Path;
      If Not PsMatch(P) Then
      Begin
        Inc(I); Continue;
      End;
      If Idx.E^[I].Flag <> 0 Then
      Begin
        If Stage = 0 Then
        Begin
          If Not Merge Then
          Begin
            ErrLn('error: path ''' + U(P) + ''' is unmerged');
            ExitCode := 1;
          End
          Else
          Begin
            { recree les marqueurs de conflit }
            RecreateConflict(P);
            Inc(Count);
          End;
          While (I < Idx.N) And (Idx.E^[I].Path = P) Do Inc(I);
          Continue;
        End;
        K := I; M := -1;
        While (K < Idx.N) And (Idx.E^[K].Path = P) Do
        Begin
          If Idx.E^[K].Flag = Stage Then M := K;
          Inc(K);
        End;
        If M < 0 Then
        Begin
          If Stage = 2 Then ErrLn('error: path ''' + U(P) + ''' does not have our version')
          Else ErrLn('error: path ''' + U(P) + ''' does not have their version');
          ExitCode := 1;
        End
        Else
        Begin
          If Not WriteWorkOnly(P, Idx.E^[M].Sha, Idx.E^[M].Mode) Then ;
          Inc(Count);
        End;
        I := K; Continue;
      End;
      If ToWork Then
      Begin
        If WorkDirty(P) Or Not WorkExists(P) Then
        Begin
          If Not CheckoutFile(P, Idx.E^[I].Sha, Idx.E^[I].Mode) Then ErrorMsg('unable to write ' + U(P));
        End;
        Inc(Count);
      End;
      Inc(I);
    End;
  End;
  FlatFree(F); FlatFree(Done);
  IdxSave;
  RestorePaths := True;
End;

{ remet les marqueurs de conflit d'un chemin (checkout -m) }
Procedure RecreateConflict(Const P : String);
Var HB, HO, HT, Res : TSha; Clean, Bin : Boolean;
Begin
  If Not IdxLookup(P, 1, HB) Then HB := ShaZero;
  If Not IdxLookup(P, 2, HO) Then HO := ShaZero;
  If Not IdxLookup(P, 3, HT) Then HT := ShaZero;
  MgNameT := 'theirs';
  If MergeContent(P, HB, HO, HT, Res, Clean, Bin) Then
    If WriteWorkOnly(P, Res, $81A4) Then ;
End;

Procedure CheckPsUsedTracked;
Var K : LongInt;
Begin
  For K := 0 To PsN - 1 Do
    If Not PsUsed[K] Then
    Begin
      ErrLn('error: pathspec ''' + PsOrig[K] + ''' did not match any file(s) known to git');
      ExitCode := 1;
    End;
  If ExitCode <> 0 Then Quit(ExitCode);
End;

Procedure CmdCheckout(IsSwitch : Boolean);
Var I, Count, Stage : LongInt; A, NewB, Start, Target, Full, Orphan, Ref : String; Force, Detach, CreateB, ForceB,
    Track, NoTrack, Paths, Merge, Guess : Boolean; H, X : TSha; Names : TFlat; Lines : TFlat;
Begin
  NeedWork;
  Force := False; Detach := False; CreateB := False; ForceB := False; Track := False; NoTrack := False;
  Paths := False; Merge := False; Guess := True; Stage := 0;
  NewB := ''; Orphan := '';
  FlatInit(Names);
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If A = '--' Then
    Begin
      Inc(I);
      While I < NArg Do
      Begin
        PsAdd(Arg[I]); Inc(I);
      End;
      Paths := True;
      Break;
    End;
    If ((A = '-b') And Not IsSwitch) Or ((A = '-c') And IsSwitch) Or (A = '--create') Then
    Begin
      If I + 1 >= NArg Then Die('switch `' + Copy(A, 2, 1) + ''' requires a value');
      NewB := Arg[I + 1]; Inc(I); CreateB := True;
    End
    Else If ((A = '-B') And Not IsSwitch) Or ((A = '-C') And IsSwitch) Or (A = '--force-create') Then
    Begin
      If I + 1 >= NArg Then Die('switch `' + Copy(A, 2, 1) + ''' requires a value');
      NewB := Arg[I + 1]; Inc(I); CreateB := True; ForceB := True;
    End
    Else If A = '--orphan' Then
    Begin
      If I + 1 >= NArg Then Die('option `orphan'' requires a value');
      Orphan := Arg[I + 1]; Inc(I);
    End
    Else If (A = '-f') Or (A = '--force') Or (A = '--discard-changes') Then Force := True
    Else If (A = '-d') Or (A = '--detach') Then Detach := True
    Else If (A = '-t') Or (A = '--track') Or StartsWith(A, '--track=') Then Track := True
    Else If A = '--no-track' Then NoTrack := True
    Else If (A = '-m') Or (A = '--merge') Then Merge := True
    Else If (A = '-q') Or (A = '--quiet') Then Quiet := True
    Else If A = '--ours' Then Stage := 2
    Else If A = '--theirs' Then Stage := 3
    Else If (A = '--no-guess') Then Guess := False
    Else If (A = '--guess') Or (A = '--progress') Or (A = '--no-progress') Or (A = '--ignore-other-worktrees') Or
            (A = '--overwrite-ignore') Or (A = '--recurse-submodules') Or (A = '--no-recurse-submodules') Then
    Else If (A = '-p') Or (A = '--patch') Then Die('interactive checkout is not supported by Zero Git')
    Else If (A <> '') And (A[1] = '-') And (A <> '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else FlatAdd(Names, A);
    Inc(I);
  End;
  { checkout <arbre> -- chemins / checkout chemins }
  If Not IsSwitch And (Paths Or ((Names.N >= 1) And Not CreateB And (Orphan = '') And
      Not IsRevSpec(Names.E^[0].Path) And (Names.E^[0].Path <> '-') And
      ((GuessRemote(Names.E^[0].Path) = '') Or Not Guess))) Then
  Begin
    Target := '';
    If Paths Then
    Begin
      If Names.N > 0 Then Target := Names.E^[0].Path;
      For I := 1 To Names.N - 1 Do PsAdd(Names.E^[I].Path);
    End
    Else
    Begin
      For I := 0 To Names.N - 1 Do
      Begin
        If Not PathExistsArg(Names.E^[I].Path) Then
        Begin
          ErrLn('error: pathspec ''' + Names.E^[I].Path + ''' did not match any file(s) known to git');
          Quit(1);
        End;
        PsAdd(Names.E^[I].Path);
      End;
    End;
    If PsN = 0 Then Die('you must specify path(s) to restore');
    If Not RestorePaths(Target, True, Target <> '', Stage, Count, Merge) Then Quit(1);
    CheckPsUsedTracked;
    If Not Quiet Then
    Begin
      If Target = '' Then ErrLn('Updated ' + Plural(Count, 'path', 'paths') + ' from the index')
      Else
      Begin
        RevOrDie(Target, X);
        ErrLn('Updated ' + Plural(Count, 'path', 'paths') + ' from ' + Short(X));
      End;
    End;
    Quit(ExitCode);
  End;
  { --orphan }
  If Orphan <> '' Then
  Begin
    NeedBranchName(Orphan);
    If RefExists('refs/heads/' + Orphan) Then Die('a branch named ''' + Orphan + ''' already exists');
    If IsSwitch Then
    Begin
      { switch --orphan : arbre vide }
      FlatInit(Lines);
      LoadHeadTree;
      If Not SwitchTrees(HeadT, Lines, Force, 'checkout') Then Quit(1);
      FlatFree(Lines);
    End;
    SetHead('refs/heads/' + Orphan);
    SayErr('Switched to a new branch ''' + Orphan + '''');
    Exit;
  End;
  If Names.N > 2 Then Die('only one reference expected, ' + IStr(Names.N) + ' given.');
  If Names.N > 0 Then Target := Names.E^[0].Path Else Target := '';
  If (Names.N = 2) And Not CreateB Then Die('only one reference expected, 2 given.');
  If CreateB Then
  Begin
    { nouvelle branche }
    If Names.N > 0 Then Start := Names.E^[0].Path Else Start := '';
    If Start = '' Then
    Begin
      If Not RefRead('HEAD', H) Then
      Begin
        { depot vide : la branche n'existe pas encore }
        NeedBranchName(NewB);
        SetHead('refs/heads/' + NewB);
        SayErr('Switched to a new branch ''' + NewB + '''');
        Exit;
      End;
    End
    Else
    Begin
      If Not RevParse(Start, H) Or Not ToCommit(H) Then
      Begin
        If IsSwitch Then Die('invalid reference: ' + Start)
        Else Die('''' + Start + ''' is not a commit and a branch ''' + NewB + ''' cannot be created from it');
      End;
    End;
    NeedBranchName(NewB);
    If RefExists('refs/heads/' + NewB) And Not ForceB Then Die('a branch named ''' + NewB + ''' already exists');
    { change d'abord l'arbre, puis cree la branche }
    If Not RefRead('HEAD', X) Then X := ShaZero;
    If Not ShaEq(X, H) Then
      If Not CheckoutCommit(H, Force, 'checkout') Then Quit(1);
    CreateBranch(NewB, Start, ForceB, Track, NoTrack);
    Ref := 'refs/heads/' + NewB;
    If Not RefRead('HEAD', X) Then X := ShaZero;
    Full := HeadLabel;
    SetHead(Ref);
    LogRef('HEAD', X, H, 'checkout: moving from ' + Full + ' to ' + NewB);
    If ForceB And (Full = NewB) Then SayErr('Reset branch ''' + NewB + '''')
    Else SayErr('Switched to a new branch ''' + NewB + '''');
    FlatInit(Lines);
    If Not Quiet And TrackInfo(NewB, Lines, Start, Full) Then
      For I := 0 To Lines.N - 1 Do OutLn(Lines.E^[I].Path);
    FlatFree(Lines);
    Exit;
  End;
  If Target = '' Then
  Begin
    If IsSwitch Then Die('missing branch or commit argument');
    { git checkout sans argument : affiche le suivi }
    FlatInit(Lines);
    If (HeadBranch <> '') And TrackInfo(HeadBranch, Lines, Start, Full) Then
      For I := 0 To Lines.N - 1 Do OutLn(Lines.E^[I].Path);
    Exit;
  End;
  If Target = '-' Then
  Begin
    Target := PrevBranch(1);
    If Target = '' Then Die('no previous branch');
  End;
  { branche locale ? }
  If Not Detach And RefRead('refs/heads/' + Target, H) Then
  Begin
    If Not DoSwitch(H, 'refs/heads/' + Target, Target, Force, False) Then Quit(1);
    Exit;
  End;
  { branche distante devinee : origin/x -> x }
  If Not Detach And Guess And Not RevParse(Target, H) Then
  Begin
    Full := GuessRemote(Target);
    If Full <> '' Then
    Begin
      If Not RefRead(Full, H) Then Die('invalid reference: ' + Target);
      If Not CheckoutCommit(H, Force, 'checkout') Then Quit(1);
      If Not RefRead('HEAD', X) Then X := ShaZero;
      Start := HeadLabel;
      If Not UpdateRef('refs/heads/' + Target, H, 'branch: Created from ' + ShortRef(Full)) Then Die('cannot create branch');
      SetTracking(Target, Full, True);
      SetHead('refs/heads/' + Target);
      LogRef('HEAD', X, H, 'checkout: moving from ' + Start + ' to ' + Target);
      SayErr('Switched to a new branch ''' + Target + '''');
      Exit;
    End;
  End;
  If Not RevParse(Target, H) Then
  Begin
    If IsSwitch Then Die('invalid reference: ' + Target)
    Else
    Begin
      ErrLn('error: pathspec ''' + Target + ''' did not match any file(s) known to git');
      Quit(1);
    End;
  End;
  If Not ToCommit(H) Then Die('reference is not a tree: ' + Target);
  If IsSwitch And Not Detach Then
  Begin
    ErrLn('fatal: a branch is expected, got ' + TargetKind(Target) + ' ''' + Target + '''');
    ErrLn('hint: If you want to detach HEAD at the commit, try again with the --detach option.');
    Quit(128);
  End;
  If Not DoSwitch(H, '', Target, Force, False) Then Quit(1);
End;

Function TargetKind(Const T : String) : String;
Var Full : String; H : TSha; R : String;
Begin
  R := 'commit';
  If DwimRef(T, Full, H) Then
  Begin
    If StartsWith(Full, 'refs/tags/') Then R := 'tag'
    Else If StartsWith(Full, 'refs/remotes/') Then R := 'remote-tracking branch';
  End;
  TargetKind := R;
End;

{ ==================================================================== }
{ git restore                                                           }
{ ==================================================================== }

Procedure CmdRestore;
Var I, Count, Stage : LongInt; A, Src : String; Staged, Worktree, Merge : Boolean;
Begin
  NeedWork;
  Staged := False; Worktree := False; Src := ''; Stage := 0; Merge := False;
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-S') Or (A = '--staged') Then Staged := True
    Else If (A = '-W') Or (A = '--worktree') Then Worktree := True
    Else If (A = '-s') Or (A = '--source') Then
    Begin
      If I + 1 >= NArg Then Die('option `source'' requires a value');
      Src := Arg[I + 1]; Inc(I);
    End
    Else If StartsWith(A, '--source=') Then Src := Copy(A, 10, 255)
    Else If StartsWith(A, '-s') Then Src := Copy(A, 3, 255)
    Else If A = '--ours' Then Stage := 2
    Else If A = '--theirs' Then Stage := 3
    Else If (A = '-m') Or (A = '--merge') Then Merge := True
    Else If (A = '-q') Or (A = '--quiet') Then Quiet := True
    Else If (A = '--overlay') Or (A = '--no-overlay') Or (A = '--progress') Or (A = '--no-progress') Or
            (A = '--ignore-unmerged') Or (A = '--recurse-submodules') Then
    Else If (A = '-p') Or (A = '--patch') Then Die('interactive restore is not supported by Zero Git')
    Else If A = '--' Then
    Begin
      Inc(I);
      While I < NArg Do
      Begin
        PsAdd(Arg[I]); Inc(I);
      End;
      Break;
    End
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else PsAdd(A);
    Inc(I);
  End;
  If PsN = 0 Then Die('you must specify path(s) to restore');
  If Not Staged Then Worktree := True;
  If Staged And (Src = '') Then Src := 'HEAD';
  If Staged And Not RefExists('HEAD') And Not RevParseOk('HEAD') Then
  Begin
    { pas encore de commit : --staged retire de l'index }
    IdxLoad;
    For I := Idx.N - 1 DownTo 0 Do
      If (I < Idx.N) And PsMatch(Idx.E^[I].Path) Then IdxRemove(Idx.E^[I].Path);
    IdxSave;
    CheckPsUsedTracked;
    Exit;
  End;
  If Worktree And Not Staged And (Src <> '') Then
  Begin
    If Not RestorePaths(Src, True, False, Stage, Count, Merge) Then Quit(1);
  End
  Else If Staged And Not Worktree Then
  Begin
    If Not RestorePaths(Src, False, True, Stage, Count, Merge) Then Quit(1);
  End
  Else If Staged And Worktree Then
  Begin
    If Not RestorePaths(Src, True, True, Stage, Count, Merge) Then Quit(1);
  End
  Else If Not RestorePaths('', True, False, Stage, Count, Merge) Then Quit(1);
  CheckPsUsedTracked;
  Quit(ExitCode);
End;

Function RevParseOk(Const S : String) : Boolean;
Var H : TSha;
Begin
  RevParseOk := RevParse(S, H);
End;

{ ==================================================================== }
{ git reset                                                             }
{ ==================================================================== }

{ "Unstaged changes after reset:" }
Procedure ShowUnstaged;
Var I : LongInt;
Begin
  If Quiet Then Exit;
  PsN := 0;
  DQ.N := 0;
  DqIndexWork;
  If DQ.N = 0 Then Exit;
  OutLn('Unstaged changes after reset:');
  For I := 0 To DQ.N - 1 Do OutLn(DpCode(DQ.E^[I]) + #9 + U(QPath(RelShow(DQ.E^[I].Path))));
  If IdxDirty Then IdxSave;
End;

Procedure CmdReset;
Var I, K : LongInt; A, Mode, Target : String; H, Old, T : TSha; Paths : Boolean; F, OldT : TFlat; P : String;
    HaveOld : Boolean;
Begin
  NeedRepo;
  Mode := 'mixed'; Target := ''; Paths := False;
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If A = '--soft' Then Mode := 'soft'
    Else If A = '--mixed' Then Mode := 'mixed'
    Else If A = '--hard' Then Mode := 'hard'
    Else If A = '--merge' Then Mode := 'merge'
    Else If A = '--keep' Then Mode := 'keep'
    Else If (A = '-q') Or (A = '--quiet') Then Quiet := True
    Else If (A = '-N') Or (A = '--intent-to-add') Or (A = '--no-refresh') Or (A = '--refresh') Or
            (A = '--recurse-submodules') Or (A = '--no-recurse-submodules') Then
    Else If (A = '-p') Or (A = '--patch') Then Die('interactive reset is not supported by Zero Git')
    Else If A = '--' Then
    Begin
      Inc(I);
      While I < NArg Do
      Begin
        PsAdd(Arg[I]); Inc(I);
      End;
      Paths := True;
      Break;
    End
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else If (Target = '') And IsRevSpec(A) And RevParseOk(A) Then Target := A
    Else If (WorkDir <> '') And PathExistsArg(A) Then
    Begin
      PsAdd(A); Paths := True;
    End
    Else If Target = '' Then Ambiguous(A)
    Else PsAdd(A);
    Inc(I);
  End;
  HaveOld := RefRead('HEAD', Old);
  If Target = '' Then
  Begin
    If Not HaveOld Then
    Begin
      { depot vide : vide l'index }
      If Paths Then
      Begin
        IdxLoad;
        For I := Idx.N - 1 DownTo 0 Do
          If (I < Idx.N) And PsMatch(Idx.E^[I].Path) Then IdxRemove(Idx.E^[I].Path);
        IdxSave;
        Exit;
      End;
      If Mode = 'soft' Then Die('Cannot do soft reset with paths.');
      IdxLoad; Idx.N := 0; IdxDirty := True; IdxSave;
      Exit;
    End;
    Target := 'HEAD';
  End;
  If Not RevParse(Target, H) Or Not ToCommit(H) Then
  Begin
    If Paths Then
    Begin
      T := H;
      If Not ToTree(T) Then Die('Failed to resolve ''' + Target + ''' as a valid revision.');
    End
    Else Die('Failed to resolve ''' + Target + ''' as a valid revision.');
  End;
  If Paths Then
  Begin
    If Mode = 'soft' Then Die('Cannot do soft reset with paths.');
    If Mode <> 'mixed' Then Die('Cannot do ' + Mode + ' reset with paths.');
    NeedWork;
    IdxLoad;
    FlatInit(F);
    FlatOf(H, F);
    For I := 0 To F.N - 1 Do
      If PsMatch(F.E^[I].Path) Then
      Begin
        K := IdxFind(F.E^[I].Path);
        If (K >= 0) And ShaEq(Idx.E^[K].Sha, F.E^[I].Sha) And (Idx.E^[K].Mode = F.E^[I].Mode) Then Continue;
        IdxRemove(F.E^[I].Path);
        IdxSet(F.E^[I].Path, F.E^[I].Sha, F.E^[I].Mode, 0, 0);
      End;
    For I := Idx.N - 1 DownTo 0 Do
    Begin
      If I >= Idx.N Then Continue;
      P := Idx.E^[I].Path;
      If PsMatch(P) And (FlatFind(F, P) < 0) Then IdxRemove(P);
    End;
    IdxSave;
    ShowUnstaged;
    Exit;
  End;
  { ORIG_HEAD }
  If HaveOld Then
    If FileSaveStr(GitPath('ORIG_HEAD'), ShaHex(Old) + #10) Then ;
  If Mode = 'soft' Then
  Begin
    If MergeActive Then Die('Cannot do a soft reset in the middle of a merge.');
  End
  Else If (Mode = 'hard') Or (Mode = 'merge') Or (Mode = 'keep') Then
  Begin
    NeedWork;
    If Not CheckoutCommit(H, Mode = 'hard', 'merge') Then
    Begin
      ErrLn('fatal: Could not reset index file to revision ''' + Target + '''.');
      Quit(128);
    End;
  End
  Else
  Begin
    { mixed : index seulement }
    IdxLoad;
    FlatInit(F);
    FlatOf(H, F);
    IdxFromFlat(F, True);
    IdxSave;
  End;
  If Not UpdateRef('HEAD', H, 'reset: moving to ' + Target) Then Die('Could not write new HEAD');
  If Mode <> 'soft' Then RemoveSeqFiles;
  If (Mode = 'hard') And Not Quiet Then OutLn('HEAD is now at ' + Short(H) + ' ' + SubjectOf(H));
  If (Mode = 'mixed') And (WorkDir <> '') Then ShowUnstaged;
End;

Procedure ShortUsage(Const C : String); Forward;
Function SimpleMatch(Const P, S : String) : Boolean; Forward;
Function ReMatchSimple(Const P : String; PI : LongInt; Const S : String; SI : LongInt) : Boolean; Forward;
Function IsBuiltin(Const C : String) : Boolean; Forward;

{ ==================================================================== }
{ git config                                                            }
{ ==================================================================== }

Procedure CfgCmdAdd(Const S : String);
Var K : LongInt;
Begin
  If CfgCmdN >= 20 Then Exit;
  K := Pos('=', S);
  If K > 0 Then
  Begin
    CfgCmdK[CfgCmdN] := CfgCanon(Copy(S, 1, K - 1)); CfgCmdV[CfgCmdN] := Copy(S, K + 1, 255);
  End
  Else
  Begin
    CfgCmdK[CfgCmdN] := CfgCanon(S); CfgCmdV[CfgCmdN] := 'true';
  End;
  Inc(CfgCmdN);
End;

Function CfgTypeVal(Const V, Ty : String) : String;
Var R : String; N, E : LongInt;
Begin
  R := V;
  If Ty = 'bool' Then
  Begin
    If StrBool(V, False) Then R := 'true' Else R := 'false';
  End
  Else If Ty = 'int' Then
  Begin
    R := LowStr(V); N := 1;
    If R <> '' Then
      Case R[Length(R)] Of
        'k' : N := 1024;
        'm' : N := 1048576;
        'g' : N := 1073741824;
      End;
    If N > 1 Then Delete(R, Length(R), 1);
    Val(R, E, N);
    If N <> 0 Then Die('bad numeric config value ''' + V + ''' for ''' + V + ''': invalid unit');
    R := IStr(E);
  End;
  CfgTypeVal := R;
End;

Function SrcName(Src : LongInt) : String;
Var R : String; I : LongInt;
Begin
  If Src = SrcGlobal Then R := 'file:' + GlobalCfgPath
  Else If Src = SrcLocal Then R := 'file:' + LocalCfg
  Else R := 'command line:';
  For I := 1 To Length(R) Do If R[I] = '\' Then R[I] := '/';
  If Src = SrcLocal Then R := 'file:.git/config';
  SrcName := R;
End;

Procedure CmdConfig;
Var I, K, N, Src, R, Mode : LongInt; A, Path, Ty, Key, Val1, Act, Pat : String; ShowOrigin, NameOnly, Global, Local, Fixed, Nul : Boolean;
    Pos1 : TFlat;
Begin
  Path := ''; Ty := ''; Act := ''; ShowOrigin := False; NameOnly := False; Global := False; Local := False;
  Fixed := False; Nul := False;
  FlatInit(Pos1);
  I := 1;
  { nouvelle syntaxe : git config list/get/set/unset }
  If (NArg > 1) And ((Arg[1] = 'list') Or (Arg[1] = 'get') Or (Arg[1] = 'set') Or (Arg[1] = 'unset') Or
     (Arg[1] = 'rename-section') Or (Arg[1] = 'remove-section') Or (Arg[1] = 'edit')) Then
  Begin
    Act := Arg[1];
    If Act = 'list' Then Act := '--list'
    Else If Act = 'get' Then Act := '--get'
    Else If Act = 'unset' Then Act := '--unset'
    Else If Act = 'set' Then Act := ''
    Else Act := '--' + Act;
    I := 2;
  End;
  While I < NArg Do
  Begin
    A := Arg[I];
    If A = '--global' Then Global := True
    Else If (A = '--local') Then Local := True
    Else If A = '--system' Then Die('Zero Git has no system configuration; use --global')
    Else If (A = '-f') Or (A = '--file') Then
    Begin
      If I + 1 >= NArg Then Die('switch `f'' requires a value');
      Path := AbsPath(Arg[I + 1]); Inc(I);
    End
    Else If StartsWith(A, '--file=') Then Path := AbsPath(Copy(A, 8, 255))
    Else If (A = '-l') Or (A = '--list') Then Act := '--list'
    Else If (A = '--get') Or (A = '--get-all') Or (A = '--get-regexp') Or (A = '--unset') Or (A = '--unset-all') Or
            (A = '--add') Or (A = '--replace-all') Or (A = '--rename-section') Or (A = '--remove-section') Or
            (A = '-e') Or (A = '--edit') Or (A = '--all') Then
    Begin
      If A = '-e' Then Act := '--edit'
      Else If A = '--all' Then
      Begin
        If Act = '--get' Then Act := '--get-all';
      End
      Else Act := A;
    End
    Else If A = '--show-origin' Then ShowOrigin := True
    Else If A = '--name-only' Then NameOnly := True
    Else If (A = '--bool') Or (A = '--type=bool') Then Ty := 'bool'
    Else If (A = '--int') Or (A = '--type=int') Then Ty := 'int'
    Else If StartsWith(A, '--type=') Then
    Else If (A = '--fixed-value') Then Fixed := True
    Else If (A = '-z') Or (A = '--null') Then Nul := True
    Else If (A = '--includes') Or (A = '--no-includes') Or (A = '--show-scope') Then
    Else If StartsWith(A, '--default=') Then FlatAdd(Pos1, #1 + Copy(A, 11, 255))
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else FlatAdd(Pos1, A);
    Inc(I);
  End;
  { fichier cible pour l'ecriture }
  If Path = '' Then
  Begin
    If Global Then Path := GlobalCfg(True)
    Else
    Begin
      If (Act <> '--list') And (Act <> '--get') And (Act <> '--get-all') And (Act <> '--get-regexp') And Not HaveRepo Then
        If (Act <> '') Or (Pos1.N >= 2) Then Die('not in a git directory');
      If HaveRepo Then Path := LocalCfg;
    End;
  End;
  If Act = '--edit' Then
  Begin
    If Path = '' Then Die('not in a git directory');
    If Not FileExist(Path) Then If FileSaveStr(Path, '') Then ;
    If Not EditFile(Path) Then Quit(1);
    Exit;
  End;
  If Act = '--list' Then
  Begin
    If (Path <> '') And (Global Or Local Or (Path <> LocalCfg)) Then
    Begin
      CfgN := 0;
      CfgLoadFile(Path, SrcLocal);
      If Not FileExist(Path) And Global Then Die('unable to read config file ''' + Path + ''': No such file or directory');
    End;
    For I := 0 To CfgN - 1 Do
    Begin
      If ShowOrigin Then OutS(SrcName(CfgSrc[I]) + #9);
      If NameOnly Then OutLn(CfgK[I])
      Else If Nul Then
      Begin
        OutS(CfgK[I] + #10 + CfgV[I]); OutCh(#0);
      End
      Else OutLn(CfgK[I] + '=' + U(CfgV[I]));
    End;
    Exit;
  End;
  { lecture : un seul fichier si --global/--local/--file }
  If (Global Or Local Or ((Path <> '') And (Path <> LocalCfg))) And
     ((Act = '--get') Or (Act = '--get-all') Or (Act = '--get-regexp') Or ((Act = '') And (Pos1.N = 1))) Then
  Begin
    CfgN := 0;
    CfgLoadFile(Path, SrcLocal);
  End;
  If (Act = '--get') Or (Act = '--get-all') Or ((Act = '') And (Pos1.N = 1)) Then
  Begin
    If Pos1.N < 1 Then Die('wrong number of arguments, should be from 1 to 2');
    Key := Pos1.E^[0].Path;
    If Pos('.', Key) = 0 Then
    Begin
      ErrLn('error: key does not contain a section: ' + Key);
      Quit(2);
    End;
    Key := CfgCanon(Key);
    N := 0;
    If Act = '--get-all' Then
    Begin
      For I := 0 To CfgN - 1 Do
        If CfgK[I] = Key Then
        Begin
          If ShowOrigin Then OutS(SrcName(CfgSrc[I]) + #9);
          OutLn(U(CfgTypeVal(CfgV[I], Ty))); Inc(N);
        End;
    End
    Else
    Begin
      K := -1;
      For I := 0 To CfgN - 1 Do If CfgK[I] = Key Then K := I;
      If K >= 0 Then
      Begin
        If ShowOrigin Then OutS(SrcName(CfgSrc[K]) + #9);
        OutLn(U(CfgTypeVal(CfgV[K], Ty))); Inc(N);
      End
      Else If (Pos1.N > 1) And (Pos1.E^[Pos1.N - 1].Path[1] = #1) Then
      Begin
        OutLn(Copy(Pos1.E^[Pos1.N - 1].Path, 2, 255)); Inc(N);
      End;
    End;
    If N = 0 Then Quit(1);
    Exit;
  End;
  If Act = '--get-regexp' Then
  Begin
    If Pos1.N < 1 Then Die('wrong number of arguments');
    Pat := LowStr(Pos1.E^[0].Path);
    N := 0;
    For I := 0 To CfgN - 1 Do
      If SimpleMatch(Pat, CfgK[I]) Then
      Begin
        If NameOnly Then OutLn(CfgK[I]) Else OutLn(CfgK[I] + ' ' + U(CfgV[I]));
        Inc(N);
      End;
    If N = 0 Then Quit(1);
    Exit;
  End;
  If (Act = '--rename-section') Or (Act = '--remove-section') Then
  Begin
    If Path = '' Then Die('not in a git directory');
    If Act = '--rename-section' Then
    Begin
      If Pos1.N <> 2 Then Die('wrong number of arguments, should be 2');
      If Not CfgSection(Path, Pos1.E^[0].Path, Pos1.E^[1].Path) Then
      Begin
        ErrLn('fatal: no such section: ' + Pos1.E^[0].Path); Quit(128);
      End;
    End
    Else
    Begin
      If Pos1.N <> 1 Then Die('wrong number of arguments, should be 1');
      If Not CfgSection(Path, Pos1.E^[0].Path, '') Then
      Begin
        ErrLn('fatal: no such section: ' + Pos1.E^[0].Path); Quit(128);
      End;
    End;
    Exit;
  End;
  If Path = '' Then Die('not in a git directory');
  If (Act = '--unset') Or (Act = '--unset-all') Then
  Begin
    If Pos1.N < 1 Then Die('wrong number of arguments, should be from 1 to 2');
    If Act = '--unset' Then Mode := 2 Else Mode := 3;
    R := CfgEdit(Path, Pos1.E^[0].Path, '', Mode);
    If R = -2 Then Quit(1);
    If R = 0 Then Quit(5);
    If R < 0 Then Die('could not lock config file ' + Path);
    Exit;
  End;
  { ecriture }
  If Pos1.N < 2 Then
  Begin
    If Pos1.N = 0 Then
    Begin
      ShortUsage('config'); Quit(129);
    End;
    Die('wrong number of arguments, should be 2');
  End;
  Key := Pos1.E^[0].Path;
  Val1 := ToUtf8(Pos1.E^[1].Path);
  If Ty <> '' Then Val1 := CfgTypeVal(Val1, Ty);
  If Act = '--add' Then Mode := 1
  Else If Act = '--replace-all' Then Mode := 4
  Else Mode := 0;
  R := CfgEdit(Path, Key, Val1, Mode);
  If R = -2 Then Quit(2);
  If R < 0 Then Die('could not lock config file ' + Path + ': No such file or directory');
End;

{ expression simple pour --get-regexp : ^ $ . * et texte }
Function SimpleMatch(Const P, S : String) : Boolean;
Var Q : String;
Begin
  Q := P;
  If (Q <> '') And (Q[1] = '^') Then Delete(Q, 1, 1) Else Q := '.*' + Q;
  If (Q <> '') And (Q[Length(Q)] = '$') Then Delete(Q, Length(Q), 1) Else Q := Q + '.*';
  SimpleMatch := ReMatchSimple(Q, 1, S, 1);
End;

Function ReMatchSimple(Const P : String; PI : LongInt; Const S : String; SI : LongInt) : Boolean;
Var C : Char; Star : Boolean; K : LongInt;
Begin
  If PI > Length(P) Then
  Begin
    ReMatchSimple := SI > Length(S); Exit;
  End;
  C := P[PI];
  If (C = '\') And (PI < Length(P)) Then
  Begin
    Inc(PI); C := P[PI];
    Star := (PI < Length(P)) And (P[PI + 1] = '*');
    If Star Then
    Begin
      K := SI;
      Repeat
        If ReMatchSimple(P, PI + 2, S, K) Then
        Begin
          ReMatchSimple := True; Exit;
        End;
        If (K <= Length(S)) And (S[K] = C) Then Inc(K) Else Break;
      Until False;
      ReMatchSimple := False; Exit;
    End;
    ReMatchSimple := (SI <= Length(S)) And (S[SI] = C) And ReMatchSimple(P, PI + 1, S, SI + 1);
    Exit;
  End;
  Star := (PI < Length(P)) And (P[PI + 1] = '*');
  If Star Then
  Begin
    K := SI;
    Repeat
      If ReMatchSimple(P, PI + 2, S, K) Then
      Begin
        ReMatchSimple := True; Exit;
      End;
      If (K <= Length(S)) And ((C = '.') Or (S[K] = C)) Then Inc(K) Else Break;
    Until False;
    ReMatchSimple := False; Exit;
  End;
  ReMatchSimple := (SI <= Length(S)) And ((C = '.') Or (S[SI] = C)) And ReMatchSimple(P, PI + 1, S, SI + 1);
End;

{ ==================================================================== }
{ Alias (alias.x = commande)                                            }
{ ==================================================================== }

Procedure ExpandAlias;
Var V, W : String; I, K, N, Depth : LongInt; Parts : Array[0..31] Of String; InQ : Char;
Begin
  Depth := 0;
  While (Depth < 10) And (NArg > 0) Do
  Begin
    If IsBuiltin(Arg[0]) Then Exit;
    V := CfgS('alias.' + Arg[0], '');
    If V = '' Then Exit;
    If V[1] = '!' Then
    Begin
      { commande du shell }
      W := Copy(V, 2, 255);
      For I := 1 To NArg - 1 Do W := W + ' ' + Arg[I];
      OutFlush;
      Quit(RunShell(W));
    End;
    N := 0; W := ''; InQ := #0;
    For I := 1 To Length(V) Do
    Begin
      If (InQ = #0) And ((V[I] = '"') Or (V[I] = '''')) Then InQ := V[I]
      Else If (InQ <> #0) And (V[I] = InQ) Then InQ := #0
      Else If (InQ = #0) And (V[I] = ' ') Then
      Begin
        If (W <> '') And (N < 32) Then
        Begin
          Parts[N] := W; Inc(N);
        End;
        W := '';
      End
      Else W := W + V[I];
    End;
    If (W <> '') And (N < 32) Then
    Begin
      Parts[N] := W; Inc(N);
    End;
    If N = 0 Then Exit;
    { remplace Arg[0] par les N mots }
    If NArg + N - 1 > MaxArg Then Exit;
    For I := NArg - 1 DownTo 1 Do Arg[I + N - 1] := Arg[I];
    For I := 0 To N - 1 Do Arg[I] := Parts[I];
    NArg := NArg + N - 1;
    CmdName := Arg[0];
    Inc(Depth);
  End;
End;

Const
  NCmds = 78;
  CmdList : Array[0..NCmds - 1] Of String[20] = (
    'add', 'am', 'apply', 'archive', 'bisect', 'blame', 'branch', 'bundle', 'cat-file', 'check-ignore',
    'checkout', 'cherry', 'cherry-pick', 'citool', 'clean', 'clone', 'commit', 'commit-tree', 'config', 'count-objects',
    'describe', 'diff', 'diff-files', 'diff-index', 'diff-tree', 'fetch', 'for-each-ref', 'format-patch', 'fsck', 'gc',
    'grep', 'gui', 'hash-object', 'help', 'init', 'log', 'ls-files', 'ls-remote', 'ls-tree', 'merge',
    'merge-base', 'mktag', 'mv', 'name-rev', 'notes', 'pull', 'push', 'range-diff', 'rebase', 'reflog',
    'remote', 'repack', 'reset', 'restore', 'rev-list', 'rev-parse', 'revert', 'rm', 'shortlog', 'show',
    'show-ref', 'stash', 'status', 'submodule', 'switch', 'symbolic-ref', 'tag', 'update-index', 'update-ref', 'var',
    'verify-pack', 'version', 'whatchanged', 'worktree', 'write-tree', 'read-tree', 'prune', 'stripspace');

Function IsBuiltin(Const C : String) : Boolean;
Var I : LongInt;
Begin
  IsBuiltin := False;
  For I := 0 To NCmds - 1 Do
    If CmdList[I] = C Then
    Begin
      IsBuiltin := True; Exit;
    End;
End;

Procedure WriteSquashMsg(Const Head, Theirs : TSha); Forward;
Procedure AppendIndented(Var B, M : TBuf); Forward;

{ ==================================================================== }
{ git merge                                                             }
{ ==================================================================== }

{ texte "branch 'x'", "remote-tracking branch 'origin/x'"... }
Function MergeWhat(Const Spec : String; Const H : TSha) : String;
Var Full, R : String; X : TSha;
Begin
  R := 'commit ''' + Spec + '''';
  If DwimRef(Spec, Full, X) Then
  Begin
    If StartsWith(Full, 'refs/heads/') Then R := 'branch ''' + ShortRef(Full) + ''''
    Else If StartsWith(Full, 'refs/remotes/') Then R := 'remote-tracking branch ''' + ShortRef(Full) + ''''
    Else If StartsWith(Full, 'refs/tags/') Then R := 'tag ''' + ShortRef(Full) + '''';
  End;
  If (Length(Spec) >= 7) And IsHex(Spec) Then R := 'commit ''' + Spec + '''';
  MergeWhat := R;
End;

Function DefaultMergeMsg(Const Spec : String; Const H : TSha) : String;
Var S, Br : String;
Begin
  S := 'Merge ' + MergeWhat(Spec, H);
  Br := HeadBranch;
  If (Br <> '') And (Br <> 'master') And (Br <> 'main') Then S := S + ' into ' + Br;
  DefaultMergeMsg := S;
End;

{ stat des changements entre deux commits (git merge, pull) }
Procedure DiffStatBetween(Const A, B : TSha);
Begin
  If Quiet Then Exit;
  If Not CfgB('merge.stat', True) Then Exit;
  PsN := 0;
  DqCommits(A, B);
  If DQ.N = 0 Then Exit;
  OutStat(False);
  OutSummary;
End;

Var
  MrgNoFF, MrgFFOnly, MrgSquash, MrgNoCommit, MrgEdit, MrgUnrelated, MrgOursStrat : Boolean;
  MrgMsg : String;
  MrgHaveMsg : Boolean;

Procedure MrgDefaults;
Var S : String;
Begin
  MrgNoFF := False; MrgFFOnly := False; MrgSquash := False; MrgNoCommit := False; MrgEdit := False;
  MrgUnrelated := False; MrgOursStrat := False; MrgMsg := ''; MrgHaveMsg := False; MgFavor := 0;
  S := LowStr(CfgS('merge.ff', ''));
  If S = 'false' Then MrgNoFF := True
  Else If S = 'only' Then MrgFFOnly := True;
End;

{ ecrit l'etat d'une fusion en cours }
Procedure WriteMergeState(Const H : TSha; Const Msg : String; Conflicts : Boolean);
Var B : TBuf; I : LongInt;
Begin
  If FileSaveStr(GitPath('MERGE_HEAD'), ShaHex(H) + #10) Then ;
  If MrgNoFF Then
  Begin
    If FileSaveStr(GitPath('MERGE_MODE'), 'no-ff') Then ;
  End
  Else If FileSaveStr(GitPath('MERGE_MODE'), '') Then ;
  BufInit(B);
  BufStr(B, Msg + #10);
  If Conflicts And (MgConfL.N > 0) Then
  Begin
    BufStr(B, #10'# Conflicts:'#10);
    For I := 0 To MgConfL.N - 1 Do BufStr(B, '#'#9 + MgConfL.E^[I].Path + #10);
  End;
  If FileSave(GitPath('MERGE_MSG'), B, 0, B.N) Then ;
  BufFree(B);
End;

{ fusion de Spec (une revision) dans HEAD ; rend le code de sortie }
Function DoMergeOne(Const Spec : String; Const Theirs : TSha) : LongInt;
Var Head, Base, Tree, H, X : TSha; HaveHead, Clean : Boolean; Msg, Br : String; M : TBuf; Ok : Boolean;
    OT : TFlat;
Begin
  DoMergeOne := 0;
  HaveHead := RefRead('HEAD', Head);
  If HaveHead Then
    If FileSaveStr(GitPath('ORIG_HEAD'), ShaHex(Head) + #10) Then ;
  If Not HaveHead Then
  Begin
    { branche vide : avance rapide }
    If Not CheckoutCommit(Theirs, False, 'merge') Then
    Begin
      DoMergeOne := 1; Exit;
    End;
    If Not UpdateRef('HEAD', Theirs, 'initial pull') Then Die('cannot update HEAD');
    Exit;
  End;
  If IsAncestor(Theirs, Head) Then
  Begin
    OutLn('Already up to date.');
    Exit;
  End;
  If Not MergeBase1(Head, Theirs, Base) Then
  Begin
    If Not MrgUnrelated Then
    Begin
      ErrLn('fatal: refusing to merge unrelated histories');
      DoMergeOne := 128; Exit;
    End;
    Base := ShaZero;
  End;
  Msg := MrgMsg;
  If Not MrgHaveMsg Then Msg := DefaultMergeMsg(Spec, Theirs);
  { avance rapide }
  If ShaEq(Base, Head) And Not MrgNoFF Then
  Begin
    OutLn('Updating ' + Short(Head) + '..' + Short(Theirs));
    If Not CheckoutCommit(Theirs, False, 'merge') Then
    Begin
      DoMergeOne := 1; Exit;
    End;
    OutLn('Fast-forward');
    If MrgSquash Then
    Begin
      OutLn('Squash commit -- not updating HEAD');
      WriteSquashMsg(Head, Theirs);
      DiffStatBetween(Head, Theirs);
      Exit;
    End;
    DiffStatBetween(Head, Theirs);
    If Not UpdateRef('HEAD', Theirs, 'merge ' + Spec + ': Fast-forward') Then Die('cannot update HEAD');
    Exit;
  End;
  If MrgFFOnly Then
  Begin
    ErrLn('hint: Diverging branches can''t be fast-forwarded, you need to either:');
    ErrLn('hint:');
    ErrLn('hint: '#9'git merge --no-ff');
    ErrLn('hint:');
    ErrLn('hint: or:');
    ErrLn('hint:');
    ErrLn('hint: '#9'git rebase');
    ErrLn('hint:');
    ErrLn('hint: Disable this message with "git config advice.diverging false"');
    ErrLn('fatal: Not possible to fast-forward, aborting.');
    DoMergeOne := 128; Exit;
  End;
  { vraie fusion }
  MgNameO := 'HEAD'; MergeOurName := 'HEAD';
  MgNameT := Spec;
  MgQuiet := False;
  If MrgOursStrat Then
  Begin
    Clean := True;
  End
  Else
  Begin
    If Not MergeCommits(Base, Head, Theirs) Then
    Begin
      DoMergeOne := 2; Exit;
    End;
    Clean := MgConflicts = 0;
  End;
  If Not Clean Then
  Begin
    If MrgSquash Then
    Begin
      WriteSquashMsg(Head, Theirs);
      OutLn('Squash commit -- not updating HEAD');
    End
    Else WriteMergeState(Theirs, Msg, True);
    OutLn('Automatic merge failed; fix conflicts and then commit the result.');
    DoMergeOne := 1; Exit;
  End;
  If MrgSquash Then
  Begin
    WriteSquashMsg(Head, Theirs);
    OutLn('Squash commit -- not updating HEAD');
    OutLn('Automatic merge went well; stopped before committing as requested');
    Exit;
  End;
  If MrgNoCommit Then
  Begin
    WriteMergeState(Theirs, Msg, False);
    OutLn('Automatic merge went well; stopped before committing as requested');
    Exit;
  End;
  { commit de fusion }
  If Not IdxWriteTree(Tree) Then Die('unable to write tree');
  BufInit(M);
  BufStr(M, Msg + #10);
  If MrgEdit Then
  Begin
    WriteMergeState(Theirs, Msg, False);
    WriteTemplate(M, GitPath('MERGE_MSG'), False);
    If Not EditFile(GitPath('MERGE_MSG')) Then
    Begin
      ErrLn('Not committing merge; use ''git commit'' to complete the merge.');
      DoMergeOne := 1; Exit;
    End;
    M.N := 0;
    If BufFromFile(GitPath('MERGE_MSG'), M) Then ;
    CleanMsg(M, 'strip');
  End;
  CommitPN := 2; CommitPar[0] := Head; CommitPar[1] := Theirs;
  If Not MakeCommit(Tree, AuthorIdent, CommitterIdent, M, H) Then Die('failed to write commit');
  If Not UpdateRef('HEAD', H, 'merge ' + Spec + ': Merge made by the ''ort'' strategy.') Then Die('cannot update HEAD');
  RemoveSeqFiles;
  If MrgOursStrat Then OutLn('Merge made by the ''ours'' strategy.')
  Else OutLn('Merge made by the ''ort'' strategy.');
  DiffStatBetween(Head, H);
  BufFree(M);
End;

Procedure WriteSquashMsg(Const Head, Theirs : TSha);
Var B, M : TBuf; I : LongInt; C : TCI;
Begin
  BufInit(B); BufInit(M);
  BufStr(B, 'Squashed commit of the following:'#10#10);
  RvReset;
  ListAdd(RvInc, Theirs); ListAdd(RvExc, Head);
  RvWalk;
  For I := 0 To RvN - 1 Do
  Begin
    M.N := 0;
    If CiRead(Nd^[RvOut^[I]].Sha, C, M) Then
    Begin
      BufStr(B, 'commit ' + ShaHex(Nd^[RvOut^[I]].Sha) + #10);
      BufStr(B, 'Author: ' + C.AName + ' <' + C.AMail + '>'#10);
      BufStr(B, 'Date:   ' + FmtDate(C.ATime, C.ATz, 'default') + #10#10);
      AppendIndented(B, M);
      BufStr(B, #10);
    End;
  End;
  NdClear(NfSeen Or NfUnint Or NfAdded);
  If FileSave(GitPath('SQUASH_MSG'), B, 0, B.N) Then ;
  BufFree(B); BufFree(M);
End;

Procedure AppendIndented(Var B, M : TBuf);
Var P : LongInt; S : String;
Begin
  P := 0;
  While BufLine(M, P, S) Do
    If S = '' Then BufStr(B, #10) Else BufStr(B, '    ' + S + #10);
End;

Procedure MergeAbort;
Var H : TSha;
Begin
  If Not FileExist(GitPath('MERGE_HEAD')) Then
  Begin
    ErrLn('fatal: There is no merge to abort (MERGE_HEAD missing).');
    Quit(128);
  End;
  If Not RefRead('HEAD', H) Then Die('no HEAD');
  If Not CheckoutCommit(H, True, 'merge') Then Quit(128);
  RemoveSeqFiles;
End;

Procedure CmdMerge;
Var I, R : LongInt; A, V : String; Names : TFlat; H : TSha;
Begin
  NeedWork;
  MrgDefaults;
  FlatInit(Names);
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If A = '--no-ff' Then MrgNoFF := True
    Else If A = '--ff' Then
    Begin
      MrgNoFF := False; MrgFFOnly := False;
    End
    Else If A = '--ff-only' Then MrgFFOnly := True
    Else If A = '--squash' Then MrgSquash := True
    Else If A = '--no-squash' Then MrgSquash := False
    Else If A = '--no-commit' Then MrgNoCommit := True
    Else If A = '--commit' Then MrgNoCommit := False
    Else If (A = '-e') Or (A = '--edit') Then MrgEdit := True
    Else If A = '--no-edit' Then MrgEdit := False
    Else If A = '--allow-unrelated-histories' Then MrgUnrelated := True
    Else If (A = '-m') And (I + 1 < NArg) Then
    Begin
      If MrgHaveMsg Then MrgMsg := MrgMsg + #10#10 + ToUtf8(Arg[I + 1]) Else MrgMsg := ToUtf8(Arg[I + 1]);
      MrgHaveMsg := True; Inc(I);
    End
    Else If StartsWith(A, '-m') Then
    Begin
      MrgMsg := ToUtf8(Copy(A, 3, 255)); MrgHaveMsg := True;
    End
    Else If (A = '-X') And (I + 1 < NArg) Then
    Begin
      V := Arg[I + 1]; Inc(I);
      If V = 'ours' Then MgFavor := 1 Else If V = 'theirs' Then MgFavor := 2;
    End
    Else If StartsWith(A, '--strategy-option=') Then
    Begin
      V := Copy(A, 19, 20);
      If V = 'ours' Then MgFavor := 1 Else If V = 'theirs' Then MgFavor := 2;
    End
    Else If ((A = '-s') Or (A = '--strategy')) And (I + 1 < NArg) Then
    Begin
      V := Arg[I + 1]; Inc(I);
      If V = 'ours' Then MrgOursStrat := True
      Else If (V <> 'ort') And (V <> 'recursive') And (V <> 'resolve') Then Die('Could not find merge strategy ''' + V + '''.');
    End
    Else If StartsWith(A, '--strategy=') Then
    Begin
      If Copy(A, 12, 20) = 'ours' Then MrgOursStrat := True;
    End
    Else If A = '--abort' Then
    Begin
      MergeAbort; Exit;
    End
    Else If A = '--quit' Then
    Begin
      RemoveSeqFiles; Exit;
    End
    Else If A = '--continue' Then
    Begin
      If Not FileExist(GitPath('MERGE_HEAD')) Then
      Begin
        ErrLn('fatal: There is no merge in progress (MERGE_HEAD missing).'); Quit(128);
      End;
      NArg := 2; Arg[1] := '--no-edit';
      CmdCommit; Exit;
    End
    Else If (A = '-q') Or (A = '--quiet') Then Quiet := True
    Else If (A = '-v') Or (A = '--verbose') Or (A = '--stat') Or (A = '--no-stat') Or (A = '-n') Or
            (A = '--progress') Or (A = '--no-progress') Or (A = '--log') Or (A = '--no-log') Or
            (A = '--signoff') Or (A = '--no-verify') Or (A = '--rerere-autoupdate') Or (A = '--autostash') Then
    Begin
      If (A = '--no-stat') Or (A = '-n') Then CfgCmdAdd('merge.stat=false');
    End
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else FlatAdd(Names, A);
    Inc(I);
  End;
  If MergeActive Then
  Begin
    ErrLn('error: You have not concluded your merge (MERGE_HEAD exists).');
    ErrLn('hint: Please, commit your changes before merging.');
    ErrLn('fatal: Exiting because of unfinished merge.');
    Quit(128);
  End;
  CfgReload;
  If Names.N = 0 Then
  Begin
    V := UpstreamOf(HeadBranch);
    If V = '' Then Die('No remote for the current branch.');
    FlatAdd(Names, ShortRef(V));
  End;
  If Names.N > 1 Then Die('Zero Git: octopus merges are not supported; merge one branch at a time');
  A := Names.E^[0].Path;
  If Not RevParse(A, H) Or Not ToCommit(H) Then
  Begin
    ErrLn('merge: ' + A + ' - not something we can merge');
    Quit(1);
  End;
  R := DoMergeOne(A, H);
  Quit(R);
End;

Function MergeTreesEmptyTheirs(Const B, O : TSha) : Boolean; Forward;

{ ==================================================================== }
{ Application d'un commit (cherry-pick, revert, rebase)                 }
{ ==================================================================== }

Var
  PkNoCommit, PkRecord, PkEdit, PkAllowEmpty, PkFF, PkSignoff : Boolean;
  PkMainline : LongInt;
  PkKind : String;                     { 'cherry-pick', 'revert', 'rebase' }
  PkResult : TSha;                     { commit cree }

Function ShortSubj(Const H : TSha) : String;
Var R : String;
Begin
  R := Short(H) + '... ' + SubjectOf(H);
  ShortSubj := R;
End;

Procedure PickConflictHints;
Begin
  If Not CfgB('advice.mergeconflict', True) Then Exit;
  If PkKind = 'rebase' Then
  Begin
    ErrLn('hint: Resolve all conflicts manually, mark them as resolved with');
    ErrLn('hint: "git add/rm <conflicted_files>", then run "git rebase --continue".');
    ErrLn('hint: You can instead skip this commit: run "git rebase --skip".');
    ErrLn('hint: To abort and get back to the state before "git rebase", run "git rebase --abort".');
  End
  Else
  Begin
    ErrLn('hint: After resolving the conflicts, mark them with');
    ErrLn('hint: "git add/rm <pathspec>", then run');
    ErrLn('hint: "git ' + PkKind + ' --continue".');
    ErrLn('hint: You can instead skip this commit with "git ' + PkKind + ' --skip".');
    ErrLn('hint: To abort and get back to the state before "git ' + PkKind + '",');
    ErrLn('hint: run "git ' + PkKind + ' --abort".');
  End;
  ErrLn('hint: Disable this message with "git config advice.mergeConflict false"');
End;

{ message d'un revert }
Procedure RevertMsg(Const H : TSha; Var C : TCI; Var M : TBuf);
Begin
  M.N := 0;
  If StartsWith(C.Summary, 'Revert "') And EndsWith(C.Summary, '"') Then
    BufStr(M, 'Reapply "' + Copy(C.Summary, 9, Length(C.Summary) - 9) + '"' + #10#10)
  Else BufStr(M, 'Revert "' + C.Summary + '"' + #10#10);
  BufStr(M, 'This reverts commit ' + ShaHex(H) + '.' + #10);
End;

{ applique le commit H sur HEAD ; Mode 'pick' ou 'revert' ;
  rend 0 succes, 1 conflit, 2 refus (modifications locales), 3 vide }
Function ApplyCommit(Const H : TSha; Const Mode : String; Var Msg : TBuf; Var C : TCI) : LongInt;
Var Par, Base, Ours, Theirs, Tree, HT, NewH : TSha; AId : String; PN : LongInt; M2 : TBuf;
Begin
  ApplyCommit := 2;
  Msg.N := 0;
  If Not CiRead(H, C, Msg) Then Die('could not read commit ' + ShaHex(H));
  If C.PN > 1 Then
  Begin
    If PkMainline = 0 Then
    Begin
      ErrLn('error: commit ' + ShaHex(H) + ' is a merge but no -m option was given.');
      ErrLn('fatal: ' + PkKind + ' failed');
      Quit(128);
    End;
    If PkMainline > C.PN Then Die('commit ' + ShaHex(H) + ' does not have parent ' + IStr(PkMainline));
    Par := C.Par[PkMainline - 1];
  End
  Else If C.PN = 1 Then Par := C.Par[0]
  Else Par := ShaZero;
  If Not RefRead('HEAD', Ours) Then Ours := ShaZero;
  If Mode = 'revert' Then
  Begin
    Base := H; Theirs := Par;
    MgNameT := 'parent of ' + Short(H) + ' (' + U(C.Summary) + ')';
  End
  Else
  Begin
    Base := Par; Theirs := H;
    MgNameT := Short(H) + ' (' + U(C.Summary) + ')';
  End;
  MgNameO := 'HEAD'; MergeOurName := 'HEAD';
  MgQuiet := False;
  { avance rapide possible (--ff) }
  If PkFF And (Mode = 'pick') And ShaEq(Par, Ours) Then
  Begin
    If Not CheckoutCommit(H, False, 'merge') Then Exit;
    If Not UpdateRef('HEAD', H, PkKind + ': fast-forward') Then Die('cannot update HEAD');
    PkResult := H;
    ApplyCommit := 0; Exit;
  End;
  If ShaIsZero(Theirs) Then
  Begin
    { revert d'un commit racine : arbre vide }
    If Not MergeTreesEmptyTheirs(Base, Ours) Then Exit;
  End
  Else If Not MergeCommits(Base, Ours, Theirs) Then Exit;
  If Mode = 'revert' Then RevertMsg(H, C, Msg)
  Else If PkRecord Then
  Begin
    While (Msg.N > 0) And (Msg.P^[Msg.N - 1] = 10) Do Dec(Msg.N);
    BufStr(Msg, #10#10'(cherry picked from commit ' + ShaHex(H) + ')'#10);
  End;
  If PkSignoff Then AddTrailer(Msg, 'Signed-off-by: ' + WhoAmI(True));
  If MgConflicts > 0 Then
  Begin
    { etat pour --continue }
    If PkKind <> 'rebase' Then
    Begin
      If Mode = 'revert' Then
      Begin
        If FileSaveStr(GitPath('REVERT_HEAD'), ShaHex(H) + #10) Then ;
      End
      Else If FileSaveStr(GitPath('CHERRY_PICK_HEAD'), ShaHex(H) + #10) Then ;
    End;
    BufInit(M2);
    BufAppend(M2, Msg, 0, Msg.N);
    If MgConfL.N > 0 Then
    Begin
      BufStr(M2, #10'# Conflicts:'#10);
      For PN := 0 To MgConfL.N - 1 Do BufStr(M2, '#'#9 + MgConfL.E^[PN].Path + #10);
    End;
    If FileSave(GitPath('MERGE_MSG'), M2, 0, M2.N) Then ;
    BufFree(M2);
    ApplyCommit := 1; Exit;
  End;
  If PkNoCommit Then
  Begin
    ApplyCommit := 0; Exit;
  End;
  If Not IdxWriteTree(Tree) Then Die('unable to write tree');
  HT := Ours;
  If Not ShaIsZero(HT) And ToTree(HT) And ShaEq(HT, Tree) And Not PkAllowEmpty Then
  Begin
    ApplyCommit := 3; Exit;
  End;
  If Mode = 'revert' Then AId := AuthorIdent
  Else AId := C.AName + ' <' + C.AMail + '> ' + IStr(C.ATime) + ' ' + C.ATz;
  If ShaIsZero(Ours) Then CommitPN := 0
  Else
  Begin
    CommitPN := 1; CommitPar[0] := Ours;
  End;
  If PkEdit Then
  Begin
    If FileSave(GitPath('COMMIT_EDITMSG'), Msg, 0, Msg.N) Then ;
    If Not EditFile(GitPath('COMMIT_EDITMSG')) Then Quit(1);
    Msg.N := 0;
    If BufFromFile(GitPath('COMMIT_EDITMSG'), Msg) Then ;
    CleanMsg(Msg, 'strip');
  End;
  If Not MakeCommit(Tree, AId, CommitterIdent, Msg, NewH) Then Die('failed to write commit');
  If PkKind = 'rebase' Then
  Begin
    If Not UpdateRef('HEAD', NewH, 'rebase (pick): ' + MsgSubject(Msg)) Then Die('cannot update HEAD');
  End
  Else If Not UpdateRef('HEAD', NewH, PkKind + ': ' + MsgSubject(Msg)) Then Die('cannot update HEAD');
  PkResult := NewH;
  ApplyCommit := 0;
End;

{ revert d'un commit racine : eux = arbre vide }
Function MergeTreesEmptyTheirs(Const B, O : TSha) : Boolean;
Var BT, OT, TT : TFlat;
Begin
  FlatInit(BT); FlatInit(OT); FlatInit(TT);
  FlatOf(B, BT); FlatOf(O, OT);
  MergeTreesEmptyTheirs := MergeTrees(BT, OT, TT);
  FlatFree(BT); FlatFree(OT); FlatFree(TT);
End;

{ resume apres un commit applique (comme git commit) }
Procedure PickSummary(Const H : TSha);
Var C : TCI; M : TBuf;
Begin
  If Quiet Then Exit;
  BufInit(M);
  If CiRead(H, C, M) Then CommitSummary(H, C.PN = 0, True, C);
  BufFree(M);
End;

{ ==================================================================== }
{ Sequenceur (.git/sequencer) pour cherry-pick et revert                }
{ ==================================================================== }

Function SeqDir : String;
Begin
  SeqDir := GitPath('sequencer');
End;

Procedure SeqSave(Var L : TFlat; From : LongInt; Const Kind : String; Const Head : TSha);
Var B : TBuf; I : LongInt;
Begin
  MkDirs(SeqDir);
  BufInit(B);
  For I := From To L.N - 1 Do
  Begin
    If Kind = 'revert' Then BufStr(B, 'revert ') Else BufStr(B, 'pick ');
    BufStr(B, ShaHex(L.E^[I].Sha) + ' ' + SubjectOf(L.E^[I].Sha) + #10);
  End;
  If FileSave(SeqDir + '\todo', B, 0, B.N) Then ;
  If Not FileExist(SeqDir + '\head') Then
    If FileSaveStr(SeqDir + '\head', ShaHex(Head) + #10) Then ;
  B.N := 0;
  BufStr(B, '[options]'#10);
  If PkRecord Then BufStr(B, #9'record-origin = true'#10);
  If PkSignoff Then BufStr(B, #9'signoff = true'#10);
  If PkMainline > 0 Then BufStr(B, #9'mainline = ' + IStr(PkMainline) + #10);
  If PkAllowEmpty Then BufStr(B, #9'allow-empty = true'#10);
  If FileSave(SeqDir + '\opts', B, 0, B.N) Then ;
  BufFree(B);
End;

Procedure SeqLoad(Var L : TFlat; Var Kind : String);
Var B : TBuf; P, K : LongInt; S : String; H : TSha;
Begin
  L.N := 0; Kind := 'cherry-pick';
  BufInit(B);
  If FileLoad(SeqDir + '\todo', B) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do
    Begin
      If StartsWith(S, 'revert ') Then
      Begin
        Kind := 'revert'; S := Copy(S, 8, 255);
      End
      Else If StartsWith(S, 'pick ') Then S := Copy(S, 6, 255)
      Else Continue;
      If ShaParse(S, H) Then
      Begin
        K := FlatAdd(L, '');
        L.E^[K].Sha := H;
      End;
    End;
  End;
  B.N := 0;
  If FileLoad(SeqDir + '\opts', B) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do
    Begin
      S := TrimS(S);
      If S = 'record-origin = true' Then PkRecord := True
      Else If S = 'signoff = true' Then PkSignoff := True
      Else If S = 'allow-empty = true' Then PkAllowEmpty := True
      Else If StartsWith(S, 'mainline = ') Then PkMainline := StrToIntDef(Copy(S, 12, 5), 0);
    End;
  End;
  BufFree(B);
End;

Procedure SeqRemove;
Begin
  FileDel(SeqDir + '\todo'); FileDel(SeqDir + '\head'); FileDel(SeqDir + '\opts');
  FileDel(SeqDir + '\abort-safety');
  Dummy0 := Ord(FRmDir(SeqDir));
End;

{ applique la liste a partir de From ; rend le code de sortie }
Function SeqRun(Var L : TFlat; From : LongInt; Const Kind : String) : LongInt;
Var I, R : LongInt; M : TBuf; C : TCI; Head : TSha; Mode : String;
Begin
  SeqRun := 0;
  BufInit(M);
  If Kind = 'revert' Then Mode := 'revert' Else Mode := 'pick';
  If Not RefRead('HEAD', Head) Then Head := ShaZero;
  For I := From To L.N - 1 Do
  Begin
    If L.N > 1 Then SeqSave(L, I, Kind, Head);
    R := ApplyCommit(L.E^[I].Sha, Mode, M, C);
    If R = 0 Then
    Begin
      If Not PkNoCommit Then PickSummary(PkResult);
      Continue;
    End;
    If R = 2 Then
    Begin
      If Mode = 'revert' Then ErrLn('error: could not revert ' + ShortSubj(L.E^[I].Sha))
      Else ErrLn('error: could not apply ' + ShortSubj(L.E^[I].Sha));
      If L.N > 1 Then SeqSave(L, I, Kind, Head);
      ErrLn('fatal: ' + Kind + ' failed');
      SeqRun := 128; BufFree(M); Exit;
    End;
    If R = 3 Then
    Begin
      If FileSaveStr(GitPath('CHERRY_PICK_HEAD'), ShaHex(L.E^[I].Sha) + #10) Then ;
      If FileSave(GitPath('MERGE_MSG'), M, 0, M.N) Then ;
      If L.N > 1 Then SeqSave(L, I + 1, Kind, Head);
      StatusRun; StatusLong;
      ErrLn('The previous cherry-pick is now empty, possibly due to conflict resolution.');
      ErrLn('If you wish to commit it anyway, use:');
      ErrLn('');
      ErrLn('    git commit --allow-empty');
      ErrLn('');
      ErrLn('Otherwise, please use ''git cherry-pick --skip''');
      SeqRun := 1; BufFree(M); Exit;
    End;
    { conflit }
    If L.N > 1 Then SeqSave(L, I + 1, Kind, Head)
    Else If Not FileExist(SeqDir + '\head') Then
    Begin
      MkDirs(SeqDir);
      If FileSaveStr(SeqDir + '\head', ShaHex(Head) + #10) Then ;
      If FileSaveStr(SeqDir + '\todo', '') Then ;
    End;
    If Mode = 'revert' Then ErrLn('error: could not revert ' + ShortSubj(L.E^[I].Sha))
    Else ErrLn('error: could not apply ' + ShortSubj(L.E^[I].Sha));
    PickConflictHints;
    SeqRun := 1; BufFree(M); Exit;
  End;
  SeqRemove;
  BufFree(M);
End;

{ termine le commit en cours (--continue) }
Function SeqCommitCurrent(Const Kind : String) : Boolean;
Var H, Tree, NewH, HT : TSha; C : TCI; M, X : TBuf; AId, File1 : String;
Begin
  SeqCommitCurrent := True;
  If Kind = 'revert' Then File1 := 'REVERT_HEAD' Else File1 := 'CHERRY_PICK_HEAD';
  If Not FileExist(GitPath(File1)) Then Exit;
  IdxLoad;
  If IdxAnyConflict Then
  Begin
    ErrLn('error: Committing is not possible because you have unmerged files.');
    ErrLn('hint: Fix them up in the work tree, and then use ''git add/rm <file>''');
    ErrLn('hint: as appropriate to mark resolution and make a commit.');
    ErrLn('fatal: Exiting because of an unresolved conflict.');
    Quit(128);
  End;
  If Not ShaParse(FileFirst(GitPath(File1)), H) Then Exit;
  BufInit(M); BufInit(X);
  If Not CiRead(H, C, X) Then Die('could not read commit');
  If Not BufFromFile(GitPath('MERGE_MSG'), M) Then BufAppend(M, X, 0, X.N);
  CleanMsg(M, 'strip');
  If Not IdxWriteTree(Tree) Then Die('unable to write tree');
  If RefRead('HEAD', HT) Then
  Begin
    CommitPN := 1; CommitPar[0] := HT;
  End
  Else CommitPN := 0;
  If Kind = 'revert' Then AId := AuthorIdent
  Else AId := C.AName + ' <' + C.AMail + '> ' + IStr(C.ATime) + ' ' + C.ATz;
  If Not MakeCommit(Tree, AId, CommitterIdent, M, NewH) Then Die('failed to write commit');
  If Not UpdateRef('HEAD', NewH, 'commit: ' + MsgSubject(M)) Then Die('cannot update HEAD');
  FileDel(GitPath(File1));
  FileDel(GitPath('MERGE_MSG'));
  PickSummary(NewH);
  BufFree(M); BufFree(X);
End;

Procedure CmdPick(Const Kind : String);
Var I, R : LongInt; A, Seq : String; L : TFlat; H : TSha; K : LongInt; File1 : String;
Begin
  NeedWork;
  PkNoCommit := False; PkRecord := False; PkEdit := False; PkAllowEmpty := False; PkFF := False;
  PkSignoff := False; PkMainline := 0; PkKind := Kind;
  If Kind = 'revert' Then PkEdit := InTty;
  FlatInit(L);
  Seq := '';
  If Kind = 'revert' Then File1 := 'REVERT_HEAD' Else File1 := 'CHERRY_PICK_HEAD';
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-n') Or (A = '--no-commit') Then PkNoCommit := True
    Else If A = '-x' Then PkRecord := True
    Else If (A = '-e') Or (A = '--edit') Then PkEdit := True
    Else If A = '--no-edit' Then PkEdit := False
    Else If (A = '--allow-empty') Or (A = '--keep-redundant-commits') Or (A = '--allow-empty-message') Then PkAllowEmpty := True
    Else If A = '--ff' Then PkFF := True
    Else If (A = '-s') Or (A = '--signoff') Then PkSignoff := True
    Else If ((A = '-m') Or (A = '--mainline')) And (I + 1 < NArg) Then
    Begin
      PkMainline := StrToIntDef(Arg[I + 1], 0); Inc(I);
    End
    Else If (A = '--continue') Or (A = '--abort') Or (A = '--skip') Or (A = '--quit') Then Seq := A
    Else If (A = '-X') And (I + 1 < NArg) Then
    Begin
      If Arg[I + 1] = 'ours' Then MgFavor := 1 Else If Arg[I + 1] = 'theirs' Then MgFavor := 2;
      Inc(I);
    End
    Else If StartsWith(A, '--strategy') Or StartsWith(A, '--cleanup=') Or (A = '--rerere-autoupdate') Then
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else
    Begin
      { A..B : plage }
      If Pos('..', A) > 0 Then
      Begin
        RvReset;
        If Not RvArg(A, False) Then Die('bad revision ''' + A + '''');
        RvReverse := True;
        RvWalk;
        For K := 0 To RvN - 1 Do
        Begin
          R := FlatAdd(L, ''); L.E^[R].Sha := Nd^[RvOut^[K]].Sha;
        End;
        NdClear(NfSeen Or NfUnint Or NfAdded);
      End
      Else
      Begin
        If Not RevParse(A, H) Or Not ToCommit(H) Then Die('bad revision ''' + A + '''');
        R := FlatAdd(L, ''); L.E^[R].Sha := H;
      End;
    End;
    Inc(I);
  End;
  If Seq = '--abort' Then
  Begin
    If Not FileExist(SeqDir + '\head') And Not FileExist(GitPath(File1)) Then
    Begin
      ErrLn('error: no cherry-pick or revert in progress');
      ErrLn('fatal: ' + Kind + ' failed');
      Quit(128);
    End;
    If ShaParse(FileFirst(SeqDir + '\head'), H) Or RefRead('HEAD', H) Then
    Begin
      If Not CheckoutCommit(H, True, 'merge') Then Quit(128);
      If Not UpdateRef('HEAD', H, Kind + ': abort') Then ;
    End;
    FileDel(GitPath(File1)); FileDel(GitPath('MERGE_MSG'));
    SeqRemove;
    Exit;
  End;
  If Seq = '--quit' Then
  Begin
    FileDel(GitPath(File1));
    SeqRemove;
    Exit;
  End;
  If Seq = '--skip' Then
  Begin
    If Not FileExist(GitPath(File1)) And Not FileExist(SeqDir + '\todo') Then
    Begin
      ErrLn('error: no ' + Kind + ' in progress');
      ErrLn('fatal: ' + Kind + ' failed');
      Quit(128);
    End;
    If RefRead('HEAD', H) Then If Not CheckoutCommit(H, True, 'merge') Then Quit(128);
    FileDel(GitPath(File1)); FileDel(GitPath('MERGE_MSG'));
    SeqLoad(L, A);
    If L.N = 0 Then
    Begin
      SeqRemove; Exit;
    End;
    Quit(SeqRun(L, 0, Kind));
  End;
  If Seq = '--continue' Then
  Begin
    If Not FileExist(GitPath(File1)) And Not FileExist(SeqDir + '\todo') Then
    Begin
      ErrLn('error: no ' + Kind + ' in progress');
      ErrLn('fatal: ' + Kind + ' failed');
      Quit(128);
    End;
    If Not SeqCommitCurrent(Kind) Then Quit(1);
    SeqLoad(L, A);
    If L.N = 0 Then
    Begin
      SeqRemove; Exit;
    End;
    Quit(SeqRun(L, 0, Kind));
  End;
  If L.N = 0 Then
  Begin
    If Kind = 'revert' Then ErrLn('usage: git revert [--[no-]edit] [-n] [-m <parent-number>] [-s] [-S[<keyid>]] <commit>...')
    Else ErrLn('usage: git cherry-pick [--edit] [-n] [-m <parent-number>] [-s] [-x] [--ff]');
    Quit(129);
  End;
  If FileExist(GitPath('CHERRY_PICK_HEAD')) Or FileExist(GitPath('REVERT_HEAD')) Or FileExist(SeqDir + '\todo') Then
  Begin
    ErrLn('error: ' + Kind + ' is already in progress');
    ErrLn('hint: try "git ' + Kind + ' (--continue | --abort | --quit)"');
    ErrLn('fatal: ' + Kind + ' failed');
    Quit(128);
  End;
  If (Kind = 'revert') And Not PkNoCommit Then
  Begin
    { git revert ouvre l'editeur par defaut ; Zero Git aussi si -e }
  End;
  If RefRead('HEAD', H) Then
    If FileSaveStr(GitPath('ORIG_HEAD'), ShaHex(H) + #10) Then ;
  Quit(SeqRun(L, 0, Kind));
End;

Var
  X1 : TSha;

Function CountTodo : LongInt; Forward;

{ ==================================================================== }
{ git rebase (non interactif et -i), etat dans .git/rebase-merge        }
{ ==================================================================== }

Function RbDir : String;
Begin
  RbDir := GitPath('rebase-merge');
End;

Function RbFile(Const N : String) : String;
Begin
  RbFile := RbDir + '\' + N;
End;

Procedure RbPut(Const N, V : String);
Begin
  If FileSaveStr(RbFile(N), V + #10) Then ;
End;

Function RbGet(Const N : String) : String;
Begin
  RbGet := FileFirst(RbFile(N));
End;

Procedure RbClean;
Var L : TFlat; I : LongInt;
Begin
  FlatInit(L);
  DirList(RbDir, L, False);
  For I := 0 To L.N - 1 Do FileDel(RbDir + '\' + L.E^[I].Path);
  FlatFree(L);
  Dummy0 := Ord(FRmDir(RbDir));
End;

{ texte d'aide ajoute a la liste d'actions de rebase -i }
Procedure RbTodoHelp(Var B : TBuf; Const Range, Onto : String; N : LongInt);
Begin
  BufStr(B, #10'# Rebase ' + Range + ' onto ' + Onto + ' (' + Plural(N, 'command', 'commands') + ')'#10);
  BufStr(B, '#'#10'# Commands:'#10);
  BufStr(B, '# p, pick <commit> = use commit'#10);
  BufStr(B, '# r, reword <commit> = use commit, but edit the commit message'#10);
  BufStr(B, '# e, edit <commit> = use commit, but stop for amending'#10);
  BufStr(B, '# s, squash <commit> = use commit, but meld into previous commit'#10);
  BufStr(B, '# f, fixup [-C | -c] <commit> = like "squash" but keep only the previous'#10);
  BufStr(B, '#                    commit''s log message, unless -C is used, in which case'#10);
  BufStr(B, '#                    keep only this commit''s message; -c is same as -C but'#10);
  BufStr(B, '#                    opens the editor'#10);
  BufStr(B, '# x, exec <command> = run command (the rest of the line) using shell'#10);
  BufStr(B, '# b, break = stop here (continue rebase later with ''git rebase --continue'')'#10);
  BufStr(B, '# d, drop <commit> = remove commit'#10);
  BufStr(B, '#'#10'# These lines can be re-ordered; they are executed from top to bottom.'#10);
  BufStr(B, '#'#10'# If you remove a line here THAT COMMIT WILL BE LOST.'#10);
  BufStr(B, '#'#10'# However, if you remove everything, the rebase will be aborted.'#10'#'#10);
End;

{ fin du rebase : met la branche a jour et y revient }
Procedure RbFinish;
Var Head, Orig : TSha; HN, Onto : String;
Begin
  HN := RbGet('head-name');
  Onto := RbGet('onto');
  If Not RefRead('HEAD', Head) Then Head := ShaZero;
  If StartsWith(HN, 'refs/') Then
  Begin
    If Not RefRead(HN, Orig) Then Orig := ShaZero;
    If RefWrite(HN, Head) Then ;
    LogRef(HN, Orig, Head, 'rebase (finish): ' + HN + ' onto ' + Onto);
    SetHead(HN);
    LogRef('HEAD', Head, Head, 'rebase (finish): returning to ' + HN);
    ErrLn('Successfully rebased and updated ' + HN + '.');
  End
  Else ErrLn('Successfully rebased and updated detached HEAD.');
  RbClean;
End;

{ lit la prochaine commande de git-rebase-todo ; vrai s'il y en a une }
Function RbNext(Var Cmd, Rest : String; Var H : TSha) : Boolean;
Var B, O : TBuf; P, K : LongInt; S, Line : String; Found : Boolean;
Begin
  RbNext := False;
  BufInit(B); BufInit(O);
  If Not FileLoad(RbFile('git-rebase-todo'), B) Then
  Begin
    BufFree(B); BufFree(O); Exit;
  End;
  P := 0; Found := False; Line := '';
  While BufLine(B, P, S) Do
  Begin
    If Not Found Then
    Begin
      S := TrimS(S);
      If (S = '') Or (S[1] = '#') Then Continue;
      Found := True; Line := S;
      Continue;
    End;
    BufStr(O, S + #10);
  End;
  If Found Then
  Begin
    If FileSave(RbFile('git-rebase-todo'), O, 0, O.N) Then ;
    If FAppendStr(RbFile('done'), Line + #10) Then ;
    K := Pos(' ', Line);
    If K = 0 Then
    Begin
      Cmd := Line; Rest := '';
    End
    Else
    Begin
      Cmd := Copy(Line, 1, K - 1); Rest := TrimS(Copy(Line, K + 1, 255));
    End;
    Cmd := LowStr(Cmd);
    If Cmd = 'p' Then Cmd := 'pick'
    Else If Cmd = 'r' Then Cmd := 'reword'
    Else If Cmd = 'e' Then Cmd := 'edit'
    Else If Cmd = 's' Then Cmd := 'squash'
    Else If Cmd = 'f' Then Cmd := 'fixup'
    Else If Cmd = 'x' Then Cmd := 'exec'
    Else If Cmd = 'b' Then Cmd := 'break'
    Else If Cmd = 'd' Then Cmd := 'drop';
    H := ShaZero;
    If (Cmd <> 'exec') And (Cmd <> 'break') Then
    Begin
      S := Rest;
      If StartsWith(S, '-C ') Or StartsWith(S, '-c ') Then S := Copy(S, 4, 255);
      K := Pos(' ', S);
      If K > 0 Then S := Copy(S, 1, K - 1);
      If Not RevParse(S, H) Then Die('invalid line: ' + Line);
    End;
    RbNext := True;
  End;
  BufFree(B); BufFree(O);
End;

{ squash/fixup : fusionne le commit courant (HEAD) avec son parent }
Procedure RbSquash(Const Cmd : String; Const H : TSha; Var C : TCI);
Var Head, Tree, NewH : TSha; HC : TCI; HM, M, Msg : TBuf; AId : String; Edit : Boolean;
Begin
  { HEAD = commit applique ; son parent = commit precedent }
  BufInit(HM); BufInit(M); BufInit(Msg);
  If Not RefRead('HEAD', Head) Then Exit;
  If Not CiRead(Head, HC, HM) Then Exit;
  If HC.PN = 0 Then Exit;
  M.N := 0;
  If Not CiRead(HC.Par[0], C, M) Then Exit;
  Tree := HC.Tree;
  Edit := Cmd = 'squash';
  If Cmd = 'squash' Then
  Begin
    BufStr(Msg, '# This is a combination of 2 commits.'#10'# This is the 1st commit message:'#10#10);
    BufAppend(Msg, M, 0, M.N);
    BufStr(Msg, #10'# This is the commit message #2:'#10#10);
    BufAppend(Msg, HM, 0, HM.N);
  End
  Else BufAppend(Msg, M, 0, M.N);
  If Edit Then
  Begin
    If FileSave(GitPath('COMMIT_EDITMSG'), Msg, 0, Msg.N) Then ;
    If Not EditFile(GitPath('COMMIT_EDITMSG')) Then Quit(1);
    Msg.N := 0;
    If BufFromFile(GitPath('COMMIT_EDITMSG'), Msg) Then ;
  End;
  CleanMsg(Msg, 'strip');
  AId := C.AName + ' <' + C.AMail + '> ' + IStr(C.ATime) + ' ' + C.ATz;
  CommitPN := C.PN;
  For Dummy0 := 0 To C.PN - 1 Do CommitPar[Dummy0] := C.Par[Dummy0];
  If Not MakeCommit(Tree, AId, CommitterIdent, Msg, NewH) Then Die('failed to write commit');
  If Not UpdateRef('HEAD', NewH, 'rebase (' + Cmd + '): ' + MsgSubject(Msg)) Then Die('cannot update HEAD');
  BufFree(HM); BufFree(M); BufFree(Msg);
End;

{ execute la liste ; rend le code de sortie }
Function RbRun : LongInt;
Var Cmd, Rest : String; H, Head, Par : TSha; R : LongInt; M : TBuf; C : TCI; N, Tot : LongInt;
Begin
  RbRun := 0;
  BufInit(M);
  PkKind := 'rebase'; PkNoCommit := False; PkRecord := False; PkAllowEmpty := False;
  PkFF := True; PkSignoff := False; PkMainline := 0;
  While RbNext(Cmd, Rest, H) Do
  Begin
    N := StrToIntDef(RbGet('msgnum'), 0) + 1;
    RbPut('msgnum', IStr(N));
    Tot := StrToIntDef(RbGet('end'), 0);
    If Not Quiet And ErrTty Then ErrS('Rebasing (' + IStr(N) + '/' + IStr(Tot) + ')'#13);
    If Cmd = 'drop' Then Continue;
    If Cmd = 'break' Then
    Begin
      ProgEnd;
      If Not RefRead('HEAD', Head) Then Head := ShaZero;
      ErrLn('Stopped at ' + Short(Head) + '...  ' + SubjectOf(Head));
      RbRun := 0; BufFree(M); Exit;
    End;
    If Cmd = 'exec' Then
    Begin
      ProgEnd;
      ErrLn('Executing: ' + Rest);
      OutFlush;
      R := RunShell(Rest);
      If R <> 0 Then
      Begin
        ErrLn('warning: execution failed: ' + Rest);
        ErrLn('You can fix the problem, and then run');
        ErrLn('');
        ErrLn('  git rebase --continue');
        ErrLn('');
        RbRun := 1; BufFree(M); Exit;
      End;
      Continue;
    End;
    RbPut('stopped-sha', ShaHex(H));
    PkEdit := Cmd = 'reword';
    PkFF := (Cmd = 'pick') Or (Cmd = 'edit') Or (Cmd = 'reword');
    If PkEdit Then PkFF := False;
    R := ApplyCommit(H, 'pick', M, C);
    If R = 3 Then
    Begin
      { commit devenu vide : ignore, comme git }
      If Not Quiet Then ;
      R := 0;
      Continue;
    End;
    If R = 2 Then
    Begin
      ProgEnd;
      ErrLn('error: could not apply ' + ShortSubj(H));
      RbRun := 1; BufFree(M); Exit;
    End;
    If R = 1 Then
    Begin
      ProgEnd;
      If (Cmd = 'squash') Or (Cmd = 'fixup') Then RbPut('amend-type', Cmd);
      ErrLn('error: could not apply ' + ShortSubj(H));
      PickConflictHints;
      ErrLn('Could not apply ' + ShortSubj(H));
      RbRun := 1; BufFree(M); Exit;
    End;
    If (Cmd = 'squash') Or (Cmd = 'fixup') Then RbSquash(Cmd, H, C);
    If Cmd = 'edit' Then
    Begin
      ProgEnd;
      RbPut('amend', ShaHex(PkResult));
      ErrLn('Stopped at ' + ShortSubj(H));
      ErrLn('You can amend the commit now, with');
      ErrLn('');
      ErrLn('  git commit --amend ');
      ErrLn('');
      ErrLn('Once you are satisfied with your changes, run');
      ErrLn('');
      ErrLn('  git rebase --continue');
      RbRun := 0; BufFree(M); Exit;
    End;
  End;
  ProgEnd;
  RbFinish;
  BufFree(M);
End;


{ --continue : valide le commit arrete en conflit }
Procedure RbContinueCommit;
Var H, Tree, HT, NewH : TSha; C : TCI; M : TBuf; AId, Am : String;
Begin
  IdxLoad;
  If IdxAnyConflict Then
  Begin
    ErrLn('error: Committing is not possible because you have unmerged files.');
    ErrLn('hint: Fix them up in the work tree, and then use ''git add/rm <file>''');
    ErrLn('hint: as appropriate to mark resolution and make a commit.');
    ErrLn('fatal: Exiting because of an unresolved conflict.');
    Quit(128);
  End;
  If Not ShaParse(RbGet('stopped-sha'), H) Then Exit;
  If Not IdxWriteTree(Tree) Then Die('unable to write tree');
  If Not RefRead('HEAD', HT) Then HT := ShaZero;
  Am := RbGet('amend');
  If Am <> '' Then
  Begin
    { arret "edit" : l'utilisateur a peut-etre deja modifie le commit }
    FileDel(RbFile('amend'));
    X1 := HT;
    If ToTree(X1) And ShaEq(X1, Tree) Then Exit;
  End;
  X1 := HT;
  If Not ShaIsZero(X1) And ToTree(X1) And ShaEq(X1, Tree) Then Exit;
  BufInit(M);
  If Not CiRead(H, C, M) Then Die('could not read commit');
  If FileExist(GitPath('MERGE_MSG')) Then
  Begin
    M.N := 0;
    If BufFromFile(GitPath('MERGE_MSG'), M) Then ;
  End;
  CleanMsg(M, 'strip');
  AId := C.AName + ' <' + C.AMail + '> ' + IStr(C.ATime) + ' ' + C.ATz;
  If Not ShaIsZero(HT) Then
  Begin
    CommitPN := 1; CommitPar[0] := HT;
  End
  Else CommitPN := 0;
  If Not MakeCommit(Tree, AId, CommitterIdent, M, NewH) Then Die('failed to write commit');
  If Not UpdateRef('HEAD', NewH, 'rebase (continue): ' + MsgSubject(M)) Then Die('cannot update HEAD');
  FileDel(GitPath('MERGE_MSG'));
  If RbGet('amend-type') <> '' Then
  Begin
    RbSquash(RbGet('amend-type'), H, C);
    FileDel(RbFile('amend-type'));
  End;
  BufFree(M);
End;

Procedure CmdRebase;
Var I, K, N : LongInt; A, Onto, Upstream, Branch, Seq, HN, OntoName, Range : String; Inter, Force, Root, KeepBase : Boolean;
    UpH, OntoH, Head, Base, H : TSha; B : TBuf; L : TFlat; C : TCI;
Begin
  NeedWork;
  Onto := ''; Upstream := ''; Branch := ''; Seq := ''; Inter := False; Force := False; Root := False; KeepBase := False;
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-i') Or (A = '--interactive') Then Inter := True
    Else If (A = '--onto') And (I + 1 < NArg) Then
    Begin
      Onto := Arg[I + 1]; Inc(I);
    End
    Else If StartsWith(A, '--onto=') Then Onto := Copy(A, 8, 255)
    Else If (A = '--continue') Or (A = '--abort') Or (A = '--skip') Or (A = '--quit') Or (A = '--edit-todo') Or (A = '--show-current-patch') Then Seq := A
    Else If (A = '-f') Or (A = '--force-rebase') Or (A = '--no-ff') Then Force := True
    Else If A = '--root' Then Root := True
    Else If A = '--keep-base' Then KeepBase := True
    Else If (A = '-q') Or (A = '--quiet') Then Quiet := True
    Else If (A = '-x') Or (A = '--exec') Then Inc(I)
    Else If (A = '-v') Or (A = '--verbose') Or (A = '--stat') Or (A = '-n') Or (A = '--no-stat') Or
            (A = '--autostash') Or (A = '--no-autostash') Or (A = '--autosquash') Or (A = '--no-autosquash') Or
            (A = '-m') Or (A = '--merge') Or StartsWith(A, '--strategy') Or (A = '--fork-point') Or
            (A = '--no-fork-point') Or (A = '--rebase-merges') Or (A = '--no-rebase-merges') Or
            (A = '--update-refs') Or (A = '--signoff') Or (A = '--committer-date-is-author-date') Or
            (A = '--reset-author-date') Or (A = '--empty=drop') Or (A = '--empty=keep') Or (A = '--empty=stop') Then
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else If Upstream = '' Then Upstream := A
    Else If Branch = '' Then Branch := A
    Else Die('too many arguments');
    Inc(I);
  End;
  If Seq <> '' Then
  Begin
    If Not DirExist(RbDir) Then
    Begin
      ErrLn('fatal: No rebase in progress?');
      Quit(128);
    End;
    If Seq = '--abort' Then
    Begin
      If ShaParse(RbGet('orig-head'), H) Then
      Begin
        HN := RbGet('head-name');
        If Not CheckoutCommit(H, True, 'merge') Then Quit(128);
        If StartsWith(HN, 'refs/') Then
        Begin
          If Not RefRead('HEAD', Head) Then Head := ShaZero;
          SetHead(HN);
          LogRef('HEAD', Head, H, 'rebase (abort): returning to ' + HN);
        End
        Else DetachHead(H, 'rebase (abort): returning to ' + ShaHex(H));
      End;
      RbClean;
      FileDel(GitPath('MERGE_MSG'));
      Exit;
    End;
    If Seq = '--quit' Then
    Begin
      RbClean; Exit;
    End;
    If Seq = '--edit-todo' Then
    Begin
      If Not EditFile(RbFile('git-rebase-todo')) Then Quit(1);
      Exit;
    End;
    If Seq = '--show-current-patch' Then
    Begin
      NArg := 2; Arg[1] := RbGet('stopped-sha');
      CmdLog(True, False); Exit;
    End;
    If Seq = '--skip' Then
    Begin
      If RefRead('HEAD', H) Then If Not CheckoutCommit(H, True, 'merge') Then Quit(128);
      FileDel(GitPath('MERGE_MSG'));
      FileDel(RbFile('amend-type'));
      Quit(RbRun);
    End;
    { --continue }
    RbContinueCommit;
    Quit(RbRun);
  End;
  If DirExist(RbDir) Or DirExist(GitPath('rebase-apply')) Then
  Begin
    ErrLn('fatal: It seems that there is already a rebase-merge directory, and');
    ErrLn('I wonder if you are in the middle of another rebase.  If that is the');
    ErrLn('case, please try');
    ErrLn(#9'git rebase (--continue | --abort | --skip)');
    ErrLn('If that is not the case, please');
    ErrLn(#9'rm -fr "' + GitShowPath2(RbDir) + '"');
    ErrLn('and run me again.  I am stopping in case you still have something');
    ErrLn('valuable there.');
    Quit(128);
  End;
  { branche a rebaser }
  If Branch <> '' Then
  Begin
    If Not RefRead('refs/heads/' + Branch, H) Then Die('invalid upstream ''' + Branch + '''');
    If HeadRef <> 'refs/heads/' + Branch Then
      If Not DoSwitch(H, 'refs/heads/' + Branch, Branch, False, False) Then Quit(1);
  End;
  { modifications locales }
  StatusCompute(0);
  If (StStaged.N > 0) Or (StUnstaged.N > 0) Or (StUnmerged.N > 0) Then
  Begin
    ErrLn('error: cannot rebase: You have unstaged changes.');
    ErrLn('error: Please commit or stash them.');
    Quit(1);
  End;
  If Not RefRead('HEAD', Head) Then Die('invalid upstream ''HEAD''');
  If Upstream = '' Then
  Begin
    If Root Then UpH := ShaZero
    Else
    Begin
      A := UpstreamOf(HeadBranch);
      If A = '' Then
      Begin
        ErrLn('There is no tracking information for the current branch.');
        ErrLn('Please specify which branch you want to rebase against.');
        ErrLn('See git-rebase(1) for details.');
        ErrLn('');
        ErrLn('    git rebase ''<branch>''');
        ErrLn('');
        ErrLn('If you wish to set tracking information for this branch you can do so with:');
        ErrLn('');
        ErrLn('    git branch --set-upstream-to=<remote>/<branch> ' + HeadBranch);
        ErrLn('');
        Quit(1);
      End;
      Upstream := ShortRef(A);
      If Not RefRead(A, UpH) Then Die('invalid upstream ''' + Upstream + '''');
    End;
  End
  Else If Not RevParse(Upstream, UpH) Or Not ToCommit(UpH) Then Die('invalid upstream ''' + Upstream + '''');
  If Onto = '' Then
  Begin
    OntoH := UpH; OntoName := Upstream;
    If KeepBase Then
      If MergeBase1(UpH, Head, Base) Then OntoH := Base;
  End
  Else
  Begin
    If Not RevParse(Onto, OntoH) Or Not ToCommit(OntoH) Then Die('invalid upstream ''' + Onto + '''');
    OntoName := Onto;
  End;
  { a jour ? }
  If Not Inter And Not Force And Not Root And MergeBase1(OntoH, Head, Base) And ShaEq(Base, OntoH) And
     ((Onto = '') Or ShaEq(UpH, OntoH)) Then
  Begin
    If HeadBranch <> '' Then OutLn('Current branch ' + HeadBranch + ' is up to date.')
    Else OutLn('HEAD is up to date.');
    Exit;
  End;
  { commits a rejouer : upstream..HEAD, sans fusions, du plus ancien au plus recent }
  RvReset;
  ListAdd(RvInc, Head);
  If Not ShaIsZero(UpH) Then ListAdd(RvExc, UpH);
  RvMaxPar := 1; RvTopo := True; RvReverse := True;
  RvWalk;
  FlatInit(L);
  For K := 0 To RvN - 1 Do
  Begin
    N := FlatAdd(L, ''); L.E^[N].Sha := Nd^[RvOut^[K]].Sha;
  End;
  NdClear(NfSeen Or NfUnint Or NfAdded);
  { etat }
  MkDirs(RbDir);
  HN := HeadRef;
  If HN = '' Then HN := 'detached HEAD';
  RbPut('head-name', HN);
  RbPut('onto', ShaHex(OntoH));
  RbPut('orig-head', ShaHex(Head));
  RbPut('msgnum', '0');
  RbPut('end', IStr(L.N));
  If Inter Then RbPut('interactive', '');
  If FileSaveStr(GitPath('ORIG_HEAD'), ShaHex(Head) + #10) Then ;
  BufInit(B);
  For K := 0 To L.N - 1 Do BufStr(B, 'pick ' + Short(L.E^[K].Sha) + ' ' + SubjectOf(L.E^[K].Sha) + #10);
  If Inter Then
  Begin
    Range := Short(UpH) + '..' + Short(Head);
    RbTodoHelp(B, Range, Short(OntoH), L.N);
  End;
  If FileSave(RbFile('git-rebase-todo'), B, 0, B.N) Then ;
  If Inter Then
  Begin
    If Not EditFile(RbFile('git-rebase-todo')) Then
    Begin
      RbClean; Quit(1);
    End;
    { liste vide : abandon }
    B.N := 0;
    If BufFromFile(RbFile('git-rebase-todo'), B) Then ;
    CleanMsg(B, 'strip');
    If B.N = 0 Then
    Begin
      RbClean;
      OutLn('Nothing to do');
      Quit(1);
    End;
    K := 0;
    While BufLine(B, K, A) Do Inc(N);
    RbPut('end', IStr(CountTodo));
  End;
  BufFree(B);
  { HEAD detachee sur onto }
  If Not CheckoutCommit(OntoH, False, 'checkout') Then
  Begin
    RbClean; Quit(1);
  End;
  DetachHead(OntoH, 'rebase (start): checkout ' + OntoName);
  Quit(RbRun);
End;

Function CountTodo : LongInt;
Var B : TBuf; P, N : LongInt; S : String;
Begin
  BufInit(B); N := 0;
  If FileLoad(RbFile('git-rebase-todo'), B) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do
    Begin
      S := TrimS(S);
      If (S <> '') And (S[1] <> '#') Then Inc(N);
    End;
  End;
  BufFree(B);
  CountTodo := N;
End;

{ ==================================================================== }
{ git stash (format de git : commits W, I et U, refs/stash)             }
{ ==================================================================== }

Function StashRef(Const Spec : String; Var H : TSha; Var Idx1 : LongInt) : Boolean;
Var S : String; K : LongInt;
Begin
  StashRef := False;
  S := Spec;
  If S = '' Then S := 'stash@{0}';
  If IsDigits(S) Then S := 'stash@{' + S + '}';
  Idx1 := 0;
  K := Pos('@{', S);
  If K > 0 Then Idx1 := StrToIntDef(Copy(S, K + 2, Length(S) - K - 2), 0);
  RlLoad('refs/stash');
  If (Idx1 < 0) Or (Idx1 >= RlN) Then Exit;
  H := Rl^[Idx1].New;
  StashRef := True;
End;

Procedure NoStash(Const Spec : String);
Begin
  If Spec = '' Then
  Begin
    ErrLn('error: No stash entries found.'); Quit(1);
  End;
  ErrLn('error: ' + Spec + ' is not a valid reference'); Quit(1);
End;

Function StashLabel(Var Br : String) : String;
Var H : TSha; R : String;
Begin
  Br := HeadBranch;
  If HeadRef = '' Then Br := '(no branch)';
  If RefRead('HEAD', H) Then R := Short(H) + ' ' + SubjectOf(H) Else R := '';
  StashLabel := R;
End;

Procedure StashPush(Const Msg : String; Untracked, KeepIndex, Q : Boolean; IncludeIgnored : Boolean);
Var Head, ITree, WTree, UTree, IH, UH, WH : TSha; F, UF : TFlat; I, K : LongInt; P, Br, Lbl, WMsg : String;
    M : TBuf; HaveU : Boolean; H : TSha; Sz, Tm : LongInt;
Begin
  If Not RefRead('HEAD', Head) Then
  Begin
    ErrLn('You do not have the initial commit yet'); Quit(1);
  End;
  IdxLoad;
  If IdxAnyConflict Then
  Begin
    For I := 0 To Idx.N - 1 Do
      If (Idx.E^[I].Flag <> 0) And ((I = 0) Or (Idx.E^[I - 1].Path <> Idx.E^[I].Path)) Then
        ErrLn(U(Idx.E^[I].Path) + ': needs merge');
    ErrLn('error: could not write index'); Quit(1);
  End;
  If Untracked Then StatusCompute(1) Else StatusCompute(0);
  If IncludeIgnored Then StatusCompute(2);
  HaveU := Untracked And (StUntracked.N > 0);
  If (StStaged.N = 0) And (StUnstaged.N = 0) And Not HaveU Then
  Begin
    If Not Q Then OutLn('No local changes to save');
    Exit;
  End;
  Lbl := StashLabel(Br);
  { I : l'index }
  If Not IdxWriteTree(ITree) Then Die('unable to write tree');
  BufInit(M);
  BufStr(M, 'index on ' + Br + ': ' + Lbl + #10);
  CommitPN := 1; CommitPar[0] := Head;
  If Not MakeCommit(ITree, LogIdent, LogIdent, M, IH) Then Die('Cannot save the current index state');
  { U : fichiers non suivis }
  If HaveU Then
  Begin
    FlatInit(UF);
    For I := 0 To StUntracked.N - 1 Do
    Begin
      P := StUntracked.E^[I].Path;
      If Not StoreFile(P, H) Then Continue;
      K := FlatAdd(UF, P); UF.E^[K].Sha := H; UF.E^[K].Mode := $81A4;
    End;
    FlatSort(UF);
    If Not TreeFromFlat(UF, UTree) Then Die('Cannot save the untracked files');
    M.N := 0;
    BufStr(M, 'untracked files on ' + Br + ': ' + Lbl + #10);
    CommitPN := 0;
    If Not MakeCommit(UTree, LogIdent, LogIdent, M, UH) Then Die('Cannot save the untracked files');
  End;
  { W : dossier de travail (fichiers suivis) }
  FlatInit(F);
  IdxToFlat(F);
  For I := F.N - 1 DownTo 0 Do
  Begin
    P := F.E^[I].Path;
    If F.E^[I].Mode = $E000 Then Continue;
    If Not WorkExists(P) Then
    Begin
      Move(F.E^[I + 1], F.E^[I], (F.N - I - 1) * SizeOf(TFlatE)); Dec(F.N);
      Continue;
    End;
    K := IdxFind(P);
    If WorkDirty(P) Then
    Begin
      If StoreFile(P, H) Then F.E^[I].Sha := H;
    End;
  End;
  If Not TreeFromFlat(F, WTree) Then Die('Cannot save the current worktree state');
  If Msg <> '' Then WMsg := 'On ' + Br + ': ' + Msg Else WMsg := 'WIP on ' + Br + ': ' + Lbl;
  M.N := 0;
  BufStr(M, WMsg + #10);
  CommitPN := 2; CommitPar[0] := Head; CommitPar[1] := IH;
  If HaveU Then
  Begin
    CommitPN := 3; CommitPar[2] := UH;
  End;
  If Not MakeCommit(WTree, LogIdent, LogIdent, M, WH) Then Die('Cannot save the current worktree state');
  { refs/stash + journal (toujours journalise) }
  If Not RefRead('refs/stash', H) Then H := ShaZero;
  If Not RefWrite('refs/stash', WH) Then Die('Cannot save the current status');
  MkDirs(ParentOf(GitPath('logs/refs/stash')));
  If FAppendStr(GitPath('logs/refs/stash'), ShaHex(H) + ' ' + ShaHex(WH) + ' ' + LogIdent + #9 + WMsg + #10) Then ;
  If Not Q Then OutLn('Saved working directory and index state ' + U(WMsg));
  { remise a HEAD }
  If Not CheckoutCommit(Head, True, 'reset') Then Die('Cannot reset');
  If HaveU Then
    For I := 0 To StUntracked.N - 1 Do
    Begin
      P := StUntracked.E^[I].Path;
      If (P <> '') And (P[Length(P)] = '/') Then Continue;
      RemoveWorkFile(P);
    End;
  If KeepIndex Then
  Begin
    FlatInit(UF);
    If TreeFlat(ITree, '', UF) Then
    Begin
      FlatSort(UF);
      For I := 0 To UF.N - 1 Do
      Begin
        K := IdxFind(UF.E^[I].Path);
        If (K >= 0) And ShaEq(Idx.E^[K].Sha, UF.E^[I].Sha) Then Continue;
        If CheckoutFile(UF.E^[I].Path, UF.E^[I].Sha, UF.E^[I].Mode) Then ;
      End;
      IdxSave;
    End;
  End;
  BufFree(M);
End;

{ applique un remisage ; rend 0 succes, 1 conflit, 2 refus }
Function StashApply(Const W : TSha; WithIndex, Q : Boolean) : LongInt;
Var C : TCI; M : TBuf; Base, IH, UH, Head, T : TSha; HT, UF, IF1 : TFlat; I, K : LongInt; P : String;
Begin
  StashApply := 2;
  BufInit(M);
  If Not CiRead(W, C, M) Or (C.PN < 2) Then Die(ShaHex(W) + ' is not a stash-like commit');
  Base := C.Par[0]; IH := C.Par[1];
  If C.PN > 2 Then UH := C.Par[2] Else UH := ShaZero;
  If Not RefRead('HEAD', Head) Then Die('no HEAD');
  If MergeActive Then
  Begin
    ErrLn('error: Cannot apply a stash in the middle of a merge'); Exit;
  End;
  { fichiers non suivis du remisage : ne doivent pas exister }
  FlatInit(UF);
  If Not ShaIsZero(UH) Then
  Begin
    FlatOf(UH, UF);
    For I := 0 To UF.N - 1 Do
      If WorkExists(UF.E^[I].Path) Then
      Begin
        ErrLn(U(UF.E^[I].Path) + ' already exists, no checkout');
        ErrLn('error: could not restore untracked files from stash');
        Exit;
      End;
  End;
  MgNameO := 'Updated upstream'; MergeOurName := 'Updated upstream';
  MgNameT := 'Stashed changes';
  MgQuiet := False;
  If Not MergeCommits(Base, Head, W) Then Exit;
  MergeOurName := 'HEAD';
  { fichiers non suivis }
  For I := 0 To UF.N - 1 Do
    If WriteWorkOnly(UF.E^[I].Path, UF.E^[I].Sha, UF.E^[I].Mode) Then ;
  If MgConflicts > 0 Then
  Begin
    StashApply := 1;
    Exit;
  End;
  IdxLoad;
  FlatInit(HT);
  FlatOf(Head, HT);
  If WithIndex Then
  Begin
    { index du remisage applique sur l'index }
    FlatInit(IF1);
    FlatOf(IH, IF1);
    For I := 0 To IF1.N - 1 Do
    Begin
      K := FlatFind(HT, IF1.E^[I].Path);
      If (K >= 0) And ShaEq(HT.E^[K].Sha, IF1.E^[I].Sha) Then
      Begin
        IdxSet(IF1.E^[I].Path, HT.E^[K].Sha, HT.E^[K].Mode, 0, 0);
        Continue;
      End;
      IdxSet(IF1.E^[I].Path, IF1.E^[I].Sha, IF1.E^[I].Mode, 0, 0);
    End;
    For I := Idx.N - 1 DownTo 0 Do
    Begin
      If I >= Idx.N Then Continue;
      P := Idx.E^[I].Path;
      If (FlatFind(IF1, P) < 0) And (FlatFind(HT, P) >= 0) Then IdxRemove(P)
      Else If (FlatFind(IF1, P) < 0) And (FlatFind(HT, P) < 0) Then
        { ajoute dans le dossier de travail seulement } ;
    End;
    FlatFree(IF1);
  End
  Else
  Begin
    { index remis a HEAD, sauf les nouveaux fichiers }
    For I := Idx.N - 1 DownTo 0 Do
    Begin
      If I >= Idx.N Then Continue;
      P := Idx.E^[I].Path;
      K := FlatFind(HT, P);
      If K >= 0 Then
      Begin
        If Not ShaEq(Idx.E^[I].Sha, HT.E^[K].Sha) Or (Idx.E^[I].Mode <> HT.E^[K].Mode) Then
          IdxSet(P, HT.E^[K].Sha, HT.E^[K].Mode, 0, 0);
      End;
    End;
    For I := 0 To HT.N - 1 Do
      If Not IdxHas(HT.E^[I].Path) Then IdxSet(HT.E^[I].Path, HT.E^[I].Sha, HT.E^[I].Mode, 0, 0);
  End;
  IdxSave;
  FlatFree(HT); FlatFree(UF);
  BufFree(M);
  If Not Q Then
  Begin
    StatusRun; StatusLong;
  End;
  StashApply := 0;
End;

Procedure StashDrop(Idx1 : LongInt; Q : Boolean);
Var H : TSha; I : LongInt;
Begin
  RlLoad('refs/stash');
  If Idx1 >= RlN Then Exit;
  H := Rl^[Idx1].New;
  For I := Idx1 To RlN - 2 Do Rl^[I] := Rl^[I + 1];
  Dec(RlN);
  If RlN = 0 Then
  Begin
    DeleteRef('refs/stash');
    FileDel(GitPath('logs/refs/stash'));
  End
  Else
  Begin
    { l'entree suivante devient la plus recente }
    If Idx1 = 0 Then If RefWrite('refs/stash', Rl^[0].New) Then ;
    If Idx1 < RlN Then
      If Idx1 > 0 Then Rl^[Idx1 - 1].Old := Rl^[Idx1].New;
    RlSave('refs/stash');
  End;
  If Not Q Then OutLn('Dropped refs/stash@{' + IStr(Idx1) + '} (' + ShaHex(H) + ')');
End;

Procedure CmdStash;
Var I, K, R : LongInt; A, Sub, Msg, Spec, Br : String; Untracked, KeepIndex, WithIndex, Q, Patch, IncIgn : Boolean;
    H, X : TSha; C : TCI; M : TBuf; Args : TFlat;
Begin
  NeedWork;
  Sub := ''; Msg := ''; Spec := ''; Untracked := False; KeepIndex := False; WithIndex := False; Q := Quiet;
  Patch := False; IncIgn := False;
  FlatInit(Args);
  I := 1;
  If (NArg > 1) And (Arg[1] <> '') And (Arg[1][1] <> '-') Then
  Begin
    Sub := Arg[1]; I := 2;
  End;
  If Sub = 'save' Then Sub := 'push';
  While I < NArg Do
  Begin
    A := Arg[I];
    If ((A = '-m') Or (A = '--message')) And (I + 1 < NArg) Then
    Begin
      Msg := ToUtf8(Arg[I + 1]); Inc(I);
    End
    Else If StartsWith(A, '--message=') Then Msg := ToUtf8(Copy(A, 11, 255))
    Else If (A = '-u') Or (A = '--include-untracked') Then Untracked := True
    Else If (A = '-a') Or (A = '--all') Then
    Begin
      Untracked := True; IncIgn := True;
    End
    Else If (A = '-k') Or (A = '--keep-index') Then KeepIndex := True
    Else If A = '--no-keep-index' Then KeepIndex := False
    Else If A = '--index' Then WithIndex := True
    Else If (A = '-q') Or (A = '--quiet') Then Q := True
    Else If (A = '-p') Or (A = '--patch') Then
    Begin
      If (Sub = 'show') Then Patch := True
      Else Die('interactive stash is not supported by Zero Git');
    End
    Else If (A = '--stat') Or (A = '--name-only') Or (A = '--name-status') Or (A = '--include-untracked') Then
    Else If A = '--' Then
    Begin
      Inc(I);
      While I < NArg Do
      Begin
        PsAdd(Arg[I]); Inc(I);
      End;
      Break;
    End
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else FlatAdd(Args, A);
    Inc(I);
  End;
  If (Sub = '') Or (Sub = 'push') Then
  Begin
    If (Sub = 'push') And (Args.N > 0) Then Die('Zero Git: stash push <pathspec> is not supported');
    If Args.N > 0 Then Msg := ToUtf8(Args.E^[0].Path);
    StashPush(Msg, Untracked, KeepIndex, Q, IncIgn);
    Exit;
  End;
  If Args.N > 0 Then Spec := Args.E^[0].Path;
  If Sub = 'list' Then
  Begin
    RlLoad('refs/stash');
    For I := 0 To RlN - 1 Do OutLn(Clr(CYellow, 'stash@{' + IStr(I) + '}') + ': ' + U(Rl^[I].Msg));
    Exit;
  End;
  If Sub = 'clear' Then
  Begin
    DeleteRef('refs/stash');
    FileDel(GitPath('logs/refs/stash'));
    Exit;
  End;
  If Sub = 'create' Then Die('Zero Git: use git stash push');
  If Sub = 'store' Then
  Begin
    If Not RevParse(Spec, H) Then Die('Cannot update refs/stash with ' + Spec);
    If Not RefRead('refs/stash', X) Then X := ShaZero;
    If Msg = '' Then Msg := 'Created via "git stash store".';
    If RefWrite('refs/stash', H) Then ;
    If FAppendStr(GitPath('logs/refs/stash'), ShaHex(X) + ' ' + ShaHex(H) + ' ' + LogIdent + #9 + Msg + #10) Then ;
    Exit;
  End;
  If Not StashRef(Spec, H, K) Then NoStash(Spec);
  If Sub = 'show' Then
  Begin
    BufInit(M);
    If Not CiRead(H, C, M) Then Die('not a stash');
    DfDefaults;
    DqCommits(C.Par[0], H);
    If Patch Then OutPatch
    Else
    Begin
      OutStat(False);
    End;
    BufFree(M);
    Exit;
  End;
  If (Sub = 'apply') Or (Sub = 'pop') Then
  Begin
    R := StashApply(H, WithIndex, Q);
    If R = 2 Then Quit(1);
    If R = 1 Then
    Begin
      If Sub = 'pop' Then OutLn('The stash entry is kept in case you need it again.');
      Quit(1);
    End;
    If Sub = 'pop' Then StashDrop(K, Q);
    Exit;
  End;
  If Sub = 'drop' Then
  Begin
    StashDrop(K, Q); Exit;
  End;
  If Sub = 'branch' Then
  Begin
    If Args.N < 1 Then Die('No branch name specified');
    Br := Args.E^[0].Path;
    If Args.N > 1 Then Spec := Args.E^[1].Path Else Spec := '';
    If Not StashRef(Spec, H, K) Then NoStash(Spec);
    BufInit(M);
    If Not CiRead(H, C, M) Then Die('not a stash');
    If Not CheckoutCommit(C.Par[0], False, 'checkout') Then Quit(1);
    CreateBranch(Br, ShaHex(C.Par[0]), False, False, True);
    If Not RefRead('HEAD', X) Then X := ShaZero;
    SetHead('refs/heads/' + Br);
    LogRef('HEAD', X, C.Par[0], 'checkout: moving to ' + Br);
    SayErr('Switched to a new branch ''' + Br + '''');
    R := StashApply(H, True, Q);
    If R = 0 Then StashDrop(K, Q);
    BufFree(M);
    Quit(R);
  End;
  ErrLn('error: unknown subcommand: `' + Sub + '''');
  Quit(129);
End;

{ ==================================================================== }
{ Expressions regulieres (POSIX de base -G, etendues -E, fixes -F)      }
{ ==================================================================== }

{ arbre : un noeud est un atome (litteral, point, classe, ancre) ou un
  groupe (alternatives = sequences de noeuds), avec un quantificateur
  Mn..Mx ; la recherche est un retour arriere avec une pile de
  continuations }

Const
  RkLit = 1;
  RkAny = 2;
  RkSet = 3;
  RkBol = 4;
  RkEol = 5;
  RkGroup = 6;
  RkWordB = 7;
  RkNWordB = 8;
  RkWStart = 9;
  RkWEnd = 10;
  MaxRN = 400;
  MaxRSeq = 200;
  MaxRItem = 600;
  MaxRAlt = 200;
  MaxCont = 400;

Type
  TRNode = Record
    K : Byte;
    C : Byte;
    Bits : Array[0..31] Of Byte;
    Mn, Mx : LongInt;
    Alt0, AltN : LongInt;
  End;

Var
  RN : Array[0..MaxRN - 1] Of TRNode;
  RNN : LongInt;
  RSeqStart, RSeqLen : Array[0..MaxRSeq - 1] Of LongInt;
  RSeqN : LongInt;
  RItem : Array[0..MaxRItem - 1] Of LongInt;
  RItemN : LongInt;
  RAlt : Array[0..MaxRAlt - 1] Of LongInt;
  RAltN : LongInt;
  RTop : LongInt;                      { noeud groupe racine }
  REmpty : LongInt;
  RPat : String;
  RPos : LongInt;
  RExt : Boolean;                      { syntaxe etendue }
  RNoCase : Boolean;
  RErr : String;
  { sujet }
  RB : PBytes;
  RLo, RHi : LongInt;                  { [RLo, RHi) }
  RMatchEnd : LongInt;
  CK, CN1, CC1, CS1, CQ1, CI1 : Array[0..MaxCont - 1] Of LongInt;
  CT : LongInt;
  RSteps : LongInt;

Procedure RSetBit(Var N : TRNode; C : LongInt);
Begin
  N.Bits[C Shr 3] := N.Bits[C Shr 3] Or (1 Shl (C And 7));
End;

Function RHasBit(Var N : TRNode; C : LongInt) : Boolean;
Begin
  RHasBit := (N.Bits[C Shr 3] And (1 Shl (C And 7))) <> 0;
End;

Function RNew(K : LongInt) : LongInt;
Begin
  If RNN >= MaxRN Then
  Begin
    RErr := 'regular expression too big'; RNew := 0; Exit;
  End;
  FillChar(RN[RNN], SizeOf(TRNode), 0);
  RN[RNN].K := K; RN[RNN].Mn := 1; RN[RNN].Mx := 1;
  RNew := RNN;
  Inc(RNN);
End;

Function IsWordC(C : LongInt) : Boolean;
Begin
  IsWordC := ((C >= 48) And (C <= 57)) Or ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Or (C = 95) Or (C >= 128);
End;

Procedure RClass(Var N : TRNode; Const Nm : String);
Var C : LongInt;
Begin
  For C := 0 To 255 Do
    If ((Nm = 'alpha') And (((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)))) Or
       ((Nm = 'digit') And (C >= 48) And (C <= 57)) Or
       ((Nm = 'alnum') And (((C >= 48) And (C <= 57)) Or ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)))) Or
       ((Nm = 'upper') And (C >= 65) And (C <= 90)) Or
       ((Nm = 'lower') And (C >= 97) And (C <= 122)) Or
       ((Nm = 'space') And ((C = 32) Or ((C >= 9) And (C <= 13)))) Or
       ((Nm = 'blank') And ((C = 32) Or (C = 9))) Or
       ((Nm = 'punct') And (C > 32) And (C < 127) And Not IsWordC(C)) Or
       ((Nm = 'xdigit') And (((C >= 48) And (C <= 57)) Or ((C >= 65) And (C <= 70)) Or ((C >= 97) And (C <= 102)))) Or
       ((Nm = 'word') And IsWordC(C)) Or
       ((Nm = 'print') And (C >= 32) And (C < 127)) Or
       ((Nm = 'cntrl') And (C < 32)) Then RSetBit(N, C);
End;

Function RPeek : Char;
Begin
  If RPos <= Length(RPat) Then RPeek := RPat[RPos] Else RPeek := #0;
End;

Function RParseAlt : LongInt; Forward;

{ atome ; -1 a la fin d'une sequence }
Function RParseAtom : LongInt;
Var C : Char; K, I, A, B : LongInt; Neg, First : Boolean; Nm : String;
Begin
  RParseAtom := -1;
  If RPos > Length(RPat) Then Exit;
  C := RPat[RPos];
  If RExt And ((C = '|') Or (C = ')')) Then Exit;
  If Not RExt And (C = '\') And (RPos < Length(RPat)) And ((RPat[RPos + 1] = '|') Or (RPat[RPos + 1] = ')')) Then Exit;
  If (RExt And (C = '(')) Or (Not RExt And (C = '\') And (RPos < Length(RPat)) And (RPat[RPos + 1] = '(')) Then
  Begin
    If RExt Then Inc(RPos) Else Inc(RPos, 2);
    K := RParseAlt;
    If RExt Then
    Begin
      If RPeek = ')' Then Inc(RPos) Else RErr := 'Unmatched ( or \(';
    End
    Else
    Begin
      If (RPeek = '\') And (RPos < Length(RPat)) And (RPat[RPos + 1] = ')') Then Inc(RPos, 2)
      Else RErr := 'Unmatched ( or \(';
    End;
    RParseAtom := K; Exit;
  End;
  If C = '.' Then
  Begin
    Inc(RPos); RParseAtom := RNew(RkAny); Exit;
  End;
  If C = '^' Then
  Begin
    Inc(RPos); RParseAtom := RNew(RkBol); Exit;
  End;
  If (C = '$') And ((RPos = Length(RPat)) Or (RExt And ((RPat[RPos + 1] = '|') Or (RPat[RPos + 1] = ')'))) Or
     (Not RExt And (RPos + 2 <= Length(RPat)) And (RPat[RPos + 1] = '\') And ((RPat[RPos + 2] = '|') Or (RPat[RPos + 2] = ')')))) Then
  Begin
    Inc(RPos); RParseAtom := RNew(RkEol); Exit;
  End;
  If C = '[' Then
  Begin
    K := RNew(RkSet);
    Inc(RPos);
    Neg := False;
    If RPeek = '^' Then
    Begin
      Neg := True; Inc(RPos);
    End;
    First := True;
    While (RPos <= Length(RPat)) And ((RPat[RPos] <> ']') Or First) Do
    Begin
      First := False;
      If (RPat[RPos] = '[') And (RPos < Length(RPat)) And (RPat[RPos + 1] = ':') Then
      Begin
        I := RPos + 2; Nm := '';
        While (I <= Length(RPat)) And (RPat[I] <> ':') Do
        Begin
          Nm := Nm + RPat[I]; Inc(I);
        End;
        RClass(RN[K], Nm);
        RPos := I + 2;
        Continue;
      End;
      A := Ord(RPat[RPos]);
      If (RPos + 2 <= Length(RPat)) And (RPat[RPos + 1] = '-') And (RPat[RPos + 2] <> ']') Then
      Begin
        B := Ord(RPat[RPos + 2]);
        For I := A To B Do RSetBit(RN[K], I);
        Inc(RPos, 3);
      End
      Else
      Begin
        RSetBit(RN[K], A); Inc(RPos);
      End;
    End;
    If RPeek = ']' Then Inc(RPos) Else RErr := 'Unmatched [, [^, [:, [., or [=';
    If RNoCase Then
      For I := 65 To 90 Do
        If RHasBit(RN[K], I) Or RHasBit(RN[K], I + 32) Then
        Begin
          RSetBit(RN[K], I); RSetBit(RN[K], I + 32);
        End;
    If Neg Then For I := 0 To 31 Do RN[K].Bits[I] := Not RN[K].Bits[I];
    RParseAtom := K; Exit;
  End;
  If (C = '\') And (RPos < Length(RPat)) Then
  Begin
    C := RPat[RPos + 1];
    Inc(RPos, 2);
    Case C Of
      'w', 'W', 's', 'S', 'd', 'D' :
        Begin
          K := RNew(RkSet);
          If UpCase(C) = 'W' Then RClass(RN[K], 'word')
          Else If UpCase(C) = 'S' Then RClass(RN[K], 'space')
          Else RClass(RN[K], 'digit');
          If C In ['W', 'S', 'D'] Then For I := 0 To 31 Do RN[K].Bits[I] := Not RN[K].Bits[I];
        End;
      'b' : K := RNew(RkWordB);
      'B' : K := RNew(RkNWordB);
      '<' : K := RNew(RkWStart);
      '>' : K := RNew(RkWEnd);
      'n' : Begin
              K := RNew(RkLit); RN[K].C := 10;
            End;
      't' : Begin
              K := RNew(RkLit); RN[K].C := 9;
            End;
    Else
      K := RNew(RkLit); RN[K].C := Ord(C);
    End;
    RParseAtom := K; Exit;
  End;
  Inc(RPos);
  K := RNew(RkLit); RN[K].C := Ord(C);
  RParseAtom := K;
End;

{ quantificateur apres un atome }
Procedure RParseQuant(K : LongInt);
Var C : Char; A, B : LongInt; Q : Boolean;
Begin
  Repeat
    Q := False;
    C := RPeek;
    If C = '*' Then
    Begin
      Inc(RPos); RN[K].Mn := 0; RN[K].Mx := MaxInt; Q := True;
    End
    Else If RExt And (C = '+') Then
    Begin
      Inc(RPos); RN[K].Mx := MaxInt; Q := True;
    End
    Else If RExt And (C = '?') Then
    Begin
      Inc(RPos); RN[K].Mn := 0; Q := True;
    End
    Else If Not RExt And (C = '\') And (RPos < Length(RPat)) And (RPat[RPos + 1] In ['+', '?']) Then
    Begin
      If RPat[RPos + 1] = '+' Then RN[K].Mx := MaxInt Else RN[K].Mn := 0;
      Inc(RPos, 2); Q := True;
    End
    Else If (RExt And (C = '{')) Or (Not RExt And (C = '\') And (RPos < Length(RPat)) And (RPat[RPos + 1] = '{')) Then
    Begin
      If RExt Then Inc(RPos) Else Inc(RPos, 2);
      A := 0;
      While RPeek In ['0'..'9'] Do
      Begin
        A := A * 10 + Ord(RPeek) - 48; Inc(RPos);
      End;
      B := A;
      If RPeek = ',' Then
      Begin
        Inc(RPos);
        If RPeek In ['0'..'9'] Then
        Begin
          B := 0;
          While RPeek In ['0'..'9'] Do
          Begin
            B := B * 10 + Ord(RPeek) - 48; Inc(RPos);
          End;
        End
        Else B := MaxInt;
      End;
      If Not RExt And (RPeek = '\') Then Inc(RPos);
      If RPeek = '}' Then Inc(RPos);
      RN[K].Mn := A; RN[K].Mx := B; Q := True;
    End;
  Until Not Q;
End;

Function RParseSeq : LongInt;
Var S, K, Cnt : LongInt; Tmp : Array[0..99] Of LongInt;
Begin
  Cnt := 0;
  Repeat
    K := RParseAtom;
    If K < 0 Then Break;
    RParseQuant(K);
    If Cnt < 100 Then
    Begin
      Tmp[Cnt] := K; Inc(Cnt);
    End;
  Until RErr <> '';
  If (RSeqN >= MaxRSeq) Or (RItemN + Cnt > MaxRItem) Then
  Begin
    RErr := 'regular expression too big'; RParseSeq := 0; Exit;
  End;
  S := RSeqN; Inc(RSeqN);
  RSeqStart[S] := RItemN; RSeqLen[S] := Cnt;
  For K := 0 To Cnt - 1 Do
  Begin
    RItem[RItemN] := Tmp[K]; Inc(RItemN);
  End;
  RParseSeq := S;
End;

Function RParseAlt : LongInt;
Var G, I, N : LongInt; Seqs : Array[0..31] Of LongInt;
Begin
  N := 0;
  Repeat
    If N < 32 Then
    Begin
      Seqs[N] := RParseSeq; Inc(N);
    End;
    If RExt And (RPeek = '|') Then Inc(RPos)
    Else If Not RExt And (RPeek = '\') And (RPos < Length(RPat)) And (RPat[RPos + 1] = '|') Then Inc(RPos, 2)
    Else Break;
  Until RErr <> '';
  G := RNew(RkGroup);
  RN[G].Alt0 := RAltN; RN[G].AltN := N;
  For I := 0 To N - 1 Do
  Begin
    If RAltN < MaxRAlt Then
    Begin
      RAlt[RAltN] := Seqs[I]; Inc(RAltN);
    End;
  End;
  RParseAlt := G;
End;

{ compile ; Fixed : texte litteral }
Function ReCompile(Const P : String; Ext, Fixed, NoCase : Boolean) : Boolean;
Var I : LongInt; Q : String;
Begin
  RNN := 0; RSeqN := 0; RItemN := 0; RAltN := 0; RErr := '';
  RExt := Ext; RNoCase := NoCase;
  If Fixed Then
  Begin
    Q := '';
    For I := 1 To Length(P) Do
    Begin
      If P[I] In ['.', '[', ']', '\', '*', '^', '$', '(', ')', '|', '+', '?', '{', '}'] Then Q := Q + '\';
      Q := Q + P[I];
    End;
    RPat := Q; RExt := True;
  End
  Else RPat := P;
  RPos := 1;
  RTop := RParseAlt;
  If (RErr = '') And (RPos <= Length(RPat)) Then RErr := 'Unmatched ) or \)';
  { sequence vide : suite de la racine }
  If RSeqN < MaxRSeq Then
  Begin
    REmpty := RSeqN; RSeqStart[REmpty] := RItemN; RSeqLen[REmpty] := 0; Inc(RSeqN);
  End;
  ReCompile := RErr = '';
End;

Function RByte(I : LongInt) : LongInt;
Begin
  RByte := RB^[I];
End;

Function RAtomOk(Var N : TRNode; C : LongInt) : Boolean;
Begin
  Case N.K Of
    RkLit : If RNoCase Then RAtomOk := UpCase(Chr(C)) = UpCase(Chr(N.C)) Else RAtomOk := C = N.C;
    RkAny : RAtomOk := C <> 10;
    RkSet : RAtomOk := RHasBit(N, C);
  Else
    RAtomOk := False;
  End;
End;

Function MSeq(Sq, I, SI : LongInt) : Boolean; Forward;

Function MGroup(N, Cnt, SI, Sq, I : LongInt) : Boolean;
Var A : LongInt;
Begin
  MGroup := False;
  Inc(RSteps);
  If RSteps > 200000 Then Exit;
  If (Cnt < RN[N].Mx) And (CT < MaxCont) Then
    For A := 0 To RN[N].AltN - 1 Do
    Begin
      CK[CT] := 1; CN1[CT] := N; CC1[CT] := Cnt + 1; CS1[CT] := SI; CQ1[CT] := Sq; CI1[CT] := I;
      Inc(CT);
      If MSeq(RAlt[RN[N].Alt0 + A], 0, SI) Then
      Begin
        Dec(CT); MGroup := True; Exit;
      End;
      Dec(CT);
    End;
  If Cnt >= RN[N].Mn Then MGroup := MSeq(Sq, I, SI);
End;

Function MSeq(Sq, I, SI : LongInt) : Boolean;
Var N, J, Cnt, K, Mx : LongInt; T : LongInt; A1, A2, A3, A4, A5, A6 : LongInt; R, W1, W2 : Boolean;
Begin
  MSeq := False;
  Inc(RSteps);
  If RSteps > 200000 Then Exit;
  If I >= RSeqLen[Sq] Then
  Begin
    If CT = 0 Then
    Begin
      RMatchEnd := SI; MSeq := True; Exit;
    End;
    Dec(CT);
    A1 := CK[CT]; A2 := CN1[CT]; A3 := CC1[CT]; A4 := CS1[CT]; A5 := CQ1[CT]; A6 := CI1[CT];
    If A1 = 0 Then R := MSeq(A5, A6, SI)
    Else
    Begin
      { fin d'une iteration du groupe A2 }
      If (SI = A4) And (A3 > RN[A2].Mn) Then R := MSeq(A5, A6, SI)
      Else R := MGroup(A2, A3, SI, A5, A6);
    End;
    CK[CT] := A1; CN1[CT] := A2; CC1[CT] := A3; CS1[CT] := A4; CQ1[CT] := A5; CI1[CT] := A6;
    Inc(CT);
    MSeq := R; Exit;
  End;
  N := RItem[RSeqStart[Sq] + I];
  Case RN[N].K Of
    RkLit, RkAny, RkSet :
      Begin
        Cnt := 0; Mx := RN[N].Mx;
        While (Cnt < Mx) And (SI + Cnt < RHi) And RAtomOk(RN[N], RByte(SI + Cnt)) Do Inc(Cnt);
        If Cnt < RN[N].Mn Then Exit;
        For K := Cnt DownTo RN[N].Mn Do
          If MSeq(Sq, I + 1, SI + K) Then
          Begin
            MSeq := True; Exit;
          End;
      End;
    RkBol : If SI = RLo Then MSeq := MSeq(Sq, I + 1, SI);
    RkEol : If SI = RHi Then MSeq := MSeq(Sq, I + 1, SI);
    RkWordB, RkNWordB, RkWStart, RkWEnd :
      Begin
        W1 := (SI > RLo) And IsWordC(RByte(SI - 1));
        W2 := (SI < RHi) And IsWordC(RByte(SI));
        Case RN[N].K Of
          RkWordB : R := W1 <> W2;
          RkNWordB : R := W1 = W2;
          RkWStart : R := Not W1 And W2;
        Else
          R := W1 And Not W2;
        End;
        If R Then MSeq := MSeq(Sq, I + 1, SI);
      End;
    RkGroup : MSeq := MGroup(N, 0, SI, Sq, I + 1);
  End;
End;

{ recherche dans B[Lo..Hi) ; MS/ME : debut et fin de la correspondance }
Function ReSearch(B : PBytes; Lo, Hi, From : LongInt; Var MS, ME : LongInt) : Boolean;
Var S : LongInt;
Begin
  ReSearch := False;
  RB := B; RLo := Lo; RHi := Hi;
  For S := From To Hi Do
  Begin
    CT := 0; RSteps := 0;
    If MGroup(RTop, 0, S, REmpty, 0) Then
    Begin
      MS := S; ME := RMatchEnd;
      ReSearch := True; Exit;
    End;
  End;
End;

Function ReEscape(Const S : String) : String; Forward;
Function DescribeDirty : Boolean; Forward;

{ ==================================================================== }
{ git grep                                                              }
{ ==================================================================== }

Var
  GrpN, GrpL, GrpBigL, GrpC, GrpV, GrpW, GrpH, GrpQuiet, GrpOnly, GrpBreak, GrpHeading, GrpNoName : Boolean;
  GrpAfter, GrpBefore : LongInt;
  GrpFound : Boolean;
  GrpMaxDepth : LongInt;

{ une ligne correspond-elle ? (MS/ME : premiere correspondance) }
Function GrpLineMatch(Var B : TBuf; Lo, Hi, From : LongInt; Var MS, ME : LongInt) : Boolean;
Var R : Boolean; S : LongInt;
Begin
  R := False;
  S := From;
  While ReSearch(B.P, Lo, Hi, S, MS, ME) Do
  Begin
    If GrpW Then
    Begin
      If ((MS = Lo) Or Not IsWordC(B.P^[MS - 1])) And ((ME = Hi) Or Not IsWordC(B.P^[ME])) And (ME > MS) Then
      Begin
        R := True; Break;
      End;
      S := MS + 1;
      If S > Hi Then Break;
      Continue;
    End;
    R := True; Break;
  End;
  GrpLineMatch := R;
End;

{ cherche dans un contenu ; Name : nom affiche (avec prefixe arbre:) }
Procedure GrepBuf(Const Name : String; Var B : TBuf);
Var P, L, E, LineNo, MS, ME, Cnt, From, LastOut, I : LongInt; M, Any : Boolean; S, Pfx, Sep : String;
    Starts : Array[0..15] Of LongInt; Ctx : LongInt;
Begin
  If IsBinary(B) Then
  Begin
    P := 0; Any := False;
    While (P < B.N) And Not Any Do
    Begin
      E := P;
      While (E < B.N) And (B.P^[E] <> 10) Do Inc(E);
      If GrpLineMatch(B, P, E, P, MS, ME) <> GrpV Then Any := True;
      P := E + 1;
    End;
    If Any Then
    Begin
      GrpFound := True;
      If GrpQuiet Then Exit;
      If GrpL Then OutLn(Clr(CMagenta, U(Name)))
      Else If Not GrpBigL Then OutLn('Binary file ' + U(Name) + ' matches');
    End
    Else If GrpBigL Then OutLn(Clr(CMagenta, U(Name)));
    Exit;
  End;
  P := 0; LineNo := 0; Cnt := 0; LastOut := 0;
  Any := False;
  Sep := Clr(CCyan, ':');
  While P < B.N Do
  Begin
    E := P;
    While (E < B.N) And (B.P^[E] <> 10) Do Inc(E);
    L := E;
    If (L > P) And (B.P^[L - 1] = 13) Then Dec(L);
    Inc(LineNo);
    M := GrpLineMatch(B, P, L, P, MS, ME) <> GrpV;
    If M Then
    Begin
      Any := True; GrpFound := True; Inc(Cnt);
      If GrpQuiet Then Exit;
      If GrpL Or GrpBigL Then Break;
      If Not GrpC Then
      Begin
        If GrpHeading And (Cnt = 1) Then OutLn(Clr(CMagenta, U(Name)));
        Pfx := '';
        If Not GrpNoName And Not GrpHeading Then Pfx := Clr(CMagenta, U(Name)) + Sep;
        If GrpN Then Pfx := Pfx + Clr(CGreen, IStr(LineNo)) + Sep;
        OutS(Pfx);
        If GrpOnly And Not GrpV Then
        Begin
          OutS(Clr(CBRed, BufStrAt(B, MS, MinL(ME - MS, 250))));
          OutLn('');
        End
        Else
        Begin
          { ligne avec les correspondances en couleur }
          From := P;
          If UseColor And Not GrpV Then
          Begin
            I := P;
            While (I < L) And GrpLineMatch(B, P, L, I, MS, ME) And (ME > MS) Do
            Begin
              OutMem(B, I, MS - I);
              OutS(CBRed); OutMem(B, MS, ME - MS); OutS(CReset);
              I := ME;
            End;
            OutMem(B, I, L - I);
          End
          Else OutMem(B, P, L - P);
          OutLn('');
        End;
      End;
    End;
    P := E + 1;
  End;
  If GrpC And (Cnt > 0) And Not GrpQuiet Then
  Begin
    If GrpNoName Then OutLn(IStr(Cnt)) Else OutLn(Clr(CMagenta, U(Name)) + Sep + IStr(Cnt));
  End;
  If GrpL And Any And Not GrpQuiet Then OutLn(Clr(CMagenta, U(Name)));
  If GrpBigL And Not Any And Not GrpQuiet Then OutLn(Clr(CMagenta, U(Name)));
  If GrpBreak And Any And Not GrpC And Not GrpL Then OutLn('');
End;

Procedure CmdGrep;
Var I, K, J : LongInt; A, Pat, Mode : String; Ext, Fixed, NoCase, Cached, Untracked, NoIndex : Boolean;
    Trees : TFlat; Pats : TFlat; H, T : TSha; F : TFlat; B : TBuf; Typ : LongInt; Nm : String;
Begin
  Ext := CfgB('grep.extendedregexp', False); Fixed := False; NoCase := False; Cached := False; Untracked := False;
  NoIndex := False;
  GrpN := CfgB('grep.linenumber', False); GrpL := False; GrpBigL := False; GrpC := False; GrpV := False; GrpW := False;
  GrpQuiet := False; GrpOnly := False; GrpBreak := False; GrpHeading := False; GrpNoName := False; GrpFound := False;
  FlatInit(Trees); FlatInit(Pats);
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If A = '--' Then
    Begin
      Inc(I);
      While I < NArg Do
      Begin
        PsAdd(Arg[I]); Inc(I);
      End;
      Break;
    End;
    If (A = '-i') Or (A = '--ignore-case') Then NoCase := True
    Else If (A = '-n') Or (A = '--line-number') Then GrpN := True
    Else If (A = '-l') Or (A = '--files-with-matches') Or (A = '--name-only') Then GrpL := True
    Else If (A = '-L') Or (A = '--files-without-match') Then GrpBigL := True
    Else If (A = '-c') Or (A = '--count') Then GrpC := True
    Else If (A = '-v') Or (A = '--invert-match') Then GrpV := True
    Else If (A = '-w') Or (A = '--word-regexp') Then GrpW := True
    Else If (A = '-E') Or (A = '--extended-regexp') Or (A = '-P') Or (A = '--perl-regexp') Then Ext := True
    Else If (A = '-G') Or (A = '--basic-regexp') Then Ext := False
    Else If (A = '-F') Or (A = '--fixed-strings') Then Fixed := True
    Else If (A = '-q') Or (A = '--quiet') Then GrpQuiet := True
    Else If (A = '-o') Or (A = '--only-matching') Then GrpOnly := True
    Else If (A = '-h') Then GrpNoName := True
    Else If (A = '-H') Then GrpNoName := False
    Else If A = '--break' Then GrpBreak := True
    Else If A = '--heading' Then GrpHeading := True
    Else If A = '--cached' Then Cached := True
    Else If A = '--untracked' Then Untracked := True
    Else If A = '--no-index' Then NoIndex := True
    Else If (A = '-I') Or (A = '-z') Or (A = '--full-name') Or StartsWith(A, '--color') Or (A = '--no-color') Or
            StartsWith(A, '--max-depth') Or (A = '-r') Or (A = '--recursive') Or (A = '-a') Or (A = '--text') Then
    Begin
      If A = '--no-color' Then UseColor := False;
    End
    Else If ((A = '-e') Or (A = '-f')) And (I + 1 < NArg) Then
    Begin
      FlatAdd(Pats, Arg[I + 1]); Inc(I);
    End
    Else If (A = '-A') Or (A = '-B') Or (A = '-C') Then Inc(I)
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else If Pats.N = 0 Then FlatAdd(Pats, A)
    Else If HaveRepo And Not NoIndex And (PsN = 0) And RevParse(A, H) And ToTree(H) Then
    Begin
      K := FlatAdd(Trees, A); Trees.E^[K].Sha := H;
    End
    Else PsAdd(A);
    Inc(I);
  End;
  If Pats.N = 0 Then Die('no pattern given');
  Pat := Pats.E^[0].Path;
  If Pats.N > 1 Then
  Begin
    { plusieurs -e : alternatives }
    Pat := '';
    For K := 0 To Pats.N - 1 Do
    Begin
      If K > 0 Then
      Begin
        If Ext Or Fixed Then Pat := Pat + '|' Else Pat := Pat + '\|';
      End;
      If Fixed Then Pat := Pat + ReEscape(Pats.E^[K].Path) Else Pat := Pat + Pats.E^[K].Path;
    End;
    If Fixed Then
    Begin
      Fixed := False; Ext := True;
    End;
  End;
  If Not ReCompile(Pat, Ext, Fixed, NoCase) Then Die(RErr);
  BufInit(B);
  If NoIndex Or Not HaveRepo Then
  Begin
    Die('Zero Git: git grep --no-index is not supported; use FIND');
  End;
  If Trees.N > 0 Then
  Begin
    FlatInit(F);
    For K := 0 To Trees.N - 1 Do
    Begin
      F.N := 0;
      If Not TreeFlat(Trees.E^[K].Sha, '', F) Then Continue;
      FlatSort(F);
      For J := 0 To F.N - 1 Do
      Begin
        If Not PsMatch(F.E^[J].Path) Then Continue;
        If F.E^[J].Mode = $E000 Then Continue;
        B.N := 0;
        If Not BlobLoad(F.E^[J].Sha, B) Then Continue;
        GrepBuf(Trees.E^[K].Path + ':' + RelShow(F.E^[J].Path), B);
        If GrpQuiet And GrpFound Then Break;
      End;
    End;
  End
  Else
  Begin
    NeedWork;
    IdxLoad;
    For J := 0 To Idx.N - 1 Do
    Begin
      If (J > 0) And (Idx.E^[J - 1].Path = Idx.E^[J].Path) Then Continue;
      If Not PsMatch(Idx.E^[J].Path) Then Continue;
      If Idx.E^[J].Mode = $E000 Then Continue;
      B.N := 0;
      If Cached Then
      Begin
        If Not BlobLoad(Idx.E^[J].Sha, B) Then Continue;
      End
      Else If Not FileLoad(WorkPath(Idx.E^[J].Path), B) Then Continue;
      GrepBuf(RelShow(Idx.E^[J].Path), B);
      If GrpQuiet And GrpFound Then Break;
    End;
    If Untracked Then
    Begin
      ScanWork;
      For J := 0 To WorkL.N - 1 Do
        If (WorkL.E^[J].Flag = 1) And (WorkL.E^[J].Mode = 0) And PsMatch(WorkL.E^[J].Path) Then
        Begin
          B.N := 0;
          If FileLoad(WorkPath(WorkL.E^[J].Path), B) Then GrepBuf(RelShow(WorkL.E^[J].Path), B);
        End;
    End;
  End;
  BufFree(B);
  If GrpFound Then Quit(0) Else Quit(1);
End;

Function ReEscape(Const S : String) : String;
Var I : LongInt; R : String;
Begin
  R := '';
  For I := 1 To Length(S) Do
  Begin
    If S[I] In ['.', '[', ']', '\', '*', '^', '$', '(', ')', '|', '+', '?', '{', '}'] Then R := R + '\';
    R := R + S[I];
  End;
  ReEscape := R;
End;

{ ==================================================================== }
{ git clean                                                             }
{ ==================================================================== }

{ supprime un dossier et tout son contenu }
Procedure RemoveTree(Const Abs : String);
Var L : TFlat; I : LongInt;
Begin
  FlatInit(L);
  DirList(Abs, L, True);
  For I := 0 To L.N - 1 Do
    If L.E^[I].Mode <> 0 Then RemoveTree(Abs + '\' + L.E^[I].Path)
    Else
    Begin
      FileDel(Abs + '\' + L.E^[I].Path);
    End;
  FlatFree(L);
  Dummy0 := Ord(FRmDir(Abs));
End;


Procedure CmdClean;
Var I, K : LongInt; A, P : String; Force, DryRun, Dirs, Ign, OnlyIgn, Q, Inter : Boolean; L : TFlat; FCount : LongInt;
Begin
  NeedWork;
  Force := False; DryRun := False; Dirs := False; Ign := False; OnlyIgn := False; Q := False; Inter := False;
  FCount := 0;
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-f') Or (A = '--force') Then Inc(FCount)
    Else If (A = '-n') Or (A = '--dry-run') Then DryRun := True
    Else If A = '-d' Then Dirs := True
    Else If A = '-x' Then Ign := True
    Else If A = '-X' Then OnlyIgn := True
    Else If (A = '-q') Or (A = '--quiet') Then Q := True
    Else If (A = '-i') Or (A = '--interactive') Then Inter := True
    Else If ((A = '-e') Or (A = '--exclude')) And (I + 1 < NArg) Then
    Begin
      IgnAdd(Arg[I + 1], ''); Inc(I);
    End
    Else If A = '--' Then
    Begin
      Inc(I);
      While I < NArg Do
      Begin
        PsAdd(Arg[I]); Inc(I);
      End;
      Break;
    End
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else PsAdd(A);
    Inc(I);
  End;
  Force := FCount > 0;
  If Inter Then Die('Zero Git: interactive clean is not supported; use -n then -f');
  If Not Force And Not DryRun And CfgB('clean.requireforce', True) Then
  Begin
    ErrLn('fatal: clean.requireForce is true and -f not given: refusing to clean');
    Quit(128);
  End;
  IdxLoad;
  If Ign Or OnlyIgn Then StatusCompute(2) Else StatusCompute(1);
  FlatInit(L);
  If Not OnlyIgn Then
    For I := 0 To StUntracked.N - 1 Do FlatAdd(L, StUntracked.E^[I].Path);
  If Ign Or OnlyIgn Then
    For I := 0 To StIgnored.N - 1 Do FlatAdd(L, StIgnored.E^[I].Path);
  FlatSort(L);
  If Dirs Then CollapseUntracked(L);
  For I := 0 To L.N - 1 Do
  Begin
    P := L.E^[I].Path;
    If Not PsMatch(P) Then Continue;
    If EndsWith(P, '/') Then
    Begin
      If Not Dirs Then Continue;
      { depot imbrique : seulement avec -ff }
      If FileExist(WorkPath(Copy(P, 1, Length(P) - 1)) + '\.git') Or DirExist(WorkPath(Copy(P, 1, Length(P) - 1)) + '\.git') Then
        If FCount < 2 Then
        Begin
          If Not Q Then
          Begin
            If DryRun Then OutLn('Would skip repository ' + U(RelShow(P)))
            Else OutLn('Skipping repository ' + U(RelShow(P)));
          End;
          Continue;
        End;
      If DryRun Then OutLn('Would remove ' + U(QPath(RelShow(P))))
      Else
      Begin
        If Not Q Then OutLn('Removing ' + U(QPath(RelShow(P))));
        RemoveTree(WorkPath(Copy(P, 1, Length(P) - 1)));
      End;
      Continue;
    End;
    If Not Dirs And (Pos('/', P) > 0) Then
    Begin
      { fichier d'un dossier non suivi : seulement avec -d }
      K := Length(P);
      While P[K] <> '/' Do Dec(K);
      If Not IdxTrackedUnder(Copy(P, 1, K - 1)) Then Continue;
    End;
    If DryRun Then OutLn('Would remove ' + U(QPath(RelShow(P))))
    Else
    Begin
      If Not Q Then OutLn('Removing ' + U(QPath(RelShow(P))));
      FileDel(WorkPath(P));
    End;
  End;
  FlatFree(L);
End;

{ ==================================================================== }
{ git describe                                                          }
{ ==================================================================== }

Procedure CmdDescribe;
Var I, J, K, Depth, Best, BestD, Abbrev, Cands : LongInt; A, Match, Excl, DirtyMark, Nm, S, BestN : String;
    Tags, All, Long, Always, Exact, FirstPar, Dirty, Contains : Boolean; Revs : TFlat; H, X, BH : TSha;
    CN : TFlat; Ann : Boolean; T : LongInt; C : TCI; BestT : LongInt;
Begin
  NeedRepo;
  Tags := False; All := False; Long := False; Always := False; Exact := False; FirstPar := False; Dirty := False;
  Contains := False;
  Abbrev := AbbrevLen; Match := ''; Excl := ''; DirtyMark := '-dirty';
  FlatInit(Revs); FlatInit(CN);
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If A = '--tags' Then Tags := True
    Else If A = '--all' Then All := True
    Else If A = '--long' Then Long := True
    Else If A = '--always' Then Always := True
    Else If A = '--exact-match' Then Exact := True
    Else If A = '--first-parent' Then FirstPar := True
    Else If A = '--contains' Then Contains := True
    Else If A = '--dirty' Then Dirty := True
    Else If StartsWith(A, '--dirty=') Then
    Begin
      Dirty := True; DirtyMark := Copy(A, 9, 100);
    End
    Else If StartsWith(A, '--abbrev=') Then Abbrev := StrToIntDef(Copy(A, 10, 5), 7)
    Else If (A = '--match') And (I + 1 < NArg) Then
    Begin
      Match := Arg[I + 1]; Inc(I);
    End
    Else If StartsWith(A, '--match=') Then Match := Copy(A, 9, 200)
    Else If (A = '--exclude') And (I + 1 < NArg) Then
    Begin
      Excl := Arg[I + 1]; Inc(I);
    End
    Else If StartsWith(A, '--candidates=') Then
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else FlatAdd(Revs, A);
    Inc(I);
  End;
  If Revs.N = 0 Then
  Begin
    FlatAdd(Revs, 'HEAD');
  End
  Else If Dirty Then Die('option ''--dirty'' and commit-ishes cannot be used together');
  { references candidates : commit -> nom }
  If All Then RefsList(RefsT, 'refs/') Else RefsList(RefsT, 'refs/tags/');
  For I := 0 To RefsT.N - 1 Do
  Begin
    Nm := RefsT.Name[I];
    H := RefsT.Sha[I];
    Ann := ObjType(H) = OtTag;
    If StartsWith(Nm, 'refs/tags/') Then
    Begin
      S := Copy(Nm, 11, 255);
      If Not Ann And Not Tags And Not All Then
      Begin
        K := FlatAdd(CN, #1 + S); { etiquette legere non retenue }
        Continue;
      End;
      If All Then S := 'tags/' + S;
    End
    Else If StartsWith(Nm, 'refs/heads/') Then S := 'heads/' + Copy(Nm, 12, 255)
    Else If StartsWith(Nm, 'refs/') Then S := Copy(Nm, 6, 255)
    Else S := Nm;
    If (Match <> '') And Not Wild(Match, ShortRef(Nm)) Then Continue;
    If (Excl <> '') And Wild(Excl, ShortRef(Nm)) Then Continue;
    X := H;
    If Not ToCommit(X) Then Continue;
    K := FlatAdd(CN, S);
    CN.E^[K].Sha := X;
    If Ann Then CN.E^[K].Flag := 2 Else CN.E^[K].Flag := 1;
    { date de l'etiquette (annotee : date du tagger) }
    CN.E^[K].MTime := 0;
    If CiHead(X, C) Then CN.E^[K].MTime := C.CTime;
  End;
  For J := 0 To Revs.N - 1 Do
  Begin
    A := Revs.E^[J].Path;
    If Not RevParse(A, H) Or Not ToCommit(H) Then Die('Not a valid object name ' + A);
    Best := -1; BestD := MaxInt; BestT := 0;
    Cands := 0;
    For K := 0 To CN.N - 1 Do
    Begin
      If (CN.E^[K].Path <> '') And (CN.E^[K].Path[1] = #1) Then Continue;
      If ShaEq(CN.E^[K].Sha, H) Then
      Begin
        { correspondance exacte : annotee prioritaire }
        If (Best < 0) Or (BestD > 0) Or (CN.E^[K].Flag > CN.E^[Best].Flag) Then
        Begin
          Best := K; BestD := 0;
        End;
        Continue;
      End;
      If Exact Then Continue;
      If Not IsAncestor(CN.E^[K].Sha, H) Then Continue;
      Depth := CountOnly(H, CN.E^[K].Sha);
      If (Depth < BestD) Or ((Depth = BestD) And (CN.E^[K].MTime > BestT)) Then
      Begin
        Best := K; BestD := Depth; BestT := CN.E^[K].MTime;
      End;
    End;
    If Best < 0 Then
    Begin
      If Always Then
      Begin
        S := Copy(ShaHex(H), 1, MaxL(Abbrev, 4));
        If Dirty And DescribeDirty Then S := S + DirtyMark;
        OutLn(S); Continue;
      End;
      If Exact Then Die('no tag exactly matches ''' + ShaHex(H) + '''');
      For K := 0 To CN.N - 1 Do
        If (CN.E^[K].Path <> '') And (CN.E^[K].Path[1] = #1) Then
        Begin
          ErrLn('fatal: No annotated tags can describe ''' + ShaHex(H) + '''.');
          ErrLn('However, there were unannotated tags: try --tags.');
          Quit(128);
        End;
      Die('No names found, cannot describe anything.');
    End;
    S := CN.E^[Best].Path;
    If (BestD > 0) Or Long Then
    Begin
      If Abbrev = 0 Then
      Begin
        If BestD > 0 Then S := S
      End
      Else S := S + '-' + IStr(BestD) + '-g' + Copy(ShaHex(H), 1, MaxL(Abbrev, 4));
    End;
    If Dirty And DescribeDirty Then S := S + DirtyMark;
    OutLn(S);
  End;
End;

Function DescribeDirty : Boolean;
Begin
  StatusCompute(0);
  DescribeDirty := (StStaged.N > 0) Or (StUnstaged.N > 0) Or (StUnmerged.N > 0);
  If IdxDirty Then IdxSave;
End;

{ ==================================================================== }
{ git notes (refs/notes/commits : arbre <empreinte> -> blob)            }
{ ==================================================================== }

{ ecrit l'arbre de notes F (chemins = empreintes, a plat) et le commit }
Procedure NotesCommit(Const Ref : String; Var F : TFlat; Const Msg : String);
Var T, Old, H : TSha; M : TBuf;
Begin
  FlatSort(F);
  If Not TreeFromFlat(F, T) Then Die('unable to write notes tree');
  BufInit(M);
  BufStr(M, Msg + #10);
  If RefRead(Ref, Old) Then
  Begin
    CommitPN := 1; CommitPar[0] := Old;
  End
  Else CommitPN := 0;
  If Not MakeCommit(T, CommitterIdent, CommitterIdent, M, H) Then Die('unable to write notes commit');
  If Not UpdateRef(Ref, H, 'notes: ' + Msg) Then Die('unable to update ' + Ref);
  BufFree(M);
End;

{ arbre de notes a plat (les sous-dossiers de repartition sont fusionnes) }
Procedure NotesLoad(Const Ref : String; Var F : TFlat);
Var H : TSha; I, K : LongInt; P : String;
Begin
  F.N := 0;
  If Not RefRead(Ref, H) Then Exit;
  If Not ToTree(H) Then Exit;
  If Not TreeFlat(H, '', F) Then Exit;
  For I := 0 To F.N - 1 Do
  Begin
    P := F.E^[I].Path;
    F.E^[I].Path := ReplaceAll(P, '/', '');
  End;
  FlatSort(F);
End;

Procedure CmdNotes;
Var I, K, J : LongInt; A, Sub, Ref, Obj, Msg : String; Force, HaveMsg, AllowEmpty : Boolean; F : TFlat; H, B, X : TSha;
    M, Old : TBuf; Args : TFlat; Hx : String;
Begin
  NeedRepo;
  Sub := 'list'; Ref := NotesRef; Force := False; HaveMsg := False; AllowEmpty := False;
  FlatInit(F); FlatInit(Args); BufInit(M); BufInit(Old);
  I := 1;
  If (NArg > 1) And StartsWith(Arg[1], '--ref=') Then
  Begin
    Ref := Copy(Arg[1], 7, 255); I := 2;
  End
  Else If (NArg > 2) And (Arg[1] = '--ref') Then
  Begin
    Ref := Arg[2]; I := 3;
  End;
  If Not StartsWith(Ref, 'refs/') Then
  Begin
    If StartsWith(Ref, 'notes/') Then Ref := 'refs/' + Ref Else Ref := 'refs/notes/' + Ref;
  End;
  If (I < NArg) And (Arg[I] <> '') And (Arg[I][1] <> '-') Then
  Begin
    Sub := Arg[I]; Inc(I);
  End;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-m') And (I + 1 < NArg) Then
    Begin
      If HaveMsg Then BufStr(M, #10);
      BufStr(M, ToUtf8(Arg[I + 1]) + #10); HaveMsg := True; Inc(I);
    End
    Else If (A = '-F') And (I + 1 < NArg) Then
    Begin
      If Not BufFromFile(AbsPath(Arg[I + 1]), Old) Then Die('could not open or read ''' + Arg[I + 1] + '''');
      BufAppend(M, Old, 0, Old.N); HaveMsg := True; Inc(I);
    End
    Else If ((A = '-C') Or (A = '-c')) And (I + 1 < NArg) Then
    Begin
      If Not RevParse(Arg[I + 1], X) Or Not BlobLoad(X, Old) Then Die('failed to read object ''' + Arg[I + 1] + '''.');
      BufAppend(M, Old, 0, Old.N); HaveMsg := True; Inc(I);
    End
    Else If (A = '-f') Or (A = '--force') Then Force := True
    Else If A = '--allow-empty' Then AllowEmpty := True
    Else If (A = '--ignore-missing') Or (A = '--stdin') Then
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else FlatAdd(Args, A);
    Inc(I);
  End;
  NotesLoad(Ref, F);
  If Sub = 'get-ref' Then
  Begin
    OutLn(Ref); Exit;
  End;
  If Sub = 'list' Then
  Begin
    If Args.N > 0 Then
    Begin
      RevOrDie(Args.E^[0].Path, H);
      K := FlatFind(F, ShaHex(H));
      If K < 0 Then Die('no note found for object ' + ShaHex(H) + '.');
      OutLn(ShaHex(F.E^[K].Sha));
      Exit;
    End;
    For K := 0 To F.N - 1 Do OutLn(ShaHex(F.E^[K].Sha) + ' ' + F.E^[K].Path);
    Exit;
  End;
  If Args.N > 0 Then Obj := Args.E^[0].Path Else Obj := 'HEAD';
  If (Sub = 'copy') Then
  Begin
    If Args.N < 2 Then Die('too few arguments');
    RevOrDie(Args.E^[0].Path, X);
    RevOrDie(Args.E^[1].Path, H);
    K := FlatFind(F, ShaHex(X));
    If K < 0 Then Die('missing notes on source object ' + ShaHex(X) + '. Cannot copy.');
    J := FlatFind(F, ShaHex(H));
    If (J >= 0) And Not Force Then
    Begin
      ErrLn('error: Cannot copy notes. Found existing notes for object ' + ShaHex(H) + '. Use ''-f'' to overwrite existing notes');
      Quit(1);
    End;
    B := F.E^[K].Sha;
    If J < 0 Then J := FlatAdd(F, ShaHex(H));
    F.E^[J].Sha := B; F.E^[J].Mode := $81A4;
    NotesCommit(Ref, F, 'Notes added by ''git notes copy''');
    Exit;
  End;
  RevOrDie(Obj, H);
  Hx := ShaHex(H);
  K := FlatFind(F, Hx);
  If Sub = 'show' Then
  Begin
    If K < 0 Then
    Begin
      ErrLn('error: no note found for object ' + Hx + '.'); Quit(1);
    End;
    If BlobLoad(F.E^[K].Sha, Old) Then OutMem(Old, 0, Old.N);
    Exit;
  End;
  If (Sub = 'remove') Or (Sub = 'rm') Then
  Begin
    If K < 0 Then
    Begin
      ErrLn('error: Object ' + Hx + ' has no note'); Quit(1);
    End;
    ErrLn('Removing note for object ' + Hx);
    Move(F.E^[K + 1], F.E^[K], (F.N - K - 1) * SizeOf(TFlatE)); Dec(F.N);
    NotesCommit(Ref, F, 'Notes removed by ''git notes remove''');
    Exit;
  End;
  If Sub = 'prune' Then
  Begin
    J := 0;
    For K := 0 To F.N - 1 Do
      If ShaParse(F.E^[K].Path, X) And HasObject(X) Then
      Begin
        F.E^[J] := F.E^[K]; Inc(J);
      End;
    If J <> F.N Then
    Begin
      F.N := J;
      NotesCommit(Ref, F, 'Notes removed by ''git notes prune''');
    End;
    Exit;
  End;
  If (Sub = 'add') Or (Sub = 'append') Or (Sub = 'edit') Then
  Begin
    If (Sub = 'add') And (K >= 0) And Not Force Then
    Begin
      ErrLn('error: Cannot add notes. Found existing notes for object ' + Hx + '. Use ''-f'' to overwrite existing notes');
      Quit(1);
    End;
    Old.N := 0;
    If (K >= 0) And ((Sub = 'append') Or (Sub = 'edit')) Then
      If BlobLoad(F.E^[K].Sha, Old) Then ;
    If Not HaveMsg Or (Sub = 'edit') Then
    Begin
      If (Sub = 'edit') And Not HaveMsg Then
      Begin
        M.N := 0; BufAppend(M, Old, 0, Old.N); Old.N := 0;
      End;
      BufStr(M, #10'#'#10'# Write/edit the notes for the following object:'#10'#'#10);
      If FileSave(GitPath('NOTES_EDITMSG'), M, 0, M.N) Then ;
      If Not EditFile(GitPath('NOTES_EDITMSG')) Then Quit(1);
      M.N := 0;
      If BufFromFile(GitPath('NOTES_EDITMSG'), M) Then ;
      CleanMsg(M, 'strip');
    End
    Else CleanMsg(M, 'whitespace');
    If Sub = 'append' Then
    Begin
      If Old.N > 0 Then
      Begin
        While (Old.N > 0) And (Old.P^[Old.N - 1] = 10) Do Dec(Old.N);
        BufStr(Old, #10#10);
      End;
      BufAppend(Old, M, 0, M.N);
      M.N := 0; BufAppend(M, Old, 0, Old.N);
    End;
    If (M.N = 0) And Not AllowEmpty Then
    Begin
      If K >= 0 Then
      Begin
        ErrLn('Removing note for object ' + Hx);
        Move(F.E^[K + 1], F.E^[K], (F.N - K - 1) * SizeOf(TFlatE)); Dec(F.N);
        NotesCommit(Ref, F, 'Notes removed by ''git notes ' + Sub + '''');
      End;
      Exit;
    End;
    If Not WriteObject(OtBlob, M, B) Then Die('unable to write note object');
    If (K >= 0) And (Sub = 'add') Then
      ErrLn('Overwriting existing notes for object ' + Hx);
    If K < 0 Then
    Begin
      K := FlatAdd(F, Hx); FlatSort(F); K := FlatFind(F, Hx);
    End;
    F.E^[K].Sha := B; F.E^[K].Mode := $81A4;
    NotesCommit(Ref, F, 'Notes added by ''git notes ' + Sub + '''');
    Exit;
  End;
  ErrLn('error: unknown subcommand: `' + Sub + '''');
  Quit(129);
End;

{ ==================================================================== }
{ git bisect                                                            }
{ ==================================================================== }

Var
  BsTermBad, BsTermGood : String;

Function Plural2(N : LongInt; Const One, Many : String) : String; Forward;
Function CountGood : LongInt; Forward;
Function AncCount(K : LongInt; Var Cand : TShaSet) : LongInt; Forward;
Procedure BsFound(Const H : TSha); Forward;
Function BsNextCode(R : LongInt) : LongInt; Forward;
Function ExtractName(Const P : String) : String; Forward;
Function DirEmpty(Const D : String) : Boolean; Forward;

Procedure BsTerms;
Var B : TBuf; P : LongInt; S : String;
Begin
  BsTermBad := 'bad'; BsTermGood := 'good';
  BufInit(B);
  If FileLoad(GitPath('BISECT_TERMS'), B) Then
  Begin
    P := 0;
    If BufLine(B, P, S) Then BsTermBad := TrimS(S);
    If BufLine(B, P, S) Then BsTermGood := TrimS(S);
  End;
  BufFree(B);
End;

Procedure BsLog(Const S : String);
Begin
  If FAppendStr(GitPath('BISECT_LOG'), S + #10) Then ;
End;

{ prochaine etape ; rend 0 continue, 10 trouve, 2 erreur }
Function BsNext(Quiet1 : Boolean) : LongInt;
Var Bad, H, X : TSha; I, J, K, N, Best, BestV, BestW, W, Steps : LongInt; Cand : TShaSet; Cnt : ^TLongA; C : TCI; M : TBuf;
    Skip : TShaSet; HaveGood : Boolean; Nm : String;
Begin
  BsNext := 2;
  BsTerms;
  If Not RefRead('refs/bisect/' + BsTermBad, Bad) Then
  Begin
    HaveGood := False;
    RefsList(RefsT, 'refs/bisect/');
    For I := 0 To RefsT.N - 1 Do If StartsWith(RefsT.Name[I], 'refs/bisect/' + BsTermGood + '-') Then HaveGood := True;
    If HaveGood Then OutLn('status: waiting for bad commit, ' + IStr(CountGood) + ' good commit known')
    Else OutLn('status: waiting for both good and bad commits');
    BsNext := 0; Exit;
  End;
  RvReset;
  ListAdd(RvInc, Bad);
  RefsList(RefsT, 'refs/bisect/');
  HaveGood := False;
  SetInit(Skip, 64);
  For I := 0 To RefsT.N - 1 Do
  Begin
    If StartsWith(RefsT.Name[I], 'refs/bisect/' + BsTermGood + '-') Then
    Begin
      ListAdd(RvExc, RefsT.Sha[I]); HaveGood := True;
    End
    Else If StartsWith(RefsT.Name[I], 'refs/bisect/skip-') Then
      If SetAdd(Skip, RefsT.Sha[I]) Then ;
  End;
  If Not HaveGood Then
  Begin
    OutLn('status: waiting for good commit(s), bad commit known');
    BsNext := 0; Exit;
  End;
  RvWalk;
  N := RvN;
  If N = 0 Then
  Begin
    ErrLn('Some ' + BsTermGood + ' revs are not ancestors of the ' + BsTermBad + ' rev.');
    ErrLn('git bisect cannot work properly in this case.');
    ErrLn('Maybe you mistook ' + BsTermGood + ' and ' + BsTermBad + ' revs?');
    NdClear(NfSeen Or NfUnint Or NfAdded);
    Exit;
  End;
  If N = 1 Then
  Begin
    { premier commit fautif trouve }
    H := Nd^[RvOut^[0]].Sha;
    NdClear(NfSeen Or NfUnint Or NfAdded);
    BsFound(H);
    BsNext := 10; Exit;
  End;
  { poids : nombre d'ancetres de chaque candidat dans l'ensemble }
  SetInit(Cand, N * 2 + 16);
  For I := 0 To N - 1 Do If SetAdd(Cand, Nd^[RvOut^[I]].Sha) Then ;
  NdClear(NfSeen Or NfUnint Or NfAdded);
  GetMem(Cnt, N * 4);
  Best := -1; BestV := -1;
  For I := 0 To N - 1 Do
  Begin
    H := Nd^[RvOut^[I]].Sha;
    If SetHas(Skip, H) Then
    Begin
      Cnt^[I] := -1; Continue;
    End;
    W := AncCount(RvOut^[I], Cand);
    { le meilleur partage : min(w, n - w) maximal }
    If MinL(W, N - W) > BestV Then
    Begin
      BestV := MinL(W, N - W); Best := I; BestW := W;
    End;
  End;
  If Best < 0 Then
  Begin
    OutLn('There are only ''skip''ped commits left to test.');
    OutLn('The first ' + BsTermBad + ' commit could be any of:');
    For I := 0 To N - 1 Do OutLn(ShaHex(Nd^[RvOut^[I]].Sha));
    OutLn('We cannot bisect more!');
    FreeMem(Cnt, N * 4);
    BsNext := 2; Exit;
  End;
  H := Nd^[RvOut^[Best]].Sha;
  FreeMem(Cnt, N * 4);
  SetFree(Cand); SetFree(Skip);
  { estimation de git (estimate_bisect_steps) }
  K := N - BestW - 1;
  If N < 3 Then Steps := 0
  Else
  Begin
    J := 0; W := N;
    While W > 1 Do
    Begin
      W := W Shr 1; Inc(J);
    End;
    W := N - (1 Shl J);
    If (1 Shl J) < 3 * W Then Steps := J Else Steps := J - 1;
  End;
  OutLn('Bisecting: ' + IStr(K) + ' ' + Plural2(K, 'revision', 'revisions') + ' left to test after this (roughly ' +
    IStr(Steps) + ' ' + Plural2(Steps, 'step', 'steps') + ')');
  If Not CheckoutCommit(H, False, 'checkout') Then Exit;
  DetachHead(H, 'checkout: moving from ' + HeadLabel + ' to ' + ShaHex(H));
  If FileSaveStr(GitPath('BISECT_EXPECTED_REV'), ShaHex(H) + #10) Then ;
  OutLn('[' + ShaHex(H) + '] ' + SubjectOf(H));
  BsNext := 0;
End;

Function Plural2(N : LongInt; Const One, Many : String) : String;
Begin
  If N = 1 Then Plural2 := One Else Plural2 := Many;
End;

Function CountGood : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To RefsT.N - 1 Do If StartsWith(RefsT.Name[I], 'refs/bisect/' + BsTermGood + '-') Then Inc(N);
  CountGood := N;
End;

{ nombre d'ancetres (lui compris) du noeud K dans l'ensemble Cand }
Function AncCount(K : LongInt; Var Cand : TShaSet) : LongInt;
Var St : ^TLongA; SN, SCap, N, J, P, X : LongInt; Q : ^TLongA;
Begin
  SCap := 256; GetMem(St, SCap * 4); SN := 0; N := 0;
  St^[0] := K; SN := 1;
  Nd^[K].Flags := Nd^[K].Flags Or NfTmp;
  While SN > 0 Do
  Begin
    Dec(SN); X := St^[SN];
    Inc(N);
    For J := 0 To NdParents(X) - 1 Do
    Begin
      P := NdGet(Nd^[X].Par[J]);
      If (P < 0) Or ((Nd^[P].Flags And NfTmp) <> 0) Then Continue;
      If Not SetHas(Cand, Nd^[P].Sha) Then Continue;
      Nd^[P].Flags := Nd^[P].Flags Or NfTmp;
      If SN >= SCap Then
      Begin
        GetMem(Q, SCap * 8); Move(St^[0], Q^[0], SN * 4); FreeMem(St, SCap * 4); St := Q; SCap := SCap * 2;
      End;
      St^[SN] := P; Inc(SN);
    End;
  End;
  FreeMem(St, SCap * 4);
  NdClear(NfTmp);
  AncCount := N;
End;

Procedure BsFound(Const H : TSha);
Var C : TCI; M : TBuf; I : LongInt;
Begin
  OutLn(ShaHex(H) + ' is the first ' + BsTermBad + ' commit');
  LgDefaults;
  DecoOn := False;
  LgStat := True;
  LgShow(H, -1, -1);
  BsLog('# first ' + BsTermBad + ' commit: [' + ShaHex(H) + '] ' + SubjectOf(H));
End;

Procedure BsMark(Const Term, Rev : String);
Var H : TSha; Ref : String;
Begin
  If Not RevParse(Rev, H) Or Not ToCommit(H) Then Die('Bad rev input: ' + Rev);
  If Term = BsTermBad Then Ref := 'refs/bisect/' + BsTermBad
  Else If Term = 'skip' Then Ref := 'refs/bisect/skip-' + ShaHex(H)
  Else Ref := 'refs/bisect/' + BsTermGood + '-' + ShaHex(H);
  If Not RefWrite(Ref, H) Then Die('cannot write ' + Ref);
  BsLog('# ' + Term + ': [' + ShaHex(H) + '] ' + SubjectOf(H));
  BsLog('git bisect ' + Term + ' ' + ShaHex(H));
End;

Procedure BsReset(Const To1 : String);
Var Br : String; H : TSha; I : LongInt;
Begin
  If Not FileExist(GitPath('BISECT_START')) Then
  Begin
    OutLn('We are not bisecting.'); Exit;
  End;
  Br := To1;
  If Br = '' Then Br := FileFirst(GitPath('BISECT_START'));
  If RefRead('refs/heads/' + Br, H) Then
  Begin
    If Not DoSwitch(H, 'refs/heads/' + Br, Br, False, False) Then Quit(1);
  End
  Else If RevParse(Br, H) Then
  Begin
    If Not CheckoutCommit(H, False, 'checkout') Then Quit(1);
    DetachHead(H, 'checkout: moving from ' + HeadLabel + ' to ' + Br);
  End;
  RefsList(RefsT, 'refs/bisect/');
  For I := 0 To RefsT.N - 1 Do DeleteRef(RefsT.Name[I]);
  FileDel(GitPath('BISECT_START')); FileDel(GitPath('BISECT_LOG')); FileDel(GitPath('BISECT_TERMS'));
  FileDel(GitPath('BISECT_NAMES')); FileDel(GitPath('BISECT_EXPECTED_REV')); FileDel(GitPath('BISECT_ANCESTORS_OK'));
  FileDel(GitPath('BISECT_RUN'));
End;

Procedure CmdBisect;
Var I, R, Code : LongInt; Sub, A, Cmd, Term : String; H : TSha; Started : Boolean; Revs : TFlat; B : TBuf;
Begin
  NeedWork;
  BsTerms;
  If NArg < 2 Then
  Begin
    ErrLn('usage: git bisect (start|bad|new|good|old|terms|skip|next|reset|visualize|view|replay|log|run)');
    Quit(129);
  End;
  Sub := Arg[1];
  Started := FileExist(GitPath('BISECT_START'));
  FlatInit(Revs);
  If Sub = 'help' Then
  Begin
    NArg := 2; Arg[0] := 'help'; Arg[1] := 'bisect'; CmdHelp; Exit;
  End;
  If Sub = 'start' Then
  Begin
    If Started Then BsReset('');
    BsTermBad := 'bad'; BsTermGood := 'good';
    For I := 2 To NArg - 1 Do
    Begin
      A := Arg[I];
      If A = '--' Then Break;
      If StartsWith(A, '--term-new=') Or StartsWith(A, '--term-bad=') Then BsTermBad := Copy(A, Pos('=', A) + 1, 50)
      Else If StartsWith(A, '--term-old=') Or StartsWith(A, '--term-good=') Then BsTermGood := Copy(A, Pos('=', A) + 1, 50)
      Else If (A = '--no-checkout') Or (A = '--first-parent') Then
      Else FlatAdd(Revs, A);
    End;
    If HeadRef <> '' Then A := HeadBranch Else If RefRead('HEAD', H) Then A := ShaHex(H) Else Die('bad HEAD');
    If FileSaveStr(GitPath('BISECT_START'), A + #10) Then ;
    If FileSaveStr(GitPath('BISECT_TERMS'), BsTermBad + #10 + BsTermGood + #10) Then ;
    If FileSaveStr(GitPath('BISECT_NAMES'), #10) Then ;
    BsLog('git bisect start');
    For I := 0 To Revs.N - 1 Do
      If I = 0 Then BsMark(BsTermBad, Revs.E^[I].Path) Else BsMark(BsTermGood, Revs.E^[I].Path);
    Quit(BsNextCode(BsNext(False)));
  End;
  If Not Started Then
  Begin
    If (Sub = 'reset') Then
    Begin
      OutLn('We are not bisecting.'); Exit;
    End;
    ErrLn('You need to start by "git bisect start"');
    ErrLn('');
    ErrLn('Do you want me to do it for you [Y/n]? n');
    Quit(1);
  End;
  If (Sub = 'bad') Or (Sub = 'new') Or (Sub = BsTermBad) Then Term := BsTermBad
  Else If (Sub = 'good') Or (Sub = 'old') Or (Sub = BsTermGood) Then Term := BsTermGood
  Else If Sub = 'skip' Then Term := 'skip'
  Else Term := '';
  If Term <> '' Then
  Begin
    If NArg = 2 Then BsMark(Term, 'HEAD')
    Else For I := 2 To NArg - 1 Do BsMark(Term, Arg[I]);
    Quit(BsNextCode(BsNext(False)));
  End;
  If Sub = 'next' Then Quit(BsNextCode(BsNext(False)));
  If Sub = 'reset' Then
  Begin
    If NArg > 2 Then BsReset(Arg[2]) Else BsReset('');
    Exit;
  End;
  If Sub = 'log' Then
  Begin
    BufInit(B);
    If FileLoad(GitPath('BISECT_LOG'), B) Then OutMem(B, 0, B.N);
    BufFree(B);
    Exit;
  End;
  If Sub = 'terms' Then
  Begin
    OutLn('Your current terms are ' + BsTermGood + ' for the old state');
    OutLn('and ' + BsTermBad + ' for the new state.');
    Exit;
  End;
  If (Sub = 'visualize') Or (Sub = 'view') Then
  Begin
    NArg := 3; Arg[0] := 'log'; Arg[1] := '--oneline'; Arg[2] := 'refs/bisect/' + BsTermBad;
    CmdLog(False, False); Exit;
  End;
  If Sub = 'run' Then
  Begin
    If NArg < 3 Then Die('bisect run failed: no command provided.');
    Cmd := '';
    For I := 2 To NArg - 1 Do
    Begin
      If Cmd <> '' Then Cmd := Cmd + ' ';
      If Pos(' ', Arg[I]) > 0 Then Cmd := Cmd + '"' + Arg[I] + '"' Else Cmd := Cmd + Arg[I];
    End;
    Repeat
      OutLn('running ' + Cmd);
      OutFlush;
      Code := RunShell(Cmd);
      If (Code < 0) Or (Code >= 128) Then
      Begin
        ErrLn('bisect run failed: exit code ' + IStr(Code) + ' from ''' + Cmd + ''' is < 0 or >= 128');
        Quit(1);
      End;
      If Code = 0 Then Term := BsTermGood
      Else If Code = 125 Then Term := 'skip'
      Else Term := BsTermBad;
      BsMark(Term, 'HEAD');
      R := BsNext(False);
      OutFlush;
      If R = 10 Then
      Begin
        OutLn('bisect found first bad commit');
        Exit;
      End;
      If R <> 0 Then
      Begin
        ErrLn('bisect run failed: ''git bisect ' + Term + ''' exited with error code ' + IStr(R));
        Quit(R);
      End;
    Until False;
  End;
  If Sub = 'replay' Then Die('Zero Git: git bisect replay is not supported');
  ErrLn('error: unknown command: ''' + Sub + '''');
  Quit(1);
End;

Function BsNextCode(R : LongInt) : LongInt;
Begin
  If R = 10 Then BsNextCode := 0 Else BsNextCode := R;
End;

{ ==================================================================== }
{ git worktree                                                          }
{ ==================================================================== }

Function WtDir : String;
Begin
  WtDir := ComDir + '\worktrees';
End;

Function SlashPath(Const P : String) : String;
Var R : String; I : LongInt;
Begin
  R := P;
  For I := 1 To Length(R) Do If R[I] = '\' Then R[I] := '/';
  SlashPath := R;
End;

Procedure WtList(Porcelain : Boolean);
Var L, W : TFlat; I, K, Mx : LongInt; G, P, Hd, Br, Line : String; H : TSha; B : TBuf; Bare : Boolean;
Begin
  FlatInit(L); FlatInit(W); BufInit(B);
  { principal }
  If (ComDir = GitDir) And Not IsBare Then P := WorkDir
  Else If UpStr(ExtractName(ComDir)) = '.GIT' Then P := ParentOf(ComDir)
  Else P := ComDir;
  K := FlatAdd(W, SlashPath(P));
  W.E^[K].Path := SlashPath(P) + #1 + ComDir;
  DirList(WtDir, L, False);
  For I := 0 To L.N - 1 Do
  Begin
    G := WtDir + '\' + L.E^[I].Path;
    B.N := 0;
    If Not FileLoad(G + '\gitdir', B) Then Continue;
    P := TrimS(FirstLine(B));
    If EndsWith(P, '/.git') Then P := Copy(P, 1, Length(P) - 5);
    K := FlatAdd(W, P + #1 + G);
  End;
  Mx := 0;
  For I := 0 To W.N - 1 Do
    If Pos(#1, W.E^[I].Path) - 1 > Mx Then Mx := Pos(#1, W.E^[I].Path) - 1;
  For I := 0 To W.N - 1 Do
  Begin
    P := Copy(W.E^[I].Path, 1, Pos(#1, W.E^[I].Path) - 1);
    G := Copy(W.E^[I].Path, Pos(#1, W.E^[I].Path) + 1, 255);
    Hd := FileFirst(G + '\HEAD');
    Bare := (I = 0) And IsBare And (ComDir = GitDir);
    If StartsWith(Hd, 'ref: ') Then
    Begin
      Br := Copy(Hd, 6, 255);
      If Not RefRead(Br, H) Then H := ShaZero;
    End
    Else
    Begin
      Br := '';
      If Not ShaParse(Hd, H) Then H := ShaZero;
    End;
    If Porcelain Then
    Begin
      OutLn('worktree ' + P);
      If Bare Then OutLn('bare')
      Else
      Begin
        OutLn('HEAD ' + ShaHex(H));
        If Br <> '' Then OutLn('branch ' + Br) Else OutLn('detached');
      End;
      If FileExist(G + '\locked') And (I > 0) Then OutLn('locked');
      OutLn('');
    End
    Else
    Begin
      Line := PadR(P, Mx) + ' ';
      If Bare Then Line := Line + '(bare)'
      Else
      Begin
        Line := Line + Short(H) + ' ';
        If Br <> '' Then Line := Line + '[' + ShortRef(Br) + ']' Else Line := Line + '(detached HEAD)';
      End;
      If FileExist(G + '\locked') And (I > 0) Then Line := Line + ' locked';
      OutLn(Line);
    End;
  End;
  FlatFree(L); FlatFree(W); BufFree(B);
End;

Function ExtractName(Const P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '\') Do Dec(K);
  ExtractName := Copy(P, K + 1, 255);
End;

{ trouve l'arbre de travail lie par chemin ou nom ; '' sinon }
Function WtFind(Const Spec : String) : String;
Var L : TFlat; I : LongInt; G, P, A, R : String; B : TBuf;
Begin
  R := '';
  A := UpStr(SlashPath(AbsPath(Spec)));
  FlatInit(L); BufInit(B);
  DirList(WtDir, L, False);
  For I := 0 To L.N - 1 Do
  Begin
    G := WtDir + '\' + L.E^[I].Path;
    B.N := 0;
    If Not FileLoad(G + '\gitdir', B) Then Continue;
    P := TrimS(FirstLine(B));
    If EndsWith(P, '/.git') Then P := Copy(P, 1, Length(P) - 5);
    If (UpStr(P) = A) Or (UpStr(L.E^[I].Path) = UpStr(Spec)) Then
    Begin
      R := G; Break;
    End;
  End;
  FlatFree(L); BufFree(B);
  WtFind := R;
End;

{ supprime un dossier entier, .git compris }
Procedure RmTreeAll(Const Abs : String);
Var L : TFlat; I : LongInt;
Begin
  FlatInit(L);
  DirList(Abs, L, False);
  For I := 0 To L.N - 1 Do
    If L.E^[I].Mode <> 0 Then RmTreeAll(Abs + '\' + L.E^[I].Path)
    Else FileDel(Abs + '\' + L.E^[I].Path);
  FlatFree(L);
  Dummy0 := Ord(FRmDir(Abs));
End;

Procedure CmdWorktree;
Var I, K : LongInt; Sub, A, Path, NewB, Commit, Name, G, SaveGit, SaveWork, SaveCom, Mode : String; Force, Detach, ForceB,
    Porc, NoCheckout, Lock : Boolean; Args : TFlat; H, X : TSha; F, E : TFlat; Full : String;
Begin
  NeedRepo;
  If NArg < 2 Then
  Begin
    ErrLn('usage: git worktree add [-f] [--detach] [--checkout] [--lock [--reason <string>]]');
    ErrLn('                        [--orphan] [(-b | -B) <new-branch>] <path> [<commit-ish>]');
    ErrLn('   or: git worktree list [-v | --porcelain [-z]]');
    ErrLn('   or: git worktree lock [--reason <string>] <worktree>');
    ErrLn('   or: git worktree move <worktree> <new-path>');
    ErrLn('   or: git worktree prune [-n] [-v] [--expire <expire>]');
    ErrLn('   or: git worktree remove [-f] <worktree>');
    ErrLn('   or: git worktree repair [<path>...]');
    ErrLn('   or: git worktree unlock <worktree>');
    Quit(129);
  End;
  Sub := Arg[1];
  Force := False; Detach := False; ForceB := False; Porc := False; NoCheckout := False; Lock := False;
  NewB := '';
  FlatInit(Args);
  I := 2;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-f') Or (A = '--force') Then Force := True
    Else If (A = '-d') Or (A = '--detach') Then Detach := True
    Else If ((A = '-b') Or (A = '-B')) And (I + 1 < NArg) Then
    Begin
      NewB := Arg[I + 1]; ForceB := A = '-B'; Inc(I);
    End
    Else If A = '--porcelain' Then Porc := True
    Else If A = '--no-checkout' Then NoCheckout := True
    Else If A = '--lock' Then Lock := True
    Else If (A = '-v') Or (A = '--verbose') Or (A = '-n') Or (A = '--dry-run') Or (A = '--checkout') Or
            (A = '-q') Or (A = '--quiet') Or (A = '--track') Or (A = '--no-track') Or (A = '--guess-remote') Then
    Else If (A = '--reason') Or (A = '--expire') Then Inc(I)
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 2, 255) + '''')
    Else FlatAdd(Args, A);
    Inc(I);
  End;
  If Sub = 'list' Then
  Begin
    WtList(Porc); Exit;
  End;
  If Sub = 'prune' Then
  Begin
    FlatInit(F);
    DirList(WtDir, F, False);
    For I := 0 To F.N - 1 Do
    Begin
      G := WtDir + '\' + F.E^[I].Path;
      A := FileFirst(G + '\gitdir');
      For K := 1 To Length(A) Do If A[K] = '/' Then A[K] := '\';
      If (A = '') Or (Not FileExist(A) And Not FileExist(G + '\locked')) Then RemoveTree(G);
    End;
    Exit;
  End;
  If (Sub = 'lock') Or (Sub = 'unlock') Then
  Begin
    If Args.N < 1 Then Die('<worktree> required');
    G := WtFind(Args.E^[0].Path);
    If G = '' Then Die('''' + Args.E^[0].Path + ''' is not a working tree');
    If Sub = 'lock' Then
    Begin
      If FileExist(G + '\locked') Then Die('''' + Args.E^[0].Path + ''' is already locked');
      If FileSaveStr(G + '\locked', '') Then ;
    End
    Else
    Begin
      If Not FileExist(G + '\locked') Then Die('''' + Args.E^[0].Path + ''' is not locked');
      FileDel(G + '\locked');
    End;
    Exit;
  End;
  If Sub = 'remove' Then
  Begin
    If Args.N < 1 Then Die('<worktree> required');
    G := WtFind(Args.E^[0].Path);
    If G = '' Then Die('''' + Args.E^[0].Path + ''' is not a working tree');
    If FileExist(G + '\locked') And Not Force Then Die('cannot remove a locked working tree;' + #10 + 'use ''remove -f -f'' to override or unlock first');
    A := FileFirst(G + '\gitdir');
    For K := 1 To Length(A) Do If A[K] = '/' Then A[K] := '\';
    Path := ParentOf(A);
    If Not Force Then
    Begin
      { verifie qu'il est propre }
      SaveGit := GitDir; SaveWork := WorkDir;
      GitDir := G; WorkDir := Path; IdxLoaded := False; Idx.N := 0;
      StatusCompute(1);
      If (StStaged.N > 0) Or (StUnstaged.N > 0) Or (StUntracked.N > 0) Then
        Die('''' + Args.E^[0].Path + ''' contains modified or untracked files, use --force to delete it');
      GitDir := SaveGit; WorkDir := SaveWork; IdxLoaded := False; Idx.N := 0;
    End;
    RmTreeAll(Path);
    RemoveTree(G);
    Exit;
  End;
  If Sub = 'move' Then
  Begin
    If Args.N < 2 Then Die('<worktree> and <new-path> required');
    G := WtFind(Args.E^[0].Path);
    If G = '' Then Die('''' + Args.E^[0].Path + ''' is not a working tree');
    A := FileFirst(G + '\gitdir');
    For K := 1 To Length(A) Do If A[K] = '/' Then A[K] := '\';
    Path := AbsPath(Args.E^[1].Path);
    If DirExist(Path) Then Path := Path + '\' + ExtractName(ParentOf(A));
    If Not FileRen(ParentOf(A), Path) Then Die('failed to move ''' + ParentOf(A) + ''' to ''' + Path + '''');
    If FileSaveStr(G + '\gitdir', SlashPath(Path) + '/.git' + #10) Then ;
    Exit;
  End;
  If Sub = 'repair' Then Exit;
  If Sub <> 'add' Then
  Begin
    ErrLn('error: unknown subcommand: `' + Sub + ''''); Quit(129);
  End;
  { add }
  If Args.N < 1 Then Die('<path> required');
  Path := AbsPath(Args.E^[0].Path);
  If Args.N > 1 Then Commit := Args.E^[1].Path Else Commit := '';
  If DirExist(Path) And Not DirEmpty(Path) Then Die('''' + Args.E^[0].Path + ''' already exists');
  Name := ExtractName(Path);
  G := WtDir + '\' + Name;
  K := 1;
  While DirExist(G) Do
  Begin
    G := WtDir + '\' + Name + IStr(K); Inc(K);
  End;
  { quoi extraire }
  Full := '';
  If NewB <> '' Then
  Begin
    If Commit = '' Then Commit := 'HEAD';
    If Not RevParse(Commit, H) Or Not ToCommit(H) Then Die('invalid reference: ' + Commit);
    Mode := 'new branch ''' + NewB + '''';
  End
  Else If Commit = '' Then
  Begin
    { branche du nom du dossier }
    NewB := Name;
    If RefRead('refs/heads/' + NewB, H) Then
    Begin
      Full := 'refs/heads/' + NewB; NewB := '';
      Mode := 'checking out ''' + Name + '''';
    End
    Else
    Begin
      If Not RefRead('HEAD', H) Then Die('invalid reference: HEAD');
      Mode := 'new branch ''' + NewB + '''';
    End;
    If Detach Then
    Begin
      NewB := ''; Full := '';
      If Not RefRead('HEAD', H) Then Die('invalid reference: HEAD');
    End;
  End
  Else
  Begin
    If Not Detach And RefRead('refs/heads/' + Commit, H) Then
    Begin
      Full := 'refs/heads/' + Commit;
      Mode := 'checking out ''' + Commit + '''';
    End
    Else
    Begin
      If Not RevParse(Commit, H) Or Not ToCommit(H) Then Die('invalid reference: ' + Commit);
      Mode := 'detached HEAD ' + Short(H);
    End;
  End;
  If Detach Then Mode := 'detached HEAD ' + Short(H);
  If (Full <> '') And Not Force Then
  Begin
    A := BranchInWorktree(Full);
    If (A = '') And (HeadRef = Full) And (WorkDir <> '') Then A := WorkDir;
    If A <> '' Then Die('''' + ShortRef(Full) + ''' is already used by worktree at ''' + SlashPath(A) + '''');
  End;
  If NewB <> '' Then CreateBranch(NewB, Commit, ForceB, False, False);
  If NewB <> '' Then Full := 'refs/heads/' + NewB;
  OutLn('Preparing worktree (' + Mode + ')');
  MkDirs(G);
  MkDirs(Path);
  If FileSaveStr(G + '\gitdir', SlashPath(Path) + '/.git' + #10) Then ;
  If FileSaveStr(G + '\commondir', '../..' + #10) Then ;
  If Full <> '' Then
  Begin
    If FileSaveStr(G + '\HEAD', 'ref: ' + Full + #10) Then ;
  End
  Else If FileSaveStr(G + '\HEAD', ShaHex(H) + #10) Then ;
  If FileSaveStr(Path + '\.git', 'gitdir: ' + SlashPath(G) + #10) Then ;
  If Lock Then If FileSaveStr(G + '\locked', '') Then ;
  { extraction dans le nouvel arbre }
  SaveGit := GitDir; SaveWork := WorkDir; SaveCom := ComDir;
  GitDir := G; WorkDir := Path;
  IdxLoaded := False; Idx.N := 0;
  If Not NoCheckout Then
  Begin
    FlatInit(E); FlatInit(F);
    FlatOf(H, F);
    IdxLoaded := True; IdxDirty := True;
    If Not SwitchTrees(E, F, True, 'checkout') Then Die('could not checkout');
    FlatFree(E); FlatFree(F);
  End;
  LogRef('HEAD', ShaZero, H, 'reset: moving to HEAD');
  OutLn('HEAD is now at ' + Short(H) + ' ' + SubjectOf(H));
  GitDir := SaveGit; WorkDir := SaveWork; ComDir := SaveCom;
  IdxLoaded := False; Idx.N := 0;
End;

Function DirEmpty(Const D : String) : Boolean;
Var L : TFlat;
Begin
  FlatInit(L);
  DirList(D, L, True);
  DirEmpty := L.N = 0;
  FlatFree(L);
End;

{ ==================================================================== }
{ git archive (tar, tgz, zip)                                           }
{ ==================================================================== }

Procedure PutLE16(Var B : TBuf; V : LongInt);
Begin
  BufByte(B, V And 255); BufByte(B, (V Shr 8) And 255);
End;

Procedure PutLE32(Var B : TBuf; V : LongInt);
Begin
  BufByte(B, V And 255); BufByte(B, (V Shr 8) And 255);
  BufByte(B, (V Shr 16) And 255); BufByte(B, (V Shr 24) And 255);
End;

Function OctN(V, W : LongInt) : String;
Var R : String;
Begin
  R := '';
  Repeat
    R := Chr(48 + (V And 7)) + R; V := V Shr 3;
  Until V = 0;
  While Length(R) < W Do R := '0' + R;
  OctN := R;
End;

Function OctParse(Const S : String) : LongInt;
Var I, V : LongInt;
Begin
  V := 0;
  For I := 1 To Length(S) Do
    If (S[I] >= '0') And (S[I] <= '7') Then V := V * 8 + Ord(S[I]) - 48 Else Break;
  OctParse := V;
End;

Var
  ArFmt, ArPrefix : String;
  ArOut : TBuf;
  ArMTime, ArTzMin : LongInt;
  ArPaths : TFlat;
  ArVerbose : Boolean;
  ArZipCd : TBuf;
  ArZipN : LongInt;

Procedure TarField(Var H : Array Of Byte; Ofs : LongInt; Const S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do H[Ofs + I - 1] := Ord(S[I]);
End;

Procedure TarHeader(Const Name : String; Mode, Size : LongInt; Typ : Char; Const Link : String);
Var H : Array[0..511] Of Byte; I, Sum, K : LongInt; N, Pf : String;
Begin
  FillChar(H, 512, 0);
  N := Name; Pf := '';
  If Length(N) > 100 Then
  Begin
    K := Length(N);
    While (K > 0) And Not ((N[K] = '/') And (Length(N) - K <= 100) And (K - 1 <= 155)) Do Dec(K);
    If K > 0 Then
    Begin
      Pf := Copy(N, 1, K - 1); N := Copy(N, K + 1, 255);
    End
    Else N := Copy(N, 1, 100);
  End;
  TarField(H, 0, N);
  TarField(H, 100, OctN(Mode, 7));
  TarField(H, 108, '0000000');
  TarField(H, 116, '0000000');
  TarField(H, 124, OctN(Size, 11));
  TarField(H, 136, OctN(ArMTime, 11));
  For I := 148 To 155 Do H[I] := 32;
  H[156] := Ord(Typ);
  TarField(H, 157, Link);
  TarField(H, 257, 'ustar');
  TarField(H, 263, '00');
  TarField(H, 265, 'root');
  TarField(H, 297, 'root');
  TarField(H, 329, '0000000');
  TarField(H, 337, '0000000');
  TarField(H, 345, Pf);
  Sum := 0;
  For I := 0 To 511 Do Sum := Sum + H[I];
  TarField(H, 148, OctN(Sum, 7));
  H[155] := 0;
  BufMem(ArOut, H, 512);
End;

Procedure TarPad;
Var Z : Array[0..511] Of Byte; R : LongInt;
Begin
  R := ArOut.N Mod 512;
  If R = 0 Then Exit;
  FillChar(Z, 512, 0);
  BufMem(ArOut, Z, 512 - R);
End;

{ enregistrement pax "longueur cle=valeur\n" }
Function PaxRec(Const K, V : String) : String;
Var L, D : LongInt; S : String;
Begin
  L := Length(K) + Length(V) + 3;
  D := Length(IStr(L));
  If Length(IStr(L + D)) > D Then Inc(D);
  S := IStr(L + D) + ' ' + K + '=' + V + #10;
  PaxRec := S;
End;

Procedure DosTime(Var T, D : LongInt);
Var Y, M, Dd, H, Mi, S, Wd : LongInt;
Begin
  UnixToCivil(ArMTime + ArTzMin * 60, Y, M, Dd, H, Mi, S, Wd);
  If Y < 1980 Then
  Begin
    Y := 1980; M := 1; Dd := 1; H := 0; Mi := 0; S := 0;
  End;
  T := (H Shl 11) Or (Mi Shl 5) Or (S Div 2);
  D := ((Y - 1980) Shl 9) Or (M Shl 5) Or Dd;
End;

Procedure ZipEntry(Const Name : String; Mode : LongInt; Var Data : TBuf; IsDir : Boolean);
Var Crc, Meth, CSz, Ofs, Tm, Dt, Attr, Need : LongInt; Z : TBuf; Flg : LongInt; I : LongInt;
Begin
  BufInit(Z);
  Crc := 0; Meth := 0; CSz := 0;
  If Not IsDir And (Data.N > 0) Then
  Begin
    Crc := Crc32(Data, 0, Data.N);
    ZDeflate(Data, 0, Data.N, Z);
    If Z.N - 6 < Data.N Then
    Begin
      Meth := 8; CSz := Z.N - 6;
    End
    Else CSz := Data.N;
  End;
  If Meth = 8 Then Need := 20 Else Need := 10;
  Flg := 0;
  For I := 1 To Length(Name) Do If Ord(Name[I]) >= 128 Then Flg := $800;
  DosTime(Tm, Dt);
  Ofs := ArOut.N;
  PutLE32(ArOut, $04034B50);
  PutLE16(ArOut, Need); PutLE16(ArOut, Flg); PutLE16(ArOut, Meth);
  PutLE16(ArOut, Tm); PutLE16(ArOut, Dt);
  PutLE32(ArOut, Crc); PutLE32(ArOut, CSz); PutLE32(ArOut, Data.N * Ord(Not IsDir));
  PutLE16(ArOut, Length(Name)); PutLE16(ArOut, 0);
  BufStr(ArOut, Name);
  If Not IsDir Then
  Begin
    If Meth = 8 Then BufAppend(ArOut, Z, 2, CSz)
    Else BufAppend(ArOut, Data, 0, Data.N);
  End;
  If IsDir Then Attr := ($41ED Shl 16) Or $10 Else Attr := Mode Shl 16;
  PutLE32(ArZipCd, $02014B50);
  PutLE16(ArZipCd, $317); PutLE16(ArZipCd, Need); PutLE16(ArZipCd, Flg); PutLE16(ArZipCd, Meth);
  PutLE16(ArZipCd, Tm); PutLE16(ArZipCd, Dt);
  PutLE32(ArZipCd, Crc); PutLE32(ArZipCd, CSz); PutLE32(ArZipCd, Data.N * Ord(Not IsDir));
  PutLE16(ArZipCd, Length(Name)); PutLE16(ArZipCd, 0); PutLE16(ArZipCd, 0);
  PutLE16(ArZipCd, 0); PutLE16(ArZipCd, 0);
  PutLE32(ArZipCd, Attr); PutLE32(ArZipCd, Ofs);
  BufStr(ArZipCd, Name);
  Inc(ArZipN);
  BufFree(Z);
End;

Function ArWanted(Const P : String; IsDir : Boolean) : Boolean;
Var I : LongInt; A : String;
Begin
  If ArPaths.N = 0 Then
  Begin
    ArWanted := True; Exit;
  End;
  ArWanted := True;
  For I := 0 To ArPaths.N - 1 Do
  Begin
    A := ArPaths.E^[I].Path;
    If (P = A) Or StartsWith(P, A + '/') Then Exit;
    If IsDir And StartsWith(A, P + '/') Then Exit;
  End;
  ArWanted := False;
End;

Procedure ArEmit(Const Name : String; Mode : LongInt; Var Data : TBuf; Kind : Char);
Var Full, Pax : String; Pm : LongInt; E : TBuf;
Begin
  Full := ArPrefix + Name;
  If ArVerbose Then ErrLn(Full);
  If ArFmt = 'zip' Then
  Begin
    If Kind = '5' Then
    Begin
      BufInit(E); ZipEntry(Full, Mode, E, True); BufFree(E);
    End
    Else ZipEntry(Full, Mode, Data, False);
    Exit;
  End;
  If Kind = '5' Then Pm := $1FD
  Else If Kind = '2' Then Pm := $1FF
  Else If (Mode And $49) <> 0 Then Pm := $1FD
  Else Pm := $1B4;
  If Length(Full) > 100 Then
  Begin
    If (Pos('/', Copy(Full, Length(Full) - 100, 255)) = 0) Or (Length(Full) > 250) Then
    Begin
      Pax := PaxRec('path', Full);
      TarHeader('PaxHeaders/' + Copy(ExtractName(OsPath(Full)), 1, 80), $1B4, Length(Pax), 'x', '');
      BufStr(ArOut, Pax); TarPad;
    End;
  End;
  If Kind = '2' Then
  Begin
    TarHeader(Full, Pm, 0, '2', BufStrAt(Data, 0, MinL(Data.N, 100)));
    Exit;
  End;
  If Kind = '5' Then
  Begin
    TarHeader(Full, Pm, 0, '5', ''); Exit;
  End;
  TarHeader(Full, Pm, Data.N, '0', '');
  BufAppend(ArOut, Data, 0, Data.N);
  TarPad;
End;

Procedure ArWalk(Const T : TSha; Const Pfx : String);
Var D, B : TBuf; Ty, P, Q, Md : LongInt; S : TSha; Nm, MdS : String;
Begin
  BufInit(D); BufInit(B);
  If ReadObject(T, Ty, D) And (Ty = OtTree) Then
  Begin
    P := 0;
    While P < D.N Do
    Begin
      Q := P;
      While (Q < D.N) And (D.P^[Q] <> 32) Do Inc(Q);
      MdS := BufStrAt(D, P, Q - P);
      P := Q + 1;
      While (Q < D.N) And (D.P^[Q] <> 0) Do Inc(Q);
      Nm := Pfx + BufStrAt(D, P, Q - P);
      ShaFrom(D, Q + 1, S);
      P := Q + 21;
      Md := OctParse(MdS);
      If (MdS = '40000') Or (MdS = '160000') Then
      Begin
        If Not ArWanted(Nm, True) Then Continue;
        B.N := 0;
        ArEmit(Nm + '/', Md, B, '5');
        If MdS = '40000' Then ArWalk(S, Nm + '/');
      End
      Else
      Begin
        If Not ArWanted(Nm, False) Then Continue;
        B.N := 0;
        If Not BlobLoad(S, B) Then Die('unable to read ' + ShaHex(S));
        If MdS = '120000' Then ArEmit(Nm, Md, B, '2')
        Else ArEmit(Nm, Md, B, '0');
      End;
    End;
  End;
  BufFree(D); BufFree(B);
End;

Procedure CmdArchive;
Var I, K, Crc : LongInt; A, OutF, Tree, Pax : String; H, T, C : TSha; Ci : TCI; M, Z, G : TBuf; IsCommit, ListF : Boolean;
Begin
  NeedRepo;
  ArFmt := ''; ArPrefix := ''; OutF := ''; Tree := ''; ArVerbose := False; ListF := False;
  FlatInit(ArPaths);
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If StartsWith(A, '--format=') Then ArFmt := Copy(A, 10, 20)
    Else If StartsWith(A, '--prefix=') Then ArPrefix := Copy(A, 10, 255)
    Else If StartsWith(A, '--output=') Then OutF := Copy(A, 10, 255)
    Else If ((A = '-o') Or (A = '--output')) And (I + 1 < NArg) Then
    Begin
      OutF := Arg[I + 1]; Inc(I);
    End
    Else If (A = '--prefix') And (I + 1 < NArg) Then
    Begin
      ArPrefix := Arg[I + 1]; Inc(I);
    End
    Else If (A = '-l') Or (A = '--list') Then ListF := True
    Else If (A = '-v') Or (A = '--verbose') Then ArVerbose := True
    Else If (Length(A) = 2) And (A[1] = '-') And (A[2] >= '0') And (A[2] <= '9') Then
    Else If StartsWith(A, '--remote') Or StartsWith(A, '--exec') Then Die('Zero Git: git archive --remote is not supported')
    Else If A = '--worktree-attributes' Then
    Else If A = '--' Then
    Else If (A <> '') And (A[1] = '-') Then
    Begin
      ErrLn('error: unknown option `' + Copy(A, 3, 255) + '''');
      ErrLn('usage: git archive [<options>] <tree-ish> [<path>...]');
      Quit(129);
    End
    Else If Tree = '' Then Tree := A
    Else K := FlatAdd(ArPaths, A);
    Inc(I);
  End;
  If ListF Then
  Begin
    OutLn('tar'); OutLn('tgz'); OutLn('tar.gz'); OutLn('zip'); Exit;
  End;
  If Tree = '' Then
  Begin
    ErrLn('usage: git archive [<options>] <tree-ish> [<path>...]');
    Quit(129);
  End;
  If ArFmt = '' Then
  Begin
    A := LowStr(OutF);
    If EndsWith(A, '.zip') Then ArFmt := 'zip'
    Else If EndsWith(A, '.tgz') Or EndsWith(A, '.tar.gz') Then ArFmt := 'tgz'
    Else ArFmt := 'tar';
  End;
  If ArFmt = 'tar.gz' Then ArFmt := 'tgz';
  If (ArFmt <> 'tar') And (ArFmt <> 'zip') And (ArFmt <> 'tgz') Then Die('Unknown archive format ''' + ArFmt + '''');
  If Not RevParse(Tree, H) Then Die('not a valid object name: ' + Tree);
  C := H;
  IsCommit := ToCommit(C);
  BufInit(M);
  ArMTime := NowUnix; ArTzMin := 0;
  If IsCommit And CiRead(C, Ci, M) Then
  Begin
    ArMTime := Ci.CTime; ArTzMin := TzMinutes(Ci.CTz);
  End;
  T := H;
  If Not ToTree(T) Then Die('not a tree object: ' + ShaHex(H));
  For K := 0 To ArPaths.N - 1 Do
  Begin
    A := ArPaths.E^[K].Path;
    For I := 1 To Length(A) Do If A[I] = '\' Then A[I] := '/';
    While EndsWith(A, '/') Do Delete(A, Length(A), 1);
    ArPaths.E^[K].Path := A;
  End;
  BufInit(ArOut); BufInit(ArZipCd); ArZipN := 0;
  If (ArFmt <> 'zip') And IsCommit Then
  Begin
    Pax := PaxRec('comment', ShaHex(C));
    TarHeader('pax_global_header', $1B6, Length(Pax), 'g', '');
    BufStr(ArOut, Pax); TarPad;
  End;
  If ArPrefix <> '' Then
  Begin
    If EndsWith(ArPrefix, '/') And (ArPaths.N = 0) Then
    Begin
      BufInit(Z);
      A := ArPrefix; ArPrefix := '';
      ArEmit(A, $41ED, Z, '5');
      ArPrefix := A;
      BufFree(Z);
    End;
  End;
  ArWalk(T, '');
  If ArFmt = 'zip' Then
  Begin
    K := ArOut.N;
    BufAppend(ArOut, ArZipCd, 0, ArZipCd.N);
    PutLE32(ArOut, $06054B50);
    PutLE16(ArOut, 0); PutLE16(ArOut, 0);
    PutLE16(ArOut, ArZipN); PutLE16(ArOut, ArZipN);
    PutLE32(ArOut, ArZipCd.N); PutLE32(ArOut, K);
    If IsCommit Then
    Begin
      PutLE16(ArOut, 40); BufStr(ArOut, ShaHex(C));
    End
    Else PutLE16(ArOut, 0);
  End
  Else
  Begin
    { fin : deux blocs nuls, puis bourrage a 10240 octets }
    BufInit(Z);
    For I := 1 To 1024 Do BufByte(ArOut, 0);
    While (ArOut.N Mod 10240) <> 0 Do BufByte(ArOut, 0);
    If ArFmt = 'tgz' Then
    Begin
      BufInit(G);
      BufByte(G, $1F); BufByte(G, $8B); BufByte(G, 8); BufByte(G, 0);
      PutLE32(G, 0); BufByte(G, 0); BufByte(G, 3);
      ZDeflate(ArOut, 0, ArOut.N, Z);
      BufAppend(G, Z, 2, Z.N - 6);
      Crc := Crc32(ArOut, 0, ArOut.N);
      PutLE32(G, Crc); PutLE32(G, ArOut.N);
      ArOut.N := 0;
      BufAppend(ArOut, G, 0, G.N);
      BufFree(G);
    End;
    BufFree(Z);
  End;
  If OutF <> '' Then
  Begin
    If Not FileSave(AbsPath(OutF), ArOut, 0, ArOut.N) Then Die('could not create archive file ''' + OutF + '''');
  End
  Else
  Begin
    OutMem(ArOut, 0, ArOut.N); OutFlush;
  End;
  BufFree(ArOut); BufFree(ArZipCd); BufFree(M);
End;

{ ==================================================================== }
{ Ensembles d'objets a transmettre (bundle, push, depots locaux)        }
{ ==================================================================== }

{ objets accessibles depuis Tips mais pas depuis Bases }
Procedure CollectObjects(Var Tips, Bases : TShaList; Var L : TShaList);
Var Excl, Added : TShaSet; I, K : LongInt; H, X : TSha; C : TCommit; TT : LongInt;
Begin
  L.N := 0;
  SetInit(Excl, 4096); SetInit(Added, 4096);
  RvReset;
  For I := 0 To Tips.N - 1 Do
  Begin
    H := Tips.H^[I];
    { objets etiquettes annotees }
    While ObjType(H) = OtTag Do
    Begin
      If SetAdd(Added, H) Then ListAdd(L, H);
      If Not TagTarget(H, X, TT) Then Break;
      H := X;
    End;
    If ObjType(H) = OtCommit Then ListAdd(RvInc, H)
    Else If ObjType(H) = OtTree Then TreeObjs(H, Excl, Added, L, True)
    Else If SetAdd(Added, H) Then ListAdd(L, H);
  End;
  For I := 0 To Bases.N - 1 Do
  Begin
    H := Bases.H^[I];
    If HasObject(H) And ToCommit(H) Then
    Begin
      ListAdd(RvExc, H);
      If CommitRead(H, C, Nil) Then TreeObjs(C.Tree, Excl, Added, L, False);
    End;
  End;
  If RvInc.N > 0 Then RvWalk;
  For I := 0 To RvN - 1 Do
  Begin
    H := Nd^[RvOut^[I]].Sha;
    If SetAdd(Added, H) Then ListAdd(L, H);
  End;
  For I := 0 To RvN - 1 Do
    If CommitRead(Nd^[RvOut^[I]].Sha, C, Nil) Then TreeObjs(C.Tree, Excl, Added, L, True);
  NdClear(NfSeen Or NfUnint Or NfAdded);
  RvN := 0;
  SetFree(Excl); SetFree(Added);
End;

{ pack des objets de L dans P ; rend Faux si un objet manque }
Function BuildPack(Var L : TShaList; Var P : TBuf) : Boolean;
Var I, T, Sz : LongInt; D : TBuf; Fn : String; Ok : Boolean;
Begin
  BufInit(D);
  PackBegin(P, L.N);
  Ok := True;
  For I := 0 To L.N - 1 Do
  Begin
    If (I And 15) = 0 Then GitProgress('Compressing objects', I, L.N);
    D.N := 0;
    If Not ObjGet(L.H^[I], T, Sz, D, Fn) Then
    Begin
      GitErr := 'missing object ' + ShaHex(L.H^[I]); Ok := False; Break;
    End;
    If Fn <> '' Then Ok := PackAddFile(P, T, Fn) Else PackAdd(P, T, D);
    If GitOom Then
    Begin
      GitErr := 'out of memory'; Ok := False;
    End;
    If Not Ok Then Break;
  End;
  If Ok Then PackEnd(P);
  ProgEnd;
  BufFree(D);
  BuildPack := Ok;
End;

{ ==================================================================== }
{ git bundle                                                            }
{ ==================================================================== }

Var
  BdlRefs : TRefs;                     { references du paquet }
  BdlReq : TRefs;                      { prealables }
  BdlPack : LongInt;                   { position du pack dans le fichier }

Function BundleRead(Const Path : String; Var B : TBuf) : Boolean;
Var P : LongInt; S : String; H : TSha;
Begin
  BundleRead := False;
  BdlRefs.N := 0; BdlReq.N := 0;
  If Not FileLoad(Path, B) Then Exit;
  P := 0;
  If Not BufLine(B, P, S) Then Exit;
  If (S <> '# v2 git bundle') And (S <> '# v3 git bundle') Then Exit;
  While BufLine(B, P, S) Do
  Begin
    If S = '' Then
    Begin
      BdlPack := P; BundleRead := True; Exit;
    End;
    If S[1] = '@' Then Continue;
    If S[1] = '-' Then
    Begin
      If ShaParse(Copy(S, 2, 40), H) Then RefsAdd(BdlReq, Copy(S, 43, 255), H);
    End
    Else If ShaParse(Copy(S, 1, 40), H) Then RefsAdd(BdlRefs, Copy(S, 42, 255), H);
  End;
End;

Function IsBundleFile(Const Path : String) : Boolean;
Var F, N : LongInt; Hd : Array[0..15] Of Byte; S : String; I : LongInt;
Begin
  IsBundleFile := False;
  If Not FileExist(Path) Or DirExist(Path) Then Exit;
  F := FOpenR(Path);
  If F < 0 Then Exit;
  N := FReadAt(F, 0, PBytes(@Hd), 15);
  FClose(F);
  S := '';
  For I := 0 To N - 1 Do S := S + Chr(Hd[I]);
  IsBundleFile := StartsWith(S, '# v2 git bundle') Or StartsWith(S, '# v3 git bundle');
End;

{ indexe le pack du paquet (deja lu dans B) }
Function BundleUnpack(Var B : TBuf) : Boolean;
Var Nm : String; Ok : Boolean;
Begin
  BundleUnpack := True;
  If B.N - BdlPack <= 32 Then Exit;
  Nm := TmpPath('bundle.pack');
  Ok := FileSave(Nm, B, BdlPack, B.N - BdlPack);
  If Ok Then Ok := IndexPackFile(Nm);
  FileDel(Nm);
  PacksScan;
  BundleUnpack := Ok;
End;

Procedure BundleListRefs(Const Title1, TitleN : String; Var R : TRefs);
Var I : LongInt;
Begin
  If R.N = 1 Then OutLn(Title1) Else OutLn(Replace1(TitleN, '%d', IStr(R.N)));
  For I := 0 To R.N - 1 Do OutLn(ShaHex(R.Sha[I]) + ' ' + R.Name[I]);
End;

Function Replace1(Const S, A, B : String) : String;
Var K : LongInt; R : String;
Begin
  R := S;
  K := Pos(A, R);
  If K > 0 Then R := Copy(R, 1, K - 1) + B + Copy(R, K + Length(A), 255);
  Replace1 := R;
End;

Procedure CmdBundle;
Var Sub, F, A, Nm, Full : String; I, K, J : LongInt; B, P : TBuf; Tips, Bases, L : TShaList; H, X : TSha;
    Ok, Quiet1, AllR : Boolean; C : TCommit;
Begin
  If NArg < 3 Then
  Begin
    ErrLn('usage: git bundle create [-q | --quiet | --progress]');
    ErrLn('                         [--version=<version>] <file> <git-rev-list args>');
    ErrLn('   or: git bundle verify [-q | --quiet] <file>');
    ErrLn('   or: git bundle list-heads <file> [<refname>...]');
    ErrLn('   or: git bundle unbundle [--progress] <file> [<refname>...]');
    Quit(129);
  End;
  Sub := Arg[1];
  Quiet1 := False;
  I := 2;
  While (I < NArg) And StartsWith(Arg[I], '-') And (Sub <> 'create') Do
  Begin
    If (Arg[I] = '-q') Or (Arg[I] = '--quiet') Then Quiet1 := True;
    Inc(I);
  End;
  If Sub = 'create' Then
    While (I < NArg) And (StartsWith(Arg[I], '--version=') Or (Arg[I] = '-q') Or (Arg[I] = '--quiet') Or (Arg[I] = '--progress')) Do
    Begin
      If (Arg[I] = '-q') Or (Arg[I] = '--quiet') Then Quiet1 := True;
      Inc(I);
    End;
  If I >= NArg Then Die('Need a <file> argument');
  F := Arg[I]; Inc(I);
  BufInit(B); BufInit(P);
  If Sub = 'create' Then
  Begin
    NeedRepo;
    FillChar(Tips, SizeOf(Tips), 0); FillChar(Bases, SizeOf(Bases), 0); FillChar(L, SizeOf(L), 0);
    FillChar(BdlRefs, SizeOf(BdlRefs), 0);
    BdlRefs.N := 0;
    AllR := False;
    While I < NArg Do
    Begin
      A := Arg[I];
      If (A = '--all') Or (A = '--branches') Or (A = '--tags') Then
      Begin
        If A = '--all' Then RefsList(RefsT, 'refs/')
        Else If A = '--branches' Then RefsList(RefsT, 'refs/heads/')
        Else RefsList(RefsT, 'refs/tags/');
        For K := 0 To RefsT.N - 1 Do
          If Not StartsWith(RefsT.Name[K], 'refs/stash') Then
          Begin
            RefsAdd(BdlRefs, RefsT.Name[K], RefsT.Sha[K]);
            ListAdd(Tips, RefsT.Sha[K]);
          End;
        If (A = '--all') And RefRead('HEAD', H) Then
        Begin
          RefsAdd(BdlRefs, 'HEAD', H); ListAdd(Tips, H);
        End;
      End
      Else If Pos('..', A) > 0 Then
      Begin
        K := Pos('..', A);
        Nm := Copy(A, 1, K - 1);
        If Not RevParse(Nm, X) Or Not ToCommit(X) Then Die('bad revision ''' + A + '''');
        ListAdd(Bases, X);
        Nm := Copy(A, K + 2, 255);
        If Nm = '' Then Nm := 'HEAD';
        If Not RevParse(Nm, H) Then Die('bad revision ''' + A + '''');
        If DwimRef(Nm, Full, X) Then RefsAdd(BdlRefs, Full, H) Else RefsAdd(BdlRefs, Nm, H);
        ListAdd(Tips, H);
      End
      Else If (A <> '') And (A[1] = '^') Then
      Begin
        If Not RevParse(Copy(A, 2, 255), X) Or Not ToCommit(X) Then Die('bad revision ''' + A + '''');
        ListAdd(Bases, X);
      End
      Else If StartsWith(A, '--since=') Or StartsWith(A, '--max-count=') Or StartsWith(A, '-') Then
      Begin
        Die('Zero Git: unsupported rev-list option in bundle: ' + A);
      End
      Else
      Begin
        If Not RevParse(A, H) Then Die('bad revision ''' + A + '''');
        If A = 'HEAD' Then Full := 'HEAD'
        Else If Not DwimRef(A, Full, X) Then Full := '';
        If Full <> '' Then RefsAdd(BdlRefs, Full, H);
        ListAdd(Tips, H);
      End;
      Inc(I);
    End;
    If BdlRefs.N = 0 Then Die('Refusing to create empty bundle.');
    CollectObjects(Tips, Bases, L);
    BufStr(B, '# v2 git bundle' + #10);
    For K := 0 To Bases.N - 1 Do
      If CommitRead(Bases.H^[K], C, Nil) Then
        BufStr(B, '-' + ShaHex(Bases.H^[K]) + ' ' + C.Summary + #10);
    For K := 0 To BdlRefs.N - 1 Do BufStr(B, ShaHex(BdlRefs.Sha[K]) + ' ' + BdlRefs.Name[K] + #10);
    BufStr(B, #10);
    If Not BuildPack(L, P) Then Die(GitErr);
    BufAppend(B, P, 0, P.N);
    If Not FileSave(AbsPath(F), B, 0, B.N) Then Die('cannot create ''' + F + '''');
    If Not Quiet1 Then
    Begin
      ErrLn('Enumerating objects: ' + IStr(L.N) + ', done.');
      ErrLn('Total ' + IStr(L.N) + ' (delta 0), reused 0 (delta 0), pack-reused 0');
    End;
    ListFree(Tips); ListFree(Bases); ListFree(L);
    Exit;
  End;
  If Not BundleRead(AbsPath(F), B) Then
  Begin
    If Not FileExist(AbsPath(F)) Then Die('could not open ''' + F + '''');
    Die('''' + F + ''' does not look like a v2 or v3 bundle file');
  End;
  If Sub = 'list-heads' Then
  Begin
    For K := 0 To BdlRefs.N - 1 Do
    Begin
      Ok := I >= NArg;
      For J := I To NArg - 1 Do If (BdlRefs.Name[K] = Arg[J]) Or EndsWith(BdlRefs.Name[K], '/' + Arg[J]) Then Ok := True;
      If Ok Then OutLn(ShaHex(BdlRefs.Sha[K]) + ' ' + BdlRefs.Name[K]);
    End;
    Exit;
  End;
  If Sub = 'verify' Then
  Begin
    NeedRepo;
    Ok := True;
    For K := 0 To BdlReq.N - 1 Do
      If Not HasObject(BdlReq.Sha[K]) Then
      Begin
        If Ok Then ErrLn('error: Repository lacks these prerequisite commits:');
        ErrLn('error: ' + ShaHex(BdlReq.Sha[K]) + ' ' + BdlReq.Name[K]);
        Ok := False;
      End;
    If Not Ok Then Quit(1);
    If Not Quiet1 Then
    Begin
      BundleListRefs('The bundle contains this ref:', 'The bundle contains these %d refs:', BdlRefs);
      If BdlReq.N = 0 Then OutLn('The bundle records a complete history.')
      Else BundleListRefs('The bundle requires this ref:', 'The bundle requires these %d refs:', BdlReq);
    End;
    ErrLn(F + ' is okay');
    Exit;
  End;
  If Sub = 'unbundle' Then
  Begin
    NeedRepo;
    For K := 0 To BdlReq.N - 1 Do
      If Not HasObject(BdlReq.Sha[K]) Then Die('Repository lacks these prerequisite commits:' + #10 + 'error: ' + ShaHex(BdlReq.Sha[K]));
    If Not BundleUnpack(B) Then Die('index-pack died: ' + GitErr);
    For K := 0 To BdlRefs.N - 1 Do OutLn(ShaHex(BdlRefs.Sha[K]) + ' ' + BdlRefs.Name[K]);
    Exit;
  End;
  ErrLn('error: unknown subcommand: `' + Sub + '''');
  Quit(129);
End;

{ ==================================================================== }
{ Application de correctifs (git apply, utilise par git am)             }
{ ==================================================================== }

Const
  MaxPF = 512;

Type
  TPFile = Record
    OldP, NewP : String;
    IsNew, IsDel, IsRen, IsCopy, Binary : Boolean;
    OldMode, NewMode : LongInt;
    H0, H1 : LongInt;                  { lignes des sections @@ dans le correctif }
    Ad, De : LongInt;
    Res : TBuf;
  End;
  TPFiles = Array[0..MaxPF - 1] Of TPFile;

Function UnQuote(Const S : String) : String; Forward;
Function Base64Dec(Const S : String) : String; Forward;
Procedure AmHeader(Const S : String); Forward;

Var
  PF : ^TPFiles;
  PFN : LongInt;
  PL : ^TLongA;                        { debuts de lignes du correctif }
  PLN, PLCap : LongInt;
  ApStrip : LongInt;
  ApReverse, ApVerbose : Boolean;
  ApErr : String;

Procedure PLBuild(Var P : TBuf);
Var I : LongInt; Q : ^TLongA;
Begin
  If PL = Nil Then
  Begin
    PLCap := 1024; GetMem(PL, PLCap * 4);
  End;
  PLN := 0;
  I := 0;
  While I < P.N Do
  Begin
    If PLN + 2 >= PLCap Then
    Begin
      GetMem(Q, PLCap * 8); Move(PL^[0], Q^[0], PLN * 4); FreeMem(PL, PLCap * 4); PL := Q; PLCap := PLCap * 2;
    End;
    PL^[PLN] := I; Inc(PLN);
    While (I < P.N) And (P.P^[I] <> 10) Do Inc(I);
    Inc(I);
  End;
  PL^[PLN] := P.N;
End;

{ ligne K du correctif, sans fin de ligne (CR compris) }
Function PLine(Var P : TBuf; K : LongInt) : String;
Var A, E : LongInt;
Begin
  A := PL^[K]; E := PL^[K + 1];
  If (E > A) And (P.P^[E - 1] = 10) Then Dec(E);
  If (E > A) And (P.P^[E - 1] = 13) Then Dec(E);
  PLine := BufStrAt(P, A, MinL(E - A, 255));
End;

{ longueur de la ligne K sans LF : un CR fait partie du contenu (comme git) }
Function PLen(Var P : TBuf; K : LongInt) : LongInt;
Var A, E : LongInt;
Begin
  A := PL^[K]; E := PL^[K + 1];
  If (E > A) And (P.P^[E - 1] = 10) Then Dec(E);
  PLen := E - A;
End;

Function StripP(S : String; N : LongInt) : String;
Var K : LongInt;
Begin
  If (S <> '') And (S[1] = '"') Then S := UnQuote(S);
  K := Pos(#9, S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  While N > 0 Do
  Begin
    K := Pos('/', S);
    If K = 0 Then Break;
    Delete(S, 1, K);
    Dec(N);
  End;
  StripP := S;
End;

Function UnQuote(Const S : String) : String;
Var R : String; I, V : LongInt;
Begin
  R := ''; I := 2;
  While I < Length(S) Do
  Begin
    If (S[I] = '\') And (I + 1 < Length(S)) Then
    Begin
      Inc(I);
      If (S[I] >= '0') And (S[I] <= '7') Then
      Begin
        V := OctParse(Copy(S, I, 3)); R := R + Chr(V); I := I + 3; Continue;
      End
      Else If S[I] = 'n' Then R := R + #10
      Else If S[I] = 't' Then R := R + #9
      Else R := R + S[I];
    End
    Else R := R + S[I];
    Inc(I);
  End;
  UnQuote := R;
End;

{ "@@ -a,b +c,d @@" }
Function HunkHdr(Const S : String; Var OS, OL, NS, NL : LongInt) : Boolean;
Var I : LongInt;
  Function Num(Var V : LongInt) : Boolean;
  Begin
    V := 0; Num := False;
    While (I <= Length(S)) And (S[I] >= '0') And (S[I] <= '9') Do
    Begin
      V := V * 10 + Ord(S[I]) - 48; Inc(I); Num := True;
    End;
  End;
Begin
  HunkHdr := False;
  If Not StartsWith(S, '@@ -') Then Exit;
  I := 5;
  If Not Num(OS) Then Exit;
  OL := 1;
  If (I <= Length(S)) And (S[I] = ',') Then
  Begin
    Inc(I); If Not Num(OL) Then Exit;
  End;
  If Copy(S, I, 2) <> ' +' Then Exit;
  I := I + 2;
  If Not Num(NS) Then Exit;
  NL := 1;
  If (I <= Length(S)) And (S[I] = ',') Then
  Begin
    Inc(I); If Not Num(NL) Then Exit;
  End;
  HunkHdr := True;
End;

{ decoupe le correctif en fichiers ; rend Faux (ApErr) si mal forme }
Function PatchParse(Var P : TBuf; From, Upto : LongInt) : Boolean;
Var K, J, OS, OL, NS, NL : LongInt; S, A, B : String; F : ^TPFile; InGit : Boolean;
Begin
  PatchParse := False;
  If PF = Nil Then
  Begin
    GetMem(PF, SizeOf(TPFiles));
    FillChar(PF^, SizeOf(TPFiles), 0);
  End;
  For K := 0 To PFN - 1 Do BufFree(PF^[K].Res);
  PFN := 0;
  K := From;
  F := Nil;
  While K < Upto Do
  Begin
    S := PLine(P, K);
    If StartsWith(S, 'diff --git ') Or (StartsWith(S, '--- ') And (K + 1 < Upto) And StartsWith(PLine(P, K + 1), '+++ ')
       And ((F = Nil) Or (F^.H0 >= 0) Or Not InGit)) Then
    Begin
      If PFN >= MaxPF Then
      Begin
        ApErr := 'too many files in patch'; Exit;
      End;
      F := @PF^[PFN]; Inc(PFN);
      F^.OldP := ''; F^.NewP := ''; F^.IsNew := False; F^.IsDel := False; F^.IsRen := False; F^.IsCopy := False;
      F^.Binary := False; F^.OldMode := 0; F^.NewMode := 0; F^.H0 := -1; F^.H1 := -1; F^.Ad := 0; F^.De := 0;
      BufInit(F^.Res);
      InGit := StartsWith(S, 'diff --git ');
      If InGit Then
      Begin
        A := Copy(S, 12, 255);
        J := Pos(' b/', A);
        If (J > 0) And (ApStrip = 1) Then
        Begin
          F^.OldP := StripP(Copy(A, 1, J - 1), ApStrip);
          F^.NewP := StripP(Copy(A, J + 1, 255), ApStrip);
        End
        Else
        Begin
          J := Pos(' ', A);
          F^.OldP := StripP(Copy(A, 1, J - 1), ApStrip);
          F^.NewP := StripP(Copy(A, J + 1, 255), ApStrip);
        End;
        Inc(K);
        Continue;
      End;
    End;
    If F = Nil Then
    Begin
      Inc(K); Continue;
    End;
    If F^.H0 < 0 Then
    Begin
      If StartsWith(S, 'new file mode ') Then
      Begin
        F^.IsNew := True; F^.NewMode := OctParse(Copy(S, 15, 10));
      End
      Else If StartsWith(S, 'deleted file mode ') Then
      Begin
        F^.IsDel := True; F^.OldMode := OctParse(Copy(S, 19, 10));
      End
      Else If StartsWith(S, 'old mode ') Then F^.OldMode := OctParse(Copy(S, 10, 10))
      Else If StartsWith(S, 'new mode ') Then F^.NewMode := OctParse(Copy(S, 10, 10))
      Else If StartsWith(S, 'rename from ') Then
      Begin
        F^.IsRen := True; F^.OldP := StripP(Copy(S, 13, 255), 0);
      End
      Else If StartsWith(S, 'rename to ') Then F^.NewP := StripP(Copy(S, 11, 255), 0)
      Else If StartsWith(S, 'copy from ') Then
      Begin
        F^.IsCopy := True; F^.OldP := StripP(Copy(S, 11, 255), 0);
      End
      Else If StartsWith(S, 'copy to ') Then F^.NewP := StripP(Copy(S, 9, 255), 0)
      Else If StartsWith(S, 'index ') Then
      Begin
        J := Pos(' ', Copy(S, 7, 255));
        If (J > 0) And (F^.NewMode = 0) Then
        Begin
          F^.OldMode := OctParse(Copy(S, 7 + J, 10)); F^.NewMode := F^.OldMode;
        End;
      End
      Else If StartsWith(S, 'Binary files ') Or StartsWith(S, 'GIT binary patch') Then F^.Binary := True
      Else If StartsWith(S, '--- ') Then
      Begin
        A := Copy(S, 5, 255);
        If A <> '/dev/null' Then
        Begin
          If (F^.OldP = '') Or Not InGit Then F^.OldP := StripP(A, ApStrip);
        End
        Else F^.IsNew := True;
      End
      Else If StartsWith(S, '+++ ') Then
      Begin
        A := Copy(S, 5, 255);
        If A <> '/dev/null' Then
        Begin
          If (F^.NewP = '') Or Not InGit Then F^.NewP := StripP(A, ApStrip);
        End
        Else F^.IsDel := True;
      End
      Else If StartsWith(S, '@@ ') Then
      Begin
        F^.H0 := K;
        Continue;
      End;
      Inc(K);
      Continue;
    End;
    { sections }
    If StartsWith(S, '@@ ') Then
    Begin
      If Not HunkHdr(S, OS, OL, NS, NL) Then
      Begin
        ApErr := 'corrupt patch at line ' + IStr(K + 1); Exit;
      End;
      Inc(K);
      While (K < Upto) And ((OL > 0) Or (NL > 0)) Do
      Begin
        If PLen(P, K) = 0 Then
        Begin
          Dec(OL); Dec(NL);
        End
        Else
        Begin
          Case Chr(P.P^[PL^[K]]) Of
            ' ' : Begin Dec(OL); Dec(NL); End;
            '-' : Begin Dec(OL); Inc(F^.De); End;
            '+' : Begin Dec(NL); Inc(F^.Ad); End;
            '\' : ;
          Else
            Begin
              ApErr := 'corrupt patch at line ' + IStr(K + 1); Exit;
            End;
          End;
        End;
        Inc(K);
      End;
      While (K < Upto) And (PLen(P, K) > 0) And (P.P^[PL^[K]] = Ord('\')) Do Inc(K);
      F^.H1 := K;
      Continue;
    End;
    Inc(K);
  End;
  For K := 0 To PFN - 1 Do
  Begin
    If PF^[K].OldP = '' Then PF^[K].OldP := PF^[K].NewP;
    If PF^[K].NewP = '' Then PF^[K].NewP := PF^[K].OldP;
    If PF^[K].H1 < 0 Then PF^[K].H1 := PF^[K].H0;
  End;
  If PFN = 0 Then
  Begin
    ApErr := 'No valid patches in input (allow with "--allow-empty")'; Exit;
  End;
  PatchParse := True;
End;

{ applique les sections du fichier F a l'image Pre ; resultat dans F.Res }
Function ApplyHunks(Var P : TBuf; Var F : TPFile; Var Pre : TBuf) : Boolean;
Var LS : ^TLongA; LN, Cap, I, K, J, OS, OL, NS, NL, Cur, Pos1, Off, Delta, NO, HEnd : LongInt;
    OldK : ^TLongA; NewK : ^TLongA; OldN, NewN, Q : LongInt; S : String; Ok, NoEolOld, NoEolNew, Last : Boolean;
    PreNoEol : Boolean; Ch : Char;

  Function LineEq(PK, LI : LongInt) : Boolean;
  Var A, L, B, E, X : LongInt;
  Begin
    LineEq := False;
    If (LI < 0) Or (LI >= LN) Then Exit;
    A := PL^[PK] + 1; L := PLen(P, PK) - 1;
    If L < 0 Then L := 0;
    B := LS^[LI]; E := LS^[LI + 1];
    If (E > B) And (Pre.P^[E - 1] = 10) Then Dec(E);
    If E - B <> L Then
    Begin
      { tolere un CR final d'un seul cote }
      If (E - B = L + 1) And (Pre.P^[E - 1] = 13) Then Dec(E)
      Else If (L = E - B + 1) And (L > 0) And (P.P^[A + L - 1] = 13) Then Dec(L)
      Else Exit;
    End;
    For X := 0 To L - 1 Do If P.P^[A + X] <> Pre.P^[B + X] Then Exit;
    LineEq := True;
  End;

  Function MatchAt(At : LongInt) : Boolean;
  Var X : LongInt;
  Begin
    MatchAt := False;
    If (At < 0) Or (At + OldN > LN) Then Exit;
    For X := 0 To OldN - 1 Do If Not LineEq(OldK^[X], At + X) Then Exit;
    MatchAt := True;
  End;

  Procedure PutPre(A, B : LongInt);
  Begin
    If B > A Then BufAppend(F.Res, Pre, LS^[A], LS^[B] - LS^[A]);
  End;

Begin
  ApplyHunks := False;
  F.Res.N := 0;
  Cap := 256; GetMem(LS, Cap * 4); LN := 0;
  I := 0;
  While I < Pre.N Do
  Begin
    If LN + 2 >= Cap Then
    Begin
      GetMem(OldK, Cap * 8); Move(LS^[0], OldK^[0], LN * 4); FreeMem(LS, Cap * 4); LS := Pointer(OldK); Cap := Cap * 2;
    End;
    LS^[LN] := I; Inc(LN);
    While (I < Pre.N) And (Pre.P^[I] <> 10) Do Inc(I);
    Inc(I);
  End;
  LS^[LN] := Pre.N;
  PreNoEol := (Pre.N > 0) And (Pre.P^[Pre.N - 1] <> 10);
  GetMem(OldK, (F.H1 - F.H0 + 2) * 4); GetMem(NewK, (F.H1 - F.H0 + 2) * 4);
  Cur := 0; Off := 0; Ok := True;
  K := F.H0;
  While Ok And (K < F.H1) Do
  Begin
    S := PLine(P, K);
    If Not HunkHdr(S, OS, OL, NS, NL) Then
    Begin
      Inc(K); Continue;
    End;
    Inc(K);
    OldN := 0; NewN := 0; NoEolOld := False; NoEolNew := False; Last := False;
    Ch := ' ';
    While (K < F.H1) And Not StartsWith(PLine(P, K), '@@ ') Do
    Begin
      If PLen(P, K) = 0 Then Ch := ' ' Else Ch := Chr(P.P^[PL^[K]]);
      If ApReverse Then
      Begin
        If Ch = '+' Then Ch := '-' Else If Ch = '-' Then Ch := '+';
      End;
      If Ch = '\' Then
      Begin
        If Last Then NoEolNew := True;
        If Not Last Then NoEolOld := True;
        { ligne de contexte : les deux cotes }
        If (K > 0) And (PLen(P, K - 1) > 0) And (P.P^[PL^[K - 1]] = 32) Then
        Begin
          NoEolOld := True; NoEolNew := True;
        End;
      End
      Else If Ch = ' ' Then
      Begin
        OldK^[OldN] := K; Inc(OldN); NewK^[NewN] := K; Inc(NewN); Last := True;
      End
      Else If Ch = '-' Then
      Begin
        OldK^[OldN] := K; Inc(OldN); Last := False;
      End
      Else If Ch = '+' Then
      Begin
        NewK^[NewN] := K; Inc(NewN); Last := True;
      End;
      Inc(K);
    End;
    If ApReverse Then
    Begin
      Q := OS; OS := NS; NS := Q;
    End;
    { position attendue }
    If OldN = 0 Then Pos1 := OS Else Pos1 := OS - 1;
    Pos1 := Pos1 + Off;
    If Pos1 < Cur Then Pos1 := Cur;
    J := -1;
    If (OldN = 0) And (Pos1 <= LN) Then J := Pos1
    Else
      For Delta := 0 To LN Do
      Begin
        If (Pos1 + Delta <= LN) And MatchAt(Pos1 + Delta) Then
        Begin
          J := Pos1 + Delta; Break;
        End;
        If (Delta > 0) And (Pos1 - Delta >= Cur) And MatchAt(Pos1 - Delta) Then
        Begin
          J := Pos1 - Delta; Break;
        End;
        If (Pos1 + Delta > LN) And (Pos1 - Delta < Cur) Then Break;
      End;
    If J < 0 Then
    Begin
      ApErr := 'patch failed: ' + F.OldP + ':' + IStr(OS);
      Ok := False; Break;
    End;
    Off := J - (OS - 1);
    PutPre(Cur, J);
    For Q := 0 To NewN - 1 Do
    Begin
      If PLen(P, NewK^[Q]) > 0 Then BufAppend(F.Res, P, PL^[NewK^[Q]] + 1, PLen(P, NewK^[Q]) - 1);
      If Not ((Q = NewN - 1) And NoEolNew) Then BufByte(F.Res, 10);
    End;
    Cur := J + OldN;
  End;
  If Ok Then PutPre(Cur, LN);
  { image d'origine sans fin de ligne, remplacee : la derniere ligne en a une }
  FreeMem(OldK, (F.H1 - F.H0 + 2) * 4); FreeMem(NewK, (F.H1 - F.H0 + 2) * 4);
  FreeMem(LS, Cap * 4);
  ApplyHunks := Ok;
End;

{ Mode : 0 arbre de travail, 1 index et arbre (--index), 2 index seul (--cached) ;
  Check : verification seulement }
Function ApplyPatch(Var P : TBuf; From, Upto, Mode : LongInt; Check : Boolean) : Boolean;
Var I, K, Md, Sz, Tm : LongInt; Pre : TBuf; H : TSha; Exists : Boolean; F : ^TPFile; S, T : String;
Begin
  ApplyPatch := False;
  If Not PatchParse(P, From, Upto) Then
  Begin
    ErrLn('error: ' + ApErr); Exit;
  End;
  If ApReverse Then
    For I := 0 To PFN - 1 Do
    Begin
      F := @PF^[I];
      S := F^.OldP; F^.OldP := F^.NewP; F^.NewP := S;
      Exists := F^.IsNew; F^.IsNew := F^.IsDel; F^.IsDel := Exists;
      K := F^.OldMode; F^.OldMode := F^.NewMode; F^.NewMode := K;
      K := F^.Ad; F^.Ad := F^.De; F^.De := K;
    End;
  If Mode > 0 Then IdxLoad;
  BufInit(Pre);
  For I := 0 To PFN - 1 Do
  Begin
    F := @PF^[I];
    If F^.Binary Then
    Begin
      ErrLn('error: cannot apply binary patch to ''' + F^.NewP + ''' without full index line');
      ErrLn('error: ' + F^.NewP + ': patch does not apply');
      BufFree(Pre); Exit;
    End;
    Pre.N := 0;
    If Mode = 0 Then Exists := FileExist(WorkPath(F^.OldP)) And Not DirExist(WorkPath(F^.OldP))
    Else Exists := IdxLookup(F^.OldP, 0, H);
    If F^.IsNew Then
    Begin
      If Exists Or ((Mode = 1) And FileExist(WorkPath(F^.NewP))) Then
      Begin
        If Mode = 0 Then ErrLn('error: ' + F^.NewP + ': already exists in working directory')
        Else ErrLn('error: ' + F^.NewP + ': already exists in index');
        BufFree(Pre); Exit;
      End;
    End
    Else
    Begin
      If Not Exists Then
      Begin
        If Mode = 0 Then ErrLn('error: ' + F^.OldP + ': No such file or directory')
        Else ErrLn('error: ' + F^.OldP + ': does not exist in index');
        BufFree(Pre); Exit;
      End;
      If Mode = 0 Then
      Begin
        If Not FileLoad(WorkPath(F^.OldP), Pre) Then
        Begin
          ErrLn('error: ' + F^.OldP + ': unable to read'); BufFree(Pre); Exit;
        End;
      End
      Else
      Begin
        If Not BlobLoad(H, Pre) Then
        Begin
          ErrLn('error: ' + F^.OldP + ': unable to read'); BufFree(Pre); Exit;
        End;
        If (Mode = 1) And WorkDirty(F^.OldP) Then
        Begin
          ErrLn('error: ' + F^.OldP + ': does not match index'); BufFree(Pre); Exit;
        End;
      End;
    End;
    If (F^.IsRen) And (Mode <> 2) And FileExist(WorkPath(F^.NewP)) And (UpStr(F^.NewP) <> UpStr(F^.OldP)) Then
    Begin
      ErrLn('error: ' + F^.NewP + ': already exists in working directory'); BufFree(Pre); Exit;
    End;
    If F^.H0 >= 0 Then
    Begin
      If Not ApplyHunks(P, F^, Pre) Then
      Begin
        ErrLn('error: ' + ApErr);
        ErrLn('error: ' + F^.OldP + ': patch does not apply');
        BufFree(Pre); Exit;
      End;
    End
    Else
    Begin
      F^.Res.N := 0; BufAppend(F^.Res, Pre, 0, Pre.N);
    End;
    If F^.IsDel And (F^.Res.N > 0) Then
    Begin
      ErrLn('error: removal patch leaves file contents');
      ErrLn('error: ' + F^.OldP + ': patch does not apply');
      BufFree(Pre); Exit;
    End;
    If ApVerbose Then ErrLn('Checking patch ' + F^.NewP + '...');
  End;
  BufFree(Pre);
  If Check Then
  Begin
    ApplyPatch := True; Exit;
  End;
  { ecriture }
  For I := 0 To PFN - 1 Do
  Begin
    F := @PF^[I];
    If F^.IsDel Or (F^.IsRen And (F^.OldP <> F^.NewP)) Then
    Begin
      If Mode <> 2 Then RemoveWorkFile(F^.OldP);
      If Mode > 0 Then IdxRemove(F^.OldP);
      If F^.IsDel Then Continue;
    End;
    Md := F^.NewMode;
    If Md = 0 Then
    Begin
      Md := $81A4;
      If (Mode > 0) And (IdxFind(F^.NewP) >= 0) Then Md := Idx.E^[IdxFind(F^.NewP)].Mode;
    End;
    If Mode <> 2 Then
    Begin
      MkDirs(ParentOf(WorkPath(F^.NewP)));
      If Not FileSave(WorkPath(F^.NewP), F^.Res, 0, F^.Res.N) Then
      Begin
        ErrLn('error: unable to write file ''' + F^.NewP + ''' mode ' + OctStr(Md)); Exit;
      End;
    End;
    If Mode > 0 Then
    Begin
      If Not WriteObject(OtBlob, F^.Res, H) Then Exit;
      If (Mode = 1) And WorkStat(F^.NewP, Sz, Tm) Then IdxSet(F^.NewP, H, Md, Sz, Tm)
      Else IdxSet(F^.NewP, H, Md, 0, 0);
    End;
    If ApVerbose Then ErrLn('Applied patch ' + F^.NewP + ' cleanly.');
  End;
  If Mode > 0 Then IdxSave;
  ApplyPatch := True;
End;

Procedure ApStat(Numstat, Summary : Boolean);
Var I, NW, Mx, TA, TD, W, GA, GD : LongInt; Bar, Nm : String; F : ^TPFile;
Begin
  NW := 0; Mx := 0; TA := 0; TD := 0;
  For I := 0 To PFN - 1 Do
  Begin
    F := @PF^[I];
    If Numstat Then
    Begin
      OutLn(IStr(F^.Ad) + #9 + IStr(F^.De) + #9 + F^.NewP); Continue;
    End;
    If Length(F^.NewP) > NW Then NW := Length(F^.NewP);
    If F^.Ad + F^.De > Mx Then Mx := F^.Ad + F^.De;
    TA := TA + F^.Ad; TD := TD + F^.De;
  End;
  If Numstat Then Exit;
  If Not Summary Then
  Begin
    W := Length(IStr(Mx));
    For I := 0 To PFN - 1 Do
    Begin
      F := @PF^[I];
      GA := F^.Ad; GD := F^.De;
      If Mx > 40 Then
      Begin
        GA := (GA * 40) Div Mx; GD := (GD * 40) Div Mx;
        If (F^.Ad > 0) And (GA = 0) Then GA := 1;
        If (F^.De > 0) And (GD = 0) Then GD := 1;
      End;
      Bar := '';
      While GA > 0 Do
      Begin
        Bar := Bar + '+'; Dec(GA);
      End;
      While GD > 0 Do
      Begin
        Bar := Bar + '-'; Dec(GD);
      End;
      If Bar <> '' Then Bar := ' ' + Bar;
      OutLn(' ' + PadR(F^.NewP, NW) + ' | ' + PadL(IStr(F^.Ad + F^.De), W) + Bar);
    End;
    OutStatSummary(PFN, TA, TD);
  End;
  For I := 0 To PFN - 1 Do
  Begin
    F := @PF^[I];
    If F^.IsNew Then OutLn(' create mode ' + OctStr(F^.NewMode) + ' ' + F^.NewP)
    Else If F^.IsDel Then OutLn(' delete mode ' + OctStr(F^.OldMode) + ' ' + F^.OldP)
    Else If F^.IsRen Then OutLn(' rename ' + F^.OldP + ' => ' + F^.NewP + ' (100%)');
  End;
End;

Procedure CmdApply;
Var I, Mode, K : LongInt; A : String; Check, Stat, Num, Summ, DoApply, AnyOk : Boolean; B : TBuf; Files : TFlat;
Begin
  Mode := 0; Check := False; Stat := False; Num := False; Summ := False; DoApply := False;
  ApStrip := 1; ApReverse := False; ApVerbose := False;
  FlatInit(Files);
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If A = '--check' Then Check := True
    Else If A = '--stat' Then Stat := True
    Else If A = '--numstat' Then Num := True
    Else If A = '--summary' Then Summ := True
    Else If A = '--apply' Then DoApply := True
    Else If A = '--index' Then Mode := 1
    Else If A = '--cached' Then Mode := 2
    Else If (A = '-R') Or (A = '--reverse') Then ApReverse := True
    Else If (A = '-v') Or (A = '--verbose') Then ApVerbose := True
    Else If StartsWith(A, '-p') Then ApStrip := StrToIntDef(Copy(A, 3, 5), 1)
    Else If (A = '-3') Or (A = '--3way') Or (A = '--whitespace=fix') Or StartsWith(A, '--whitespace') Or (A = '--recount') Or
            (A = '--unidiff-zero') Or (A = '-q') Or (A = '--quiet') Or StartsWith(A, '-C') Or (A = '--allow-empty') Then
    Else If (A = '--reject') Then
    Else If (A <> '-') And (A <> '') And (A[1] = '-') Then
    Begin
      ErrLn('error: unknown option `' + Copy(A, 3, 255) + '''');
      ErrLn('usage: git apply [<options>] [<patch>...]');
      Quit(129);
    End
    Else K := FlatAdd(Files, A);
  End;
  If Mode > 0 Then NeedWork
  Else If (GitDir <> '') Then NeedWork;
  BufInit(B);
  If Files.N = 0 Then K := FlatAdd(Files, '-');
  For I := 0 To Files.N - 1 Do
  Begin
    B.N := 0;
    If Files.E^[I].Path = '-' Then ReadStdin(B)
    Else If Not FileLoad(AbsPath(Files.E^[I].Path), B) Then Die('can''t open patch ''' + Files.E^[I].Path + ''': No such file or directory');
    PLBuild(B);
    If Stat Or Num Or Summ Then
    Begin
      If Not PatchParse(B, 0, PLN) Then Die(ApErr);
      If ApReverse Then
        For K := 0 To PFN - 1 Do
        Begin
          A := PF^[K].OldP; PF^[K].OldP := PF^[K].NewP; PF^[K].NewP := A;
        End;
      ApStat(Num, Summ And Not Stat);
      If Not DoApply And Not Check Then Continue;
    End;
    If Not ApplyPatch(B, 0, PLN, Mode, Check) Then Quit(1);
  End;
End;


{ ==================================================================== }
{ git format-patch                                                      }
{ ==================================================================== }

Function MailSlug(Const S : String) : String;
Var R : String; I : LongInt; C : Char; Dash : Boolean;
Begin
  R := ''; Dash := False;
  For I := 1 To Length(S) Do
  Begin
    C := S[I];
    If ((C >= 'a') And (C <= 'z')) Or ((C >= 'A') And (C <= 'Z')) Or ((C >= '0') And (C <= '9')) Or (C = '.') Or (C = '_') Then
    Begin
      If Dash And (R <> '') Then R := R + '-';
      Dash := False;
      R := R + C;
    End
    Else Dash := True;
    If Length(R) >= 52 Then Break;
  End;
  While (R <> '') And ((R[1] = '.') Or (R[1] = '-')) Do Delete(R, 1, 1);
  While (R <> '') And ((R[Length(R)] = '.') Or (R[Length(R)] = '-')) Do Delete(R, Length(R), 1);
  MailSlug := R;
End;

Function NeedsQ(Const S : String) : Boolean;
Var I : LongInt;
Begin
  NeedsQ := False;
  For I := 1 To Length(S) Do If Ord(S[I]) >= 128 Then NeedsQ := True;
End;

{ encodage RFC 2047 (Q) }
Function QEnc(Const S : String) : String;
Var R : String; I : LongInt; C : Char;
Begin
  If Not NeedsQ(S) Then
  Begin
    QEnc := S; Exit;
  End;
  R := '=?UTF-8?q?';
  For I := 1 To Length(S) Do
  Begin
    C := S[I];
    If C = ' ' Then R := R + '=20'
    Else If (Ord(C) >= 128) Or (C = '=') Or (C = '?') Or (C = '_') Or (Ord(C) < 32) Then R := R + '=' + UpStr(HexB(Ord(C)))
    Else R := R + C;
    If Length(R) > 240 Then Break;
  End;
  QEnc := R + '?=';
End;

Function QDec(Const S : String) : String;
Var R, W, Enc : String; I, K, E, V : LongInt;
Begin
  R := S;
  Repeat
    I := Pos('=?', R);
    If I = 0 Then Break;
    K := Pos('?q?', LowStr(Copy(R, I, 255)));
    E := 0;
    If K > 0 Then
    Begin
      W := Copy(R, I + K + 2, 255);
      E := Pos('?=', W);
    End
    Else
    Begin
      K := Pos('?b?', LowStr(Copy(R, I, 255)));
      If K = 0 Then Break;
      W := Copy(R, I + K + 2, 255);
      E := Pos('?=', W);
      If E = 0 Then Break;
      Enc := Base64Dec(Copy(W, 1, E - 1));
      R := Copy(R, 1, I - 1) + Enc + Copy(W, E + 2, 255);
      Continue;
    End;
    If E = 0 Then Break;
    W := Copy(W, 1, E - 1);
    Enc := ''; V := 1;
    While V <= Length(W) Do
    Begin
      If (W[V] = '=') And (V + 2 <= Length(W)) Then
      Begin
        Enc := Enc + Chr(HexVal(W[V + 1]) * 16 + HexVal(W[V + 2])); V := V + 3;
      End
      Else If W[V] = '_' Then
      Begin
        Enc := Enc + ' '; Inc(V);
      End
      Else
      Begin
        Enc := Enc + W[V]; Inc(V);
      End;
    End;
    W := Copy(R, I + K + 2, 255);
    R := Copy(R, 1, I - 1) + Enc + Copy(W, Pos('?=', W) + 2, 255);
    { espaces entre deux mots encodes }
    If StartsWith(Copy(R, I + Length(Enc), 3), ' =?') Then Delete(R, I + Length(Enc), 1);
  Until False;
  QDec := R;
End;


Function Base64Dec(Const S : String) : String;
Const Al = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
Var R : String; I, V, N, D : LongInt;
Begin
  R := ''; V := 0; N := 0;
  For I := 1 To Length(S) Do
  Begin
    D := Pos(S[I], Al) - 1;
    If D < 0 Then Continue;
    V := (V Shl 6) Or D; N := N + 6;
    If N >= 8 Then
    Begin
      N := N - 8; R := R + Chr((V Shr N) And 255);
    End;
  End;
  Base64Dec := R;
End;

Var
  FpCap : TBuf;

Procedure CapStart;
Begin
  OutFlush;
  CapBuf.N := 0;
  CapOn := True;
End;

Procedure CapStop(Var B : TBuf);
Begin
  OutFlush;
  CapOn := False;
  BufAppend(B, CapBuf, 0, CapBuf.N);
  CapBuf.N := 0;
End;

{ ecrit le courriel du commit H dans B }
Procedure FpMail(Const H : TSha; Var B : TBuf; Num, Total : LongInt; Const Pfx : String; KeepSubj, Signoff : Boolean);
Var C : TCI; M : TBuf; P, Q, E : LongInt; Subj, S, Tag, Who : String; Par : TSha; NonAscii, Col : Boolean;
Begin
  BufInit(M);
  If Not CiRead(H, C, M) Then Die('unable to read commit ' + ShaHex(H));
  { sujet : premier paragraphe }
  P := 0; Subj := '';
  While (P < M.N) And BufLine(M, P, S) Do
  Begin
    If TrimS(S) = '' Then
    Begin
      If Subj <> '' Then Break;
      Continue;
    End;
    If Subj <> '' Then Subj := Subj + ' ';
    Subj := Subj + TrimS(S);
  End;
  While (P < M.N) And (M.P^[P] = 10) Do Inc(P);
  If Signoff Then
  Begin
    Who := WhoAmI(True);
    If BufFind(M, 0, M.N, 'Signed-off-by: ' + Who) < 0 Then
    Begin
      While (M.N > 0) And (M.P^[M.N - 1] = 10) Do Dec(M.N);
      If P >= M.N Then BufStr(M, #10#10) Else BufStr(M, #10#10);
      BufStr(M, 'Signed-off-by: ' + Who + #10);
      If P > M.N Then P := M.N;
    End;
  End;
  NonAscii := NeedsQ(Subj) Or NeedsQ(C.AName);
  For E := P To M.N - 1 Do If M.P^[E] >= 128 Then NonAscii := True;
  BufStr(B, 'From ' + ShaHex(H) + ' Mon Sep 17 00:00:00 2001' + #10);
  BufStr(B, 'From: ' + QEnc(C.AName) + ' <' + C.AMail + '>' + #10);
  BufStr(B, 'Date: ' + FmtDate(C.ATime, C.ATz, 'rfc') + #10);
  If KeepSubj Then Tag := ''
  Else If Total > 1 Then Tag := '[' + Pfx + ' ' + IStr(Num) + '/' + IStr(Total) + '] '
  Else Tag := '[' + Pfx + '] ';
  BufStr(B, 'Subject: ' + Tag + QEnc(Subj) + #10);
  If NonAscii Then
  Begin
    BufStr(B, 'MIME-Version: 1.0' + #10);
    BufStr(B, 'Content-Type: text/plain; charset=UTF-8' + #10);
    BufStr(B, 'Content-Transfer-Encoding: 8bit' + #10);
  End;
  BufStr(B, #10);
  If P < M.N Then
  Begin
    BufAppend(B, M, P, M.N - P);
    If (B.N > 0) And (B.P^[B.N - 1] <> 10) Then BufByte(B, 10);
  End;
  BufStr(B, '---' + #10);
  If C.PN > 0 Then Par := C.Par[0] Else Par := ShaZero;
  DqCommits(Par, H);
  Col := UseColor; UseColor := False;
  CapStart;
  OutStat(False);
  OutSummary;
  OutLn('');
  OutPatch;
  CapStop(B);
  UseColor := Col;
  BufStr(B, '-- ' + #10 + '2.47.0' + #10 + #10);
  BufFree(M);
End;

Procedure CmdFormatPatch;
Var I, K, N, Total, Start, Num, Last, Version : LongInt; A, OutDir, Pfx, Fn, Rev : String; ToStdout, Numbered, NoNum,
    Root, KeepS, Signoff, NumFiles, Quiet1, Cover : Boolean; H, X : TSha; L : TFlat; B : TBuf; C : TCI; M : TBuf;
    Revs : TFlat;
Begin
  NeedRepo;
  OutDir := ''; Pfx := 'PATCH'; ToStdout := False; Numbered := False; NoNum := False; Root := False; KeepS := False;
  Signoff := False; NumFiles := False; Quiet1 := False; Cover := False; Start := 1; Last := -1; Version := 0;
  FlatInit(Revs); FlatInit(L); BufInit(B); BufInit(M);
  RvReset;
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If ((A = '-o') Or (A = '--output-directory')) And (I + 1 < NArg) Then
    Begin
      OutDir := Arg[I + 1]; Inc(I);
    End
    Else If StartsWith(A, '--output-directory=') Then OutDir := Copy(A, 20, 255)
    Else If A = '--stdout' Then ToStdout := True
    Else If (A = '-n') Or (A = '--numbered') Then Numbered := True
    Else If (A = '-N') Or (A = '--no-numbered') Then NoNum := True
    Else If A = '--root' Then Root := True
    Else If (A = '-k') Or (A = '--keep-subject') Then KeepS := True
    Else If (A = '-s') Or (A = '--signoff') Then Signoff := True
    Else If A = '--numbered-files' Then NumFiles := True
    Else If (A = '-q') Or (A = '--quiet') Then Quiet1 := True
    Else If A = '--cover-letter' Then Cover := True
    Else If StartsWith(A, '--subject-prefix=') Then Pfx := Copy(A, 18, 100)
    Else If A = '--rfc' Then Pfx := 'RFC PATCH'
    Else If StartsWith(A, '--start-number=') Then Start := StrToIntDef(Copy(A, 16, 10), 1)
    Else If (A = '--start-number') And (I + 1 < NArg) Then
    Begin
      Start := StrToIntDef(Arg[I + 1], 1); Inc(I);
    End
    Else If StartsWith(A, '--reroll-count=') Then Version := StrToIntDef(Copy(A, 16, 10), 0)
    Else If (A = '-v') And (I + 1 < NArg) Then
    Begin
      Version := StrToIntDef(Arg[I + 1], 0); Inc(I);
    End
    Else If StartsWith(A, '-v') And (Length(A) > 2) And (A[3] >= '0') And (A[3] <= '9') Then Version := StrToIntDef(Copy(A, 3, 10), 0)
    Else If (Length(A) >= 2) And (A[1] = '-') And (A[2] >= '0') And (A[2] <= '9') Then Last := StrToIntDef(Copy(A, 2, 10), 1)
    Else If StartsWith(A, '--max-count=') Then Last := StrToIntDef(Copy(A, 13, 10), 1)
    Else If (A = '--no-stat') Or (A = '-p') Or (A = '--stat') Or StartsWith(A, '--thread') Or (A = '--no-binary') Or
            (A = '--zero-commit') Or StartsWith(A, '--base') Or (A = '--no-signature') Or StartsWith(A, '--signature') Then
    Else If A = '--' Then Break
    Else If (A <> '') And (A[1] = '-') Then
    Begin
      ErrLn('error: unknown option `' + Copy(A, 3, 255) + '''');
      ErrLn('usage: git format-patch [<options>] [<since> | <revision-range>]');
      Quit(129);
    End
    Else K := FlatAdd(Revs, A);
    Inc(I);
  End;
  If Version > 1 Then Pfx := Pfx + ' v' + IStr(Version);
  { revisions }
  If Revs.N = 0 Then
  Begin
    If Last < 0 Then
    Begin
      { git : sans argument, rien }
      Exit;
    End;
    RevOrDie('HEAD', H); ListAdd(RvInc, H);
  End
  Else
    For K := 0 To Revs.N - 1 Do
    Begin
      Rev := Revs.E^[K].Path;
      If (Pos('..', Rev) > 0) Or (Rev[1] = '^') Or (Last >= 0) Or Root Or (Revs.N > 1) Then
      Begin
        If Not RvArg(Rev, False) Then Die('ambiguous argument ''' + Rev + ''': unknown revision or path not in the working tree.');
      End
      Else
      Begin
        { <since> : depuis Rev jusqu'a HEAD }
        If Not RevParse(Rev, X) Or Not ToCommit(X) Then Die('ambiguous argument ''' + Rev + ''': unknown revision or path not in the working tree.');
        ListAdd(RvExc, X);
        RevOrDie('HEAD', H); ListAdd(RvInc, H);
      End;
    End;
  RvMaxPar := 1;
  RvWalk;
  N := RvN;
  If (Last >= 0) And (N > Last) Then N := Last;
  { du plus ancien au plus recent }
  For K := N - 1 DownTo 0 Do
  Begin
    I := FlatAdd(L, ''); L.E^[I].Sha := Nd^[RvOut^[K]].Sha;
  End;
  NdClear(NfSeen Or NfUnint Or NfAdded);
  Total := L.N;
  If NoNum Then Numbered := False Else If Total > 1 Then Numbered := True;
  If OutDir <> '' Then MkDirs(AbsPath(OutDir));
  For K := 0 To L.N - 1 Do
  Begin
    Num := Start + K;
    B.N := 0;
    If Numbered Then FpMail(L.E^[K].Sha, B, Num, Total + Start - 1, Pfx, KeepS, Signoff)
    Else FpMail(L.E^[K].Sha, B, Num, 1, Pfx, KeepS, Signoff);
    If ToStdout Then
    Begin
      OutMem(B, 0, B.N); Continue;
    End;
    M.N := 0;
    If CiRead(L.E^[K].Sha, C, M) Then ;
    If NumFiles Then Fn := IStr(Num)
    Else
    Begin
      Fn := IStr(Num);
      While Length(Fn) < 4 Do Fn := '0' + Fn;
      Fn := Fn + '-' + MailSlug(MsgSubject(M)) + '.patch';
      If Version > 1 Then Fn := 'v' + IStr(Version) + '-' + Fn;
    End;
    If OutDir <> '' Then
    Begin
      A := OutDir;
      For I := 1 To Length(A) Do If A[I] = '\' Then A[I] := '/';
      If Not EndsWith(A, '/') Then A := A + '/';
      Fn := A + Fn;
    End;
    If Not FileSave(AbsPath(Fn), B, 0, B.N) Then Die('could not open ''' + Fn + ''' for writing');
    If Not Quiet1 Then OutLn(Fn);
  End;
  FlatFree(L); BufFree(B); BufFree(M);
End;

{ ==================================================================== }
{ git am                                                                }
{ ==================================================================== }

Function AmDir : String;
Begin
  AmDir := GitPath('rebase-apply');
End;

Function AmFile(N : LongInt) : String;
Var S : String;
Begin
  S := IStr(N);
  While Length(S) < 4 Do S := '0' + S;
  AmFile := AmDir + '\' + S;
End;

{ decoupe une boite aux lettres en messages 0001, 0002... ; rend le nombre }
Function AmSplit(Var B : TBuf; Start : LongInt) : LongInt;
Var P, Q, LS, N : LongInt; S : String; Prev : Boolean; M : TBuf;
Begin
  N := Start - 1;
  P := 0; LS := -1; Prev := True;
  BufInit(M);
  While P < B.N Do
  Begin
    Q := P;
    S := '';
    If BufLine(B, Q, S) Then ;
    If Prev And StartsWith(S, 'From ') And ((LS < 0) Or (Pos(' ', Copy(S, 6, 255)) > 0)) Then
    Begin
      If LS >= 0 Then
      Begin
        Inc(N);
        If Not FileSave(AmFile(N), B, LS, P - LS) Then Die('cannot write ' + AmFile(N));
      End;
      LS := P;
    End
    Else If LS < 0 Then LS := P;
    Prev := TrimS(S) = '';
    P := Q;
  End;
  If (LS >= 0) And (LS < B.N) Then
  Begin
    Inc(N);
    If Not FileSave(AmFile(N), B, LS, B.N - LS) Then Die('cannot write ' + AmFile(N));
  End;
  BufFree(M);
  AmSplit := N - Start + 1;
End;

Var
  AmAuthor, AmMail, AmDate, AmSubj : String;
  AmMsg : TBuf;
  AmPatch0 : LongInt;

{ analyse le message ; AmMsg recoit le message de commit, AmPatch0 = ligne du correctif }
Function AmParse(Var B : TBuf; KeepS : Boolean) : Boolean;
Var K, J, T : LongInt; S, Hd, Cur : String; InHdr : Boolean; Body0 : LongInt;
Begin
  AmParse := False;
  AmAuthor := ''; AmMail := ''; AmDate := ''; AmSubj := '';
  BufInit(AmMsg); AmMsg.N := 0;
  PLBuild(B);
  K := 0;
  If (PLN > 0) And StartsWith(PLine(B, 0), 'From ') And Not StartsWith(PLine(B, 0), 'From: ') Then K := 1;
  Cur := '';
  { en-tetes }
  While K < PLN Do
  Begin
    S := PLine(B, K);
    If S = '' Then
    Begin
      Inc(K); Break;
    End;
    If (S[1] = ' ') Or (S[1] = #9) Then
    Begin
      Cur := Cur + ' ' + TrimS(S);
    End
    Else
    Begin
      If Cur <> '' Then AmHeader(Cur);
      Cur := S;
    End;
    Inc(K);
  End;
  If Cur <> '' Then AmHeader(Cur);
  { en-tetes dans le corps (From:, Subject:, Date:) }
  While (K < PLN) And (StartsWith(PLine(B, K), 'From: ') Or StartsWith(PLine(B, K), 'Subject: ') Or StartsWith(PLine(B, K), 'Date: ')) Do
  Begin
    AmHeader(PLine(B, K)); Inc(K);
    If (K < PLN) And (PLine(B, K) = '') Then Inc(K);
  End;
  If Not KeepS Then
  Begin
    S := AmSubj;
    Repeat
      S := TrimS(S);
      If StartsWith(LowStr(S), 're:') Then S := Copy(S, 4, 255)
      Else If (S <> '') And (S[1] = '[') And (Pos(']', S) > 0) Then S := Copy(S, Pos(']', S) + 1, 255)
      Else Break;
    Until False;
    AmSubj := TrimS(S);
  End;
  BufStr(AmMsg, AmSubj + #10);
  Body0 := K;
  { corps jusqu'a --- ou diff }
  J := K;
  While J < PLN Do
  Begin
    S := PLine(B, J);
    If (S = '---') Or StartsWith(S, '--- ') And (J + 1 < PLN) And StartsWith(PLine(B, J + 1), '+++ ') Or
       StartsWith(S, 'diff --git ') Or StartsWith(S, 'Index: ') Then Break;
    Inc(J);
  End;
  AmPatch0 := J;
  If J > Body0 Then
  Begin
    T := AmMsg.N;
    BufStr(AmMsg, #10);
    BufAppend(AmMsg, B, PL^[Body0], PL^[J] - PL^[Body0]);
    CleanMsg(AmMsg, 'whitespace');
  End;
  { y a-t-il un correctif ? }
  For J := AmPatch0 To PLN - 1 Do
    If StartsWith(PLine(B, J), 'diff --git ') Or StartsWith(PLine(B, J), '@@ ') Then
    Begin
      AmParse := True; Break;
    End;
End;

Procedure AmHeader(Const S : String);
Var K : LongInt; V, Hd : String;
Begin
  K := Pos(':', S);
  If K = 0 Then Exit;
  V := TrimS(Copy(S, K + 1, 255));
  Hd := LowStr(Copy(S, 1, K - 1));
  If Hd = 'from' Then
      Begin
        V := QDec(V);
        K := Pos('<', V);
        If K > 0 Then
        Begin
          AmAuthor := TrimS(Copy(V, 1, K - 1));
          AmMail := Copy(V, K + 1, 255);
          If Pos('>', AmMail) > 0 Then AmMail := Copy(AmMail, 1, Pos('>', AmMail) - 1);
          If (AmAuthor <> '') And (AmAuthor[1] = '"') Then AmAuthor := Copy(AmAuthor, 2, Length(AmAuthor) - 2);
        End
        Else
        Begin
          AmMail := V; AmAuthor := V;
        End;
      End
  Else If Hd = 'date' Then AmDate := V
  Else If Hd = 'subject' Then AmSubj := QDec(V);
End;

Procedure AmCleanup;
Var L : TFlat; I : LongInt;
Begin
  RemoveTree(AmDir);
End;

Procedure AmHints(Const Subj : String; N : LongInt);
Var S : String;
Begin
  S := IStr(N);
  While Length(S) < 4 Do S := '0' + S;
  ErrLn('Patch failed at ' + S + ' ' + Subj);
  ErrLn('hint: Use ''git am --show-current-patch=diff'' to see the failed patch');
  ErrLn('hint: When you have resolved this problem, run "git am --continue".');
  ErrLn('hint: If you prefer to skip this patch, run "git am --skip" instead.');
  ErrLn('hint: To restore the original branch and stop patching, run "git am --abort".');
  ErrLn('hint: Disable this message with "git config set advice.mergeConflict false"');
End;

{ commit de l'index avec l'auteur du courriel }
Procedure AmCommit;
Var T, H, Old : TSha; AId, Tz, Msg : String; Tm : LongInt; HadHead : Boolean;
Begin
  If Not IdxWriteTree(T) Then Die('unable to write tree');
  HadHead := RefRead('HEAD', Old);
  If HadHead Then
  Begin
    CommitPN := 1; CommitPar[0] := Old;
  End
  Else CommitPN := 0;
  If (AmDate <> '') And ParseDate(AmDate, Tm, Tz) Then AId := AmAuthor + ' <' + AmMail + '> ' + IStr(Tm) + ' ' + Tz
  Else AId := AmAuthor + ' <' + AmMail + '> ' + IdentDate('GIT_AUTHOR_DATE');
  If FileExist(AmDir + '\ignore-date') Then AId := AmAuthor + ' <' + AmMail + '> ' + IdentDate('');
  If Not MakeCommit(T, AId, CommitterIdent, AmMsg, H) Then Die('unable to write commit');
  If Not UpdateRef('HEAD', H, 'am: ' + AmSubj) Then Die('unable to update HEAD');
End;

{ applique les messages a partir de next ; rend le code de sortie }
Function AmRun(Resume : Boolean) : LongInt;
Var Nx, Lst, K : LongInt; B : TBuf; KeepS, Signoff, Q3 : Boolean; S : String; T : TSha;
Begin
  AmRun := 0;
  BufInit(B);
  Nx := StrToIntDef(FileFirst(AmDir + '\next'), 1);
  Lst := StrToIntDef(FileFirst(AmDir + '\last'), 0);
  KeepS := FileExist(AmDir + '\keep');
  Signoff := FileExist(AmDir + '\sign');
  While Nx <= Lst Do
  Begin
    B.N := 0;
    If Not FileLoad(AmFile(Nx), B) Then
    Begin
      Inc(Nx); Continue;
    End;
    If Not AmParse(B, KeepS) Then
    Begin
      If AmMsg.N > 0 Then
      Begin
        ErrLn('Patch is empty.');
        AmHints(AmSubj, Nx);
        If FileSaveStr(AmDir + '\next', IStr(Nx) + #10) Then ;
        AmRun := 128; Exit;
      End;
      Inc(Nx); Continue;
    End;
    If Signoff Then
    Begin
      S := 'Signed-off-by: ' + WhoAmI(True);
      If BufFind(AmMsg, 0, AmMsg.N, S) < 0 Then
      Begin
        If AmMsg.N > 0 Then
          If (Pos(#10, BufStrAt(AmMsg, 0, AmMsg.N)) = AmMsg.N) Then BufStr(AmMsg, #10) Else BufStr(AmMsg, #10);
        BufStr(AmMsg, S + #10);
      End;
    End;
    If FileSave(AmDir + '\final-commit', AmMsg, 0, AmMsg.N) Then ;
    If FileSaveStr(AmDir + '\author-script', 'GIT_AUTHOR_NAME=''' + AmAuthor + '''' + #10 +
      'GIT_AUTHOR_EMAIL=''' + AmMail + '''' + #10 + 'GIT_AUTHOR_DATE=''' + AmDate + '''' + #10) Then ;
    If FileSave(AmDir + '\patch', B, PL^[AmPatch0], B.N - PL^[AmPatch0]) Then ;
    If FileSaveStr(AmDir + '\next', IStr(Nx) + #10) Then ;
    OutLn('Applying: ' + U(AmSubj));
    OutFlush;
    ApStrip := 1; ApReverse := False; ApVerbose := False;
    If Not ApplyPatch(B, AmPatch0, PLN, 1, False) Then
    Begin
      AmHints(AmSubj, Nx);
      AmRun := 128; Exit;
    End;
    AmCommit;
    Inc(Nx);
    If FileSaveStr(AmDir + '\next', IStr(Nx) + #10) Then ;
  End;
  AmCleanup;
  BufFree(B);
End;

{ relit le message courant (pour --continue) }
Function AmLoadCurrent : Boolean;
Var B : TBuf; Nx : LongInt;
Begin
  BufInit(B);
  Nx := StrToIntDef(FileFirst(AmDir + '\next'), 1);
  AmLoadCurrent := False;
  If Not FileLoad(AmFile(Nx), B) Then Exit;
  If AmParse(B, FileExist(AmDir + '\keep')) Then ;
  AmMsg.N := 0;
  If FileLoad(AmDir + '\final-commit', AmMsg) Then ;
  AmLoadCurrent := True;
  BufFree(B);
End;

Procedure CmdAm;
Var I, K, N : LongInt; A, Op : String; Files : TFlat; B : TBuf; KeepS, Signoff, Quiet1, IgnDate : Boolean; H, T, X : TSha;
    Fl : TFlat;
Begin
  NeedWork;
  Op := ''; KeepS := False; Signoff := False; Quiet1 := False; IgnDate := False;
  FlatInit(Files); BufInit(B);
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If (A = '--continue') Or (A = '-r') Or (A = '--resolved') Then Op := 'continue'
    Else If A = '--skip' Then Op := 'skip'
    Else If A = '--abort' Then Op := 'abort'
    Else If A = '--quit' Then Op := 'quit'
    Else If StartsWith(A, '--show-current-patch') Then Op := 'show'
    Else If (A = '-k') Or (A = '--keep') Then KeepS := True
    Else If (A = '-s') Or (A = '--signoff') Then Signoff := True
    Else If (A = '-q') Or (A = '--quiet') Then Quiet1 := True
    Else If A = '--ignore-date' Then IgnDate := True
    Else If (A = '-3') Or (A = '--3way') Or StartsWith(A, '--whitespace') Or (A = '--committer-date-is-author-date') Or
            (A = '--no-3way') Or (A = '-m') Or (A = '--message-id') Or (A = '--scissors') Or (A = '--no-scissors') Or
            (A = '-u') Or (A = '--utf8') Then
    Else If (A <> '') And (A[1] = '-') Then
    Begin
      ErrLn('error: unknown option `' + Copy(A, 3, 255) + '''');
      ErrLn('usage: git am [<options>] [(<mbox> | <Maildir>)...]');
      Quit(129);
    End
    Else K := FlatAdd(Files, A);
  End;
  If Op = '' Then
  Begin
    If DirExist(AmDir) Then
    Begin
      ErrLn('fatal: previous rebase directory .git/rebase-apply still exists but mbox given.');
      Quit(128);
    End;
    { index propre ? }
    IdxLoad;
    StatusCompute(0);
    If StStaged.N > 0 Then
    Begin
      A := '';
      For K := 0 To StStaged.N - 1 Do
      Begin
        If A <> '' Then A := A + ' ';
        A := A + StStaged.E^[K].Path;
      End;
      Die('Dirty index: cannot apply patches (dirty: ' + A + ')');
    End;
    MkDirs(AmDir);
    N := 0;
    If Files.N = 0 Then
    Begin
      ReadStdin(B);
      N := AmSplit(B, 1);
    End
    Else
      For K := 0 To Files.N - 1 Do
      Begin
        B.N := 0;
        If Not FileLoad(AbsPath(Files.E^[K].Path), B) Then
        Begin
          AmCleanup;
          Die('could not open ''' + Files.E^[K].Path + ''' for reading: No such file or directory');
        End;
        N := N + AmSplit(B, N + 1);
      End;
    If FileSaveStr(AmDir + '\last', IStr(N) + #10) Then ;
    If FileSaveStr(AmDir + '\next', '1' + #10) Then ;
    If FileSaveStr(AmDir + '\applying', '') Then ;
    If KeepS Then If FileSaveStr(AmDir + '\keep', 't') Then ;
    If Signoff Then If FileSaveStr(AmDir + '\sign', 't') Then ;
    If IgnDate Then If FileSaveStr(AmDir + '\ignore-date', 't') Then ;
    If RefRead('HEAD', H) Then
    Begin
      If UpdateRef('ORIG_HEAD', H, '') Then ;
      If FileSaveStr(AmDir + '\abort-safety', ShaHex(H) + #10) Then ;
    End;
    Quit(AmRun(False));
  End;
  If Not DirExist(AmDir) Then
  Begin
    ErrLn('fatal: Resolve operation not in progress, we are not resuming.');
    Quit(128);
  End;
  If Op = 'show' Then
  Begin
    B.N := 0;
    If FileLoad(AmDir + '\patch', B) Then OutMem(B, 0, B.N);
    Exit;
  End;
  If Op = 'quit' Then
  Begin
    AmCleanup; Exit;
  End;
  If Op = 'abort' Then
  Begin
    If RefRead('ORIG_HEAD', H) Then
    Begin
      FlatInit(Fl);
      If CheckoutCommit(H, True, 'reset') Then ;
      If HeadRef <> '' Then
      Begin
        If UpdateRef(HeadRef, H, 'am --abort') Then ;
      End
      Else DetachHead(H, 'am --abort');
    End;
    AmCleanup;
    Exit;
  End;
  If Op = 'skip' Then
  Begin
    If RefRead('HEAD', H) Then If CheckoutCommit(H, True, 'reset') Then ;
    K := StrToIntDef(FileFirst(AmDir + '\next'), 1);
    If FileSaveStr(AmDir + '\next', IStr(K + 1) + #10) Then ;
    Quit(AmRun(True));
  End;
  { continue }
  If Not AmLoadCurrent Then Die('cannot resume: ' + AmDir + ' is broken');
  IdxLoad;
  If IdxAnyConflict Then
  Begin
    ErrLn('You still have unmerged paths in your index.');
    ErrLn('You should ''git add'' each file with resolved conflicts to mark them as such.');
    ErrLn('You might run `git rm` on a file to accept "deleted by them" for it.');
    Quit(128);
  End;
  StatusCompute(0);
  If StStaged.N = 0 Then
  Begin
    OutLn('Applying: ' + U(AmSubj));
    OutLn('No changes - did you forget to use ''git add''?');
    OutLn('If there is nothing left to stage, chances are that something else');
    OutLn('already introduced the same changes; you might want to skip this patch.');
    AmHints(AmSubj, StrToIntDef(FileFirst(AmDir + '\next'), 1));
    Quit(128);
  End;
  OutLn('Applying: ' + U(AmSubj));
  AmCommit;
  K := StrToIntDef(FileFirst(AmDir + '\next'), 1);
  If FileSaveStr(AmDir + '\next', IStr(K + 1) + #10) Then ;
  Quit(AmRun(True));
End;

{ ==================================================================== }
{ Commandes de plomberie : rev-parse, cat-file, ls-files, ls-tree...    }
{ ==================================================================== }

Type
  TStrArr = Array[0..$FFFF] Of String;

Function PsPrefixOf(Const Nm : String) : Boolean; Forward;
Function FerDate(T : LongInt; Const Tz, Md : String) : String; Forward;
Function TrackShort(Const Br : String) : String; Forward;
Function ColorCode(Const S : String) : String; Forward;
Procedure StripComment(Var B : TBuf); Forward;

Function ModeOct6(M : LongInt) : String;
Begin
  ModeOct6 := OctN(M, 6);
End;

Function TypeOfMode(M : LongInt) : String;
Begin
  If M = $4000 Then TypeOfMode := 'tree'
  Else If M = $E000 Then TypeOfMode := 'commit'
  Else TypeOfMode := 'blob';
End;

Function GitDirShow(Abs1 : Boolean) : String;
Var R : String; I : LongInt;
Begin
  R := GitDir;
  If Not Abs1 And (WorkDir <> '') And (UpStr(GitDir) = UpStr(WorkDir + '\.git')) And (Prefix = '') Then R := '.git';
  For I := 1 To Length(R) Do If R[I] = '\' Then R[I] := '/';
  GitDirShow := R;
End;

Procedure CmdRevParse;
Var I, K, Ab : LongInt; A, Full, S : String; H, X : TSha; Verify, Q, Short1, AbbrevRef, SymFull, NoMore : Boolean;
Begin
  Verify := False; Q := False; Short1 := False; AbbrevRef := False; SymFull := False; NoMore := False;
  Ab := AbbrevLen;
  K := 0;
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If NoMore Then
    Begin
      OutLn(A); Continue;
    End;
    If A = '--' Then
    Begin
      NoMore := True; If Not Verify Then OutLn('--'); Continue;
    End;
    If A = '--verify' Then Verify := True
    Else If (A = '-q') Or (A = '--quiet') Then Q := True
    Else If A = '--short' Then Short1 := True
    Else If StartsWith(A, '--short=') Then
    Begin
      Short1 := True; Ab := StrToIntDef(Copy(A, 9, 5), AbbrevLen);
    End
    Else If StartsWith(A, '--abbrev-ref') Then AbbrevRef := True
    Else If A = '--symbolic-full-name' Then SymFull := True
    Else If (A = '--symbolic') Or (A = '--sq') Or (A = '--no-flags') Or (A = '--revs-only') Then
    Else If A = '--show-toplevel' Then
    Begin
      If WorkDir = '' Then Die('this operation must be run in a work tree');
      OutLn(SlashPath(WorkDir));
    End
    Else If A = '--git-dir' Then
    Begin
      NeedRepo; OutLn(GitDirShow(False));
    End
    Else If A = '--absolute-git-dir' Then
    Begin
      NeedRepo; OutLn(GitDirShow(True));
    End
    Else If A = '--git-common-dir' Then
    Begin
      NeedRepo;
      If ComDir = GitDir Then OutLn(GitDirShow(False)) Else OutLn(SlashPath(ComDir));
    End
    Else If A = '--is-inside-work-tree' Then
    Begin
      If HaveRepo And (WorkDir <> '') And Not IsBare Then OutLn('true') Else OutLn('false');
    End
    Else If A = '--is-bare-repository' Then
    Begin
      If IsBare Then OutLn('true') Else OutLn('false');
    End
    Else If A = '--is-inside-git-dir' Then
    Begin
      If HaveRepo And (UpStr(Copy(CwdAbs, 1, Length(GitDir))) = UpStr(GitDir)) Then OutLn('true') Else OutLn('false');
    End
    Else If A = '--is-shallow-repository' Then
    Begin
      If FileExist(GitPath('shallow')) Then OutLn('true') Else OutLn('false');
    End
    Else If A = '--show-prefix' Then OutLn(Prefix)
    Else If A = '--show-cdup' Then
    Begin
      S := '';
      For K := 1 To Length(Prefix) Do If Prefix[K] = '/' Then S := S + '../';
      OutLn(S);
    End
    Else If A = '--show-object-format' Then OutLn('sha1')
    Else If A = '--local-env-vars' Then
    Begin
      OutLn('GIT_DIR'); OutLn('GIT_WORK_TREE'); OutLn('GIT_OBJECT_DIRECTORY'); OutLn('GIT_INDEX_FILE');
    End
    Else If (A = '--all') Or (A = '--branches') Or (A = '--tags') Or (A = '--remotes') Then
    Begin
      NeedRepo;
      If A = '--all' Then RefsList(RefsT, 'refs/')
      Else If A = '--branches' Then RefsList(RefsT, 'refs/heads/')
      Else If A = '--tags' Then RefsList(RefsT, 'refs/tags/')
      Else RefsList(RefsT, 'refs/remotes/');
      For K := 0 To RefsT.N - 1 Do OutLn(ShaHex(RefsT.Sha[K]));
    End
    Else If (A <> '') And (A[1] = '-') And Not Verify Then OutLn(A)
    Else
    Begin
      NeedRepo;
      Inc(K);
      If Not RevParse(A, H) Then
      Begin
        If Verify Then
        Begin
          If Q Then Quit(1);
          Die('Needed a single revision');
        End;
        If PathExistsArg(A) Then
        Begin
          OutLn(A); Continue;
        End;
        ErrLn(A);
        Die('ambiguous argument ''' + A + ''': unknown revision or path not in the working tree.' + #10 +
          'Use ''--'' to separate paths from revisions, like this:' + #10 + '''git <command> [<revision>...] -- [<file>...]''');
      End;
      If AbbrevRef Or SymFull Then
      Begin
        Full := '';
        If A = 'HEAD' Then
        Begin
          If HeadRef <> '' Then Full := HeadRef Else Full := 'HEAD';
        End
        Else If StartsWith(A, '@{u') Or EndsWith(A, '@{upstream}') Or EndsWith(A, '@{u}') Then
        Begin
          S := A;
          If StartsWith(S, '@') Then S := HeadBranch + S;
          S := Copy(S, 1, Pos('@{', S) - 1);
          Full := UpstreamOf(S);
          If Full = '' Then Die('no upstream configured for branch ''' + S + '''');
        End
        Else If Not DwimRef(A, Full, X) Then Full := '';
        If AbbrevRef Then
        Begin
          If Full = 'HEAD' Then OutLn('HEAD') Else If Full <> '' Then OutLn(ShortRef(Full)) Else OutLn(A);
        End
        Else If Full <> '' Then OutLn(Full);
      End
      Else If Short1 Then OutLn(Copy(ShaHex(H), 1, Ab))
      Else OutLn(ShaHex(H));
    End;
  End;
  If Verify And (K = 0) Then
  Begin
    If Q Then Quit(1);
    Die('Needed a single revision');
  End;
End;

Procedure CmdRevList;
Var I, K, N : LongInt; A : String; Count, Parents, AnyRev : Boolean; C : TCI; M : TBuf; H : TSha;
Begin
  NeedRepo;
  RvReset;
  Count := False; Parents := False; AnyRev := False;
  BufInit(M);
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If A = '--count' Then Count := True
    Else If A = '--parents' Then Parents := True
    Else If A = '--all' Then
    Begin
      RvAllRefs('refs/'); AnyRev := True;
    End
    Else If A = '--branches' Then
    Begin
      RvAllRefs('refs/heads/'); AnyRev := True;
    End
    Else If A = '--tags' Then
    Begin
      RvAllRefs('refs/tags/'); AnyRev := True;
    End
    Else If A = '--not' Then
    Else If A = '--' Then
    Begin
      Inc(I);
      While I < NArg Do
      Begin
        PsAdd(Arg[I]); Inc(I);
      End;
      RvPaths := True;
      Break;
    End
    Else If RvOption(I) Then
    Else If (A <> '') And (A[1] = '-') Then
    Else If RvArg(A, False) Then AnyRev := True
    Else Die('bad revision ''' + A + '''');
    Inc(I);
  End;
  If Not AnyRev Then
  Begin
    ErrLn('usage: git rev-list [<options>] <commit>... [--] [<path>...]');
    Quit(129);
  End;
  RvWalk;
  If Count Then
  Begin
    OutLn(IStr(RvN)); Exit;
  End;
  For K := 0 To RvN - 1 Do
  Begin
    H := Nd^[RvOut^[K]].Sha;
    If Parents Then
    Begin
      A := ShaHex(H);
      M.N := 0;
      If CiRead(H, C, M) Then
        For N := 0 To C.PN - 1 Do A := A + ' ' + ShaHex(C.Par[N]);
      OutLn(A);
    End
    Else OutLn(ShaHex(H));
  End;
  BufFree(M);
End;

{ contenu d'un arbre pour cat-file -p }
Procedure PrintTree(Var D : TBuf; NameOnly : Boolean);
Var P, Q, Md : LongInt; MdS, Nm : String; S : TSha;
Begin
  P := 0;
  While P < D.N Do
  Begin
    Q := P;
    While (Q < D.N) And (D.P^[Q] <> 32) Do Inc(Q);
    MdS := BufStrAt(D, P, Q - P);
    P := Q + 1;
    While (Q < D.N) And (D.P^[Q] <> 0) Do Inc(Q);
    Nm := BufStrAt(D, P, Q - P);
    ShaFrom(D, Q + 1, S);
    P := Q + 21;
    Md := OctParse(MdS);
    If NameOnly Then OutLn(Nm)
    Else OutLn(ModeOct6(Md) + ' ' + TypeOfMode(Md And $F000) + ' ' + ShaHex(S) + #9 + U(QPath(Nm)));
  End;
End;

Procedure CatBatch(Check : Boolean);
Var B, D : TBuf; P, T : LongInt; S : String; H : TSha;
Begin
  BufInit(B); BufInit(D);
  ReadStdin(B);
  P := 0;
  While BufLine(B, P, S) Do
  Begin
    S := TrimS(S);
    If S = '' Then Continue;
    If Not RevParse(S, H) Or Not ReadObject(H, T, D) Then
    Begin
      OutLn(S + ' missing'); Continue;
    End;
    OutLn(ShaHex(H) + ' ' + TypeName(T) + ' ' + IStr(D.N));
    If Not Check Then
    Begin
      OutMem(D, 0, D.N); OutLn('');
    End;
  End;
  BufFree(B); BufFree(D);
End;

Procedure CmdCatFile;
Var Op, A, Obj, Ty : String; I, T, Sz : LongInt; H : TSha; D : TBuf;
Begin
  NeedRepo;
  Op := ''; Obj := ''; Ty := '';
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If (A = '-t') Or (A = '-s') Or (A = '-p') Or (A = '-e') Then Op := A
    Else If A = '--batch' Then
    Begin
      CatBatch(False); Exit;
    End
    Else If A = '--batch-check' Then
    Begin
      CatBatch(True); Exit;
    End
    Else If (A = '--textconv') Or (A = '--filters') Or (A = '--allow-unknown-type') Then
    Else If (A <> '') And (A[1] = '-') Then Die('unknown switch `' + Copy(A, 2, 255) + '''')
    Else If (Op = '') And (Ty = '') And (I < NArg - 1) Then Ty := A
    Else Obj := A;
  End;
  If Obj = '' Then
  Begin
    ErrLn('usage: git cat-file <type> <object>');
    ErrLn('   or: git cat-file (-e | -p) <object>');
    ErrLn('   or: git cat-file (-t | -s) [--allow-unknown-type] <object>');
    Quit(129);
  End;
  If Not RevParse(Obj, H) Then
  Begin
    If Op = '-e' Then Quit(1);
    Die('Not a valid object name ' + Obj);
  End;
  BufInit(D);
  If Not ReadObject(H, T, D) Then
  Begin
    If Op = '-e' Then Quit(1);
    Die('git cat-file ' + Obj + ': bad file');
  End;
  If Op = '-e' Then Exit;
  If Op = '-t' Then OutLn(TypeName(T))
  Else If Op = '-s' Then OutLn(IStr(D.N))
  Else If Op = '-p' Then
  Begin
    If T = OtTree Then PrintTree(D, False) Else OutMem(D, 0, D.N);
  End
  Else
  Begin
    { type explicite : pele si besoin }
    If TypeOfName(Ty) <> T Then
    Begin
      If (Ty = 'commit') And ToCommit(H) And ReadObject(H, T, D) Then
      Else If (Ty = 'tree') And ToTree(H) And ReadObject(H, T, D) Then
      Else Die('git cat-file ' + Obj + ': bad file');
    End;
    OutMem(D, 0, D.N);
  End;
  BufFree(D);
End;

Procedure CmdHashObject;
Var I, T : LongInt; A, Ty : String; W, Stdin1 : Boolean; H : TSha; B : TBuf; Files : TFlat;
Begin
  Ty := 'blob'; W := False; Stdin1 := False;
  FlatInit(Files); BufInit(B);
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If A = '-w' Then W := True
    Else If A = '--stdin' Then Stdin1 := True
    Else If (A = '-t') And (I + 1 < NArg) Then
    Begin
      Ty := Arg[I + 1]; Inc(I);
    End
    Else If (A = '--no-filters') Or (A = '--literally') Or StartsWith(A, '--path') Then
    Else T := FlatAdd(Files, A);
    Inc(I);
  End;
  If W Then NeedRepo;
  T := TypeOfName(Ty);
  If T <= 0 Then Die('invalid object type "' + Ty + '"');
  If Stdin1 Then
  Begin
    ReadStdin(B);
    If W Then
    Begin
      If Not WriteObject(T, B, H) Then Die('unable to write object');
    End
    Else ObjHash(T, B, 0, B.N, H);
    OutLn(ShaHex(H));
  End;
  For I := 0 To Files.N - 1 Do
  Begin
    B.N := 0;
    If Not FileLoad(AbsPath(Files.E^[I].Path), B) Then Die('could not open ''' + Files.E^[I].Path + ''' for reading: No such file or directory');
    If W Then
    Begin
      If Not WriteObject(T, B, H) Then Die('unable to write object');
    End
    Else ObjHash(T, B, 0, B.N, H);
    OutLn(ShaHex(H));
  End;
  BufFree(B);
End;

Procedure CmdLsFiles;
Var I, K : LongInt; A, Eol, Tag : String; Stage, Del, Modif, Others, Ign, Unm, Cached, Z, ShowTag, ExclStd, Full, Any : Boolean;
Begin
  NeedWork;
  Stage := False; Del := False; Modif := False; Others := False; Ign := False; Unm := False; Cached := False;
  Z := False; ShowTag := False; ExclStd := False; Full := False;
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If (A = '-s') Or (A = '--stage') Then Stage := True
    Else If (A = '-d') Or (A = '--deleted') Then Del := True
    Else If (A = '-m') Or (A = '--modified') Then Modif := True
    Else If (A = '-o') Or (A = '--others') Then Others := True
    Else If (A = '-i') Or (A = '--ignored') Then Ign := True
    Else If (A = '-u') Or (A = '--unmerged') Then
    Begin
      Unm := True; Stage := True;
    End
    Else If (A = '-c') Or (A = '--cached') Then Cached := True
    Else If A = '-z' Then Z := True
    Else If A = '-t' Then ShowTag := True
    Else If A = '--exclude-standard' Then ExclStd := True
    Else If A = '--full-name' Then Full := True
    Else If (A = '--directory') Or (A = '--no-empty-directory') Or (A = '-v') Or (A = '-k') Or StartsWith(A, '--exclude') Or (A = '-x') Then
    Else If A = '--' Then
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 3, 255) + '''')
    Else PsAdd(A);
  End;
  If Z Then Eol := #0 Else Eol := '';
  If Not (Del Or Modif Or Others Or Ign Or Unm) Then Cached := True;
  IdxLoad;
  If Cached Or Unm Or Del Or Modif Then
    For K := 0 To Idx.N - 1 Do
    Begin
      If Not PsMatch(Idx.E^[K].Path) Then Continue;
      If Unm And (Idx.E^[K].Flag = 0) Then Continue;
      If Full Then A := Idx.E^[K].Path Else A := RelShow(Idx.E^[K].Path);
      Any := Cached Or Unm;
      Tag := 'H';
      If Idx.E^[K].Flag > 0 Then Tag := 'M';
      If Any Then
      Begin
        If ShowTag Then OutS(Tag + ' ');
        If Stage Then OutS(ModeOct6(Idx.E^[K].Mode) + ' ' + ShaHex(Idx.E^[K].Sha) + ' ' + IStr(Idx.E^[K].Flag) + #9);
        If Z Then
        Begin
          OutS(U(A)); OutCh(#0);
        End
        Else OutLn(U(QPath(A)));
      End;
      If (Del Or Modif) And (Idx.E^[K].Flag = 0) And (Idx.E^[K].Mode <> $E000) Then
      Begin
        If Not WorkExists(Idx.E^[K].Path) Then
        Begin
          If Del Then
          Begin
            If ShowTag Then OutS('R ');
            OutLn(U(QPath(A)));
          End;
          If Modif Then
          Begin
            If ShowTag Then OutS('C ');
            OutLn(U(QPath(A)));
          End;
        End
        Else If Modif And WorkDirty(Idx.E^[K].Path) Then
        Begin
          If ShowTag Then OutS('C ');
          OutLn(U(QPath(A)));
        End;
      End;
    End;
  If Others Or Ign Then
  Begin
    ScanIgnored := Ign;
    ScanWork;
    For K := 0 To WorkL.N - 1 Do
    Begin
      If WorkL.E^[K].Flag = 0 Then Continue;
      If Ign And (WorkL.E^[K].Flag <> 2) Then Continue;
      If Not Ign And (WorkL.E^[K].Flag <> 1) Then Continue;
      If Not PsMatch(WorkL.E^[K].Path) Then Continue;
      If ShowTag Then OutS('? ');
      If Full Then A := WorkL.E^[K].Path Else A := RelShow(WorkL.E^[K].Path);
      OutLn(U(QPath(A)));
    End;
  End;
End;

Procedure LsTreeRec(Const T : TSha; Const Pfx : String; Rec, ShowT, DirsOnly, Long, NameOnly : Boolean; Ab : LongInt);
Var D, B : TBuf; P, Q, Md, Ty : LongInt; MdS, Nm, Line, SzS : String; S : TSha; IsT : Boolean;
Begin
  BufInit(D); BufInit(B);
  If Not ReadObject(T, Ty, D) Or (Ty <> OtTree) Then
  Begin
    BufFree(D); Exit;
  End;
  P := 0;
  While P < D.N Do
  Begin
    Q := P;
    While (Q < D.N) And (D.P^[Q] <> 32) Do Inc(Q);
    MdS := BufStrAt(D, P, Q - P);
    P := Q + 1;
    While (Q < D.N) And (D.P^[Q] <> 0) Do Inc(Q);
    Nm := Pfx + BufStrAt(D, P, Q - P);
    ShaFrom(D, Q + 1, S);
    P := Q + 21;
    Md := OctParse(MdS);
    IsT := (Md And $F000) = $4000;
    If Not PsMatch(Nm) And Not (IsT And PsPrefixOf(Nm)) Then Continue;
    If IsT And Rec And Not (PsN > 0) Then
    Begin
      If ShowT Then
      Begin
        If NameOnly Then OutLn(U(QPath(RelShow(Nm))))
        Else OutLn(ModeOct6(Md) + ' tree ' + Copy(ShaHex(S), 1, Ab) + #9 + U(QPath(RelShow(Nm))));
      End;
      LsTreeRec(S, Nm + '/', Rec, ShowT, DirsOnly, Long, NameOnly, Ab);
      Continue;
    End;
    If IsT And Rec And PsPrefixOf(Nm) And Not PsMatch(Nm) Then
    Begin
      LsTreeRec(S, Nm + '/', Rec, ShowT, DirsOnly, Long, NameOnly, Ab);
      Continue;
    End;
    If DirsOnly And Not IsT Then Continue;
    If NameOnly Then
    Begin
      OutLn(U(QPath(RelShow(Nm)))); Continue;
    End;
    Line := ModeOct6(Md) + ' ' + TypeOfMode(Md And $F000) + ' ' + Copy(ShaHex(S), 1, Ab);
    If Long Then
    Begin
      If IsT Or (Md = $E000) Then SzS := '-'
      Else
      Begin
        B.N := 0;
        If BlobLoad(S, B) Then SzS := IStr(B.N) Else SzS := '?';
      End;
      Line := Line + ' ' + PadL(SzS, 7);
    End;
    OutLn(Line + #9 + U(QPath(RelShow(Nm))));
  End;
  BufFree(D); BufFree(B);
End;

{ un motif de chemin commence par Nm/ (descendre dans le dossier) }
Function PsPrefixOf(Const Nm : String) : Boolean;
Var I : LongInt;
Begin
  PsPrefixOf := False;
  For I := 0 To PsN - 1 Do
    If StartsWith(PSp[I], Nm + '/') Then PsPrefixOf := True;
End;

Procedure CmdLsTree;
Var I, Ab : LongInt; A, Tr : String; Rec, ShowT, DirsOnly, Long, NameOnly : Boolean; H : TSha;
Begin
  NeedRepo;
  Rec := False; ShowT := False; DirsOnly := False; Long := False; NameOnly := False; Tr := ''; Ab := 40;
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If A = '-r' Then Rec := True
    Else If A = '-t' Then ShowT := True
    Else If A = '-d' Then DirsOnly := True
    Else If (A = '-l') Or (A = '--long') Then Long := True
    Else If (A = '--name-only') Or (A = '--name-status') Then NameOnly := True
    Else If A = '--abbrev' Then Ab := AbbrevLen
    Else If StartsWith(A, '--abbrev=') Then Ab := StrToIntDef(Copy(A, 10, 5), AbbrevLen)
    Else If (A = '--full-name') Or (A = '--full-tree') Or (A = '-z') Then
    Else If (A <> '') And (A[1] = '-') Then Die('unknown switch `' + Copy(A, 2, 255) + '''')
    Else If Tr = '' Then Tr := A
    Else PsAdd(A);
  End;
  If Tr = '' Then
  Begin
    ErrLn('usage: git ls-tree [<options>] <tree-ish> [<path>...]'); Quit(129);
  End;
  If Not RevParse(Tr, H) Or Not ToTree(H) Then Die('Not a valid object name ' + Tr);
  If (PsN > 0) And Not Rec Then Rec := True;
  LsTreeRec(H, '', Rec, ShowT Or (Rec And DirsOnly), DirsOnly, Long, NameOnly, Ab);
End;

Procedure CmdUpdateRef;
Var I, K : LongInt; A, Msg, Ref, NewS, OldS : String; Del, NoDeref : Boolean; H, O, Cur : TSha; Args : TFlat;
Begin
  NeedRepo;
  Msg := ''; Del := False; NoDeref := False;
  FlatInit(Args);
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-m') And (I + 1 < NArg) Then
    Begin
      Msg := Arg[I + 1]; Inc(I);
    End
    Else If A = '-d' Then Del := True
    Else If A = '--no-deref' Then NoDeref := True
    Else If (A = '--create-reflog') Or (A = '-z') Then
    Else If A = '--stdin' Then Die('Zero Git: update-ref --stdin is not supported')
    Else K := FlatAdd(Args, A);
    Inc(I);
  End;
  If Args.N < 1 Then
  Begin
    ErrLn('usage: git update-ref [<options>] -d <refname> [<old-oid>]');
    ErrLn('   or: git update-ref [<options>]    <refname> <new-oid> [<old-oid>]');
    Quit(129);
  End;
  Ref := Args.E^[0].Path;
  If (Ref = 'HEAD') And Not NoDeref And (HeadRef <> '') Then Ref := HeadRef;
  If Del Then
  Begin
    If Args.N > 1 Then
    Begin
      If Not RevParse(Args.E^[1].Path, O) Or Not RefRead(Ref, Cur) Or Not ShaEq(O, Cur) Then
        Die('cannot lock ref ''' + Ref + ''': is at ' + ShaHex(Cur) + ' but expected ' + Args.E^[1].Path);
    End;
    DeleteRef(Ref);
    Exit;
  End;
  If Args.N < 2 Then Die('update-ref: missing <new-oid>');
  If Not RevParse(Args.E^[1].Path, H) Then Die(Args.E^[1].Path + ': not a valid SHA1');
  If Args.N > 2 Then
  Begin
    If Not RevParse(Args.E^[2].Path, O) Then O := ShaZero;
    If Not RefRead(Ref, Cur) Then Cur := ShaZero;
    If Not ShaEq(O, Cur) Then
      Die('cannot lock ref ''' + Ref + ''': is at ' + ShaHex(Cur) + ' but expected ' + ShaHex(O));
  End;
  If Not UpdateRef(Ref, H, Msg) Then Die('cannot update ref ''' + Ref + '''');
End;

Procedure CmdSymbolicRef;
Var I, K : LongInt; A, Msg, Nm, S : String; Q, Short1, Del : Boolean; Args : TFlat;
Begin
  NeedRepo;
  Q := False; Short1 := False; Del := False; Msg := '';
  FlatInit(Args);
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-q') Or (A = '--quiet') Then Q := True
    Else If A = '--short' Then Short1 := True
    Else If (A = '-d') Or (A = '--delete') Then Del := True
    Else If (A = '-m') And (I + 1 < NArg) Then
    Begin
      Msg := Arg[I + 1]; Inc(I);
    End
    Else If (A = '--no-recurse') Or (A = '--recurse') Then
    Else K := FlatAdd(Args, A);
    Inc(I);
  End;
  If Args.N = 0 Then
  Begin
    ErrLn('usage: git symbolic-ref [-m <reason>] <name> <ref>');
    ErrLn('   or: git symbolic-ref [-q] [--short] [--no-recurse] <name>');
    ErrLn('   or: git symbolic-ref --delete [-q] <name>');
    Quit(129);
  End;
  Nm := Args.E^[0].Path;
  If Args.N = 1 Then
  Begin
    S := SymRef(Nm);
    If Del Then
    Begin
      If S = '' Then
      Begin
        If Not Q Then ErrLn('fatal: Cannot delete ' + Nm + ', not a symbolic ref');
        Quit(1);
      End;
      FileDel(GitPath(Nm)); Exit;
    End;
    If S = '' Then
    Begin
      If Not Q Then ErrLn('fatal: ref ' + Nm + ' is not a symbolic ref');
      Quit(128);
    End;
    If Short1 Then OutLn(ShortRef(S)) Else OutLn(S);
    Exit;
  End;
  S := Args.E^[1].Path;
  If Not StartsWith(S, 'refs/') Then Die('Refusing to point ' + Nm + ' outside of refs/');
  If Nm = 'HEAD' Then
  Begin
    If Msg <> '' Then SetHeadLog(S, Msg) Else SetHead(S);
  End
  Else If Not FileSaveStr(GitPath(Nm), 'ref: ' + S + #10) Then Die('cannot write ' + Nm);
End;

Function RefPatMatch(Const Name : String; Var Pats : TFlat; Tail : Boolean) : Boolean;
Var I : LongInt; P : String;
Begin
  If Pats.N = 0 Then
  Begin
    RefPatMatch := True; Exit;
  End;
  RefPatMatch := True;
  For I := 0 To Pats.N - 1 Do
  Begin
    P := Pats.E^[I].Path;
    If (Pos('*', P) > 0) Or (Pos('?', P) > 0) Then
    Begin
      If SimpleMatch(P, Name) Or SimpleMatch(P + '/*', Name) Then Exit;
    End
    Else If Tail Then
    Begin
      If (Name = P) Or EndsWith(Name, '/' + P) Then Exit;
    End
    Else If (Name = P) Or StartsWith(Name, P + '/') Or (StartsWith(Name, P) And EndsWith(P, '/')) Then Exit;
  End;
  RefPatMatch := False;
End;

Procedure CmdShowRef;
Var I, K, Ab, Cnt : LongInt; A : String; Heads, Tags, Deref, ShaOnly, Verify, Q, Head1, Exists : Boolean; Pats : TFlat;
    H, X : TSha; TT : LongInt;
Begin
  NeedRepo;
  Heads := False; Tags := False; Deref := False; ShaOnly := False; Verify := False; Q := False; Head1 := False; Exists := False;
  Ab := 40; Cnt := 0;
  FlatInit(Pats);
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If (A = '--heads') Or (A = '--branches') Then Heads := True
    Else If A = '--tags' Then Tags := True
    Else If (A = '-d') Or (A = '--dereference') Then Deref := True
    Else If (A = '-s') Or (A = '--hash') Then ShaOnly := True
    Else If A = '--verify' Then Verify := True
    Else If (A = '-q') Or (A = '--quiet') Then Q := True
    Else If A = '--head' Then Head1 := True
    Else If A = '--exists' Then Exists := True
    Else If A = '--abbrev' Then Ab := AbbrevLen
    Else If StartsWith(A, '--abbrev=') Then Ab := StrToIntDef(Copy(A, 10, 5), AbbrevLen)
    Else If StartsWith(A, '--hash=') Then
    Begin
      ShaOnly := True; Ab := StrToIntDef(Copy(A, 8, 5), 40);
    End
    Else K := FlatAdd(Pats, A);
  End;
  If Verify Or Exists Then
  Begin
    For I := 0 To Pats.N - 1 Do
    Begin
      If Not (StartsWith(Pats.E^[I].Path, 'refs/') Or (Pats.E^[I].Path = 'HEAD')) Or Not RefRead(Pats.E^[I].Path, H) Then
      Begin
        If Exists Then
        Begin
          ErrLn('error: reference does not exist'); Quit(2);
        End;
        If Not Q Then ErrLn('fatal: ''' + Pats.E^[I].Path + ''' - not a valid ref');
        Quit(128);
      End;
      If Exists Then Continue;
      If Not Q Then
      Begin
        If ShaOnly Then OutLn(Copy(ShaHex(H), 1, Ab)) Else OutLn(Copy(ShaHex(H), 1, Ab) + ' ' + Pats.E^[I].Path);
      End;
    End;
    Exit;
  End;
  If Head1 And RefRead('HEAD', H) Then
  Begin
    Inc(Cnt);
    If Not Q Then If ShaOnly Then OutLn(Copy(ShaHex(H), 1, Ab)) Else OutLn(Copy(ShaHex(H), 1, Ab) + ' HEAD');
  End;
  RefsList(RefsT, 'refs/');
  For I := 0 To RefsT.N - 1 Do
  Begin
    A := RefsT.Name[I];
    If (Heads Or Tags) And Not ((Heads And StartsWith(A, 'refs/heads/')) Or (Tags And StartsWith(A, 'refs/tags/'))) Then Continue;
    If Not RefPatMatch(A, Pats, True) Then Continue;
    Inc(Cnt);
    If Q Then Continue;
    If ShaOnly Then OutLn(Copy(ShaHex(RefsT.Sha[I]), 1, Ab))
    Else OutLn(Copy(ShaHex(RefsT.Sha[I]), 1, Ab) + ' ' + A);
    If Deref And (ObjType(RefsT.Sha[I]) = OtTag) Then
    Begin
      H := RefsT.Sha[I];
      If Peel(H) > 0 Then
        If ShaOnly Then OutLn(Copy(ShaHex(H), 1, Ab)) Else OutLn(Copy(ShaHex(H), 1, Ab) + ' ' + A + '^{}');
    End;
  End;
  If Cnt = 0 Then Quit(1);
End;

{ ---- for-each-ref ---- }

Function FerAtom(Const At : String; Const Ref : String; Const H : TSha) : String;
Var A, Md, R, Up : String; K, T, TT : LongInt; C : TCI; M : TBuf; X, Tg : TSha; Deref : Boolean;
Begin
  R := '';
  A := At; Md := '';
  Deref := (A <> '') And (A[1] = '*');
  If Deref Then Delete(A, 1, 1);
  K := Pos(':', A);
  If K > 0 Then
  Begin
    Md := Copy(A, K + 1, 255); A := Copy(A, 1, K - 1);
  End;
  X := H;
  If Deref Then
  Begin
    If ObjType(X) <> OtTag Then
    Begin
      FerAtom := ''; Exit;
    End;
    If Peel(X) <= 0 Then ;
  End;
  T := ObjType(X);
  BufInit(M);
  If A = 'refname' Then
  Begin
    If Md = 'short' Then R := ShortRef(Ref)
    Else If Md = 'strip=2' Then R := Copy(Ref, Pos('/', Copy(Ref, 6, 255)) + 6, 255)
    Else If StartsWith(Md, 'lstrip=') Or StartsWith(Md, 'strip=') Then
    Begin
      R := Ref;
      For K := 1 To StrToIntDef(Copy(Md, Pos('=', Md) + 1, 5), 0) Do
        If Pos('/', R) > 0 Then Delete(R, 1, Pos('/', R));
    End
    Else R := Ref;
  End
  Else If A = 'objectname' Then
  Begin
    If Md = 'short' Then R := Short(X)
    Else If StartsWith(Md, 'short=') Then R := Copy(ShaHex(X), 1, StrToIntDef(Copy(Md, 7, 5), 7))
    Else R := ShaHex(X);
  End
  Else If A = 'objecttype' Then R := TypeName(T)
  Else If A = 'objectsize' Then
  Begin
    If ReadObject(X, TT, M) Then R := IStr(M.N);
  End
  Else If A = 'HEAD' Then
  Begin
    If Ref = HeadRef Then R := '*' Else R := ' ';
  End
  Else If (A = 'upstream') Or (A = 'push') Then
  Begin
    If StartsWith(Ref, 'refs/heads/') Then
    Begin
      Up := UpstreamOf(Copy(Ref, 12, 255));
      If Md = 'short' Then R := ShortRef(Up)
      Else If (Md = 'track') And (Up <> '') Then R := TrackShort(Copy(Ref, 12, 255))
      Else R := Up;
    End;
  End
  Else If A = 'symref' Then R := SymRef(Ref)
  Else If (A = 'tag') And (T = OtTag) Then R := ShortRef(Ref)
  Else If T = OtCommit Then
  Begin
    If CiRead(X, C, M) Then
    Begin
      If A = 'authorname' Then R := C.AName
      Else If A = 'authoremail' Then
      Begin
        If Md = 'trim' Then R := C.AMail Else R := '<' + C.AMail + '>';
      End
      Else If A = 'committername' Then R := C.CName
      Else If A = 'committeremail' Then
      Begin
        If Md = 'trim' Then R := C.CMail Else R := '<' + C.CMail + '>';
      End
      Else If (A = 'authordate') Then R := FerDate(C.ATime, C.ATz, Md)
      Else If (A = 'committerdate') Or (A = 'creatordate') Then R := FerDate(C.CTime, C.CTz, Md)
      Else If (A = 'subject') Or ((A = 'contents') And (Md = 'subject')) Then R := MsgSubject(M)
      Else If A = 'tree' Then R := ShaHex(C.Tree)
      Else If A = 'parent' Then
      Begin
        For K := 0 To C.PN - 1 Do
        Begin
          If K > 0 Then R := R + ' ';
          R := R + ShaHex(C.Par[K]);
        End;
      End
      Else If (A = 'body') Or (A = 'contents') Then R := Copy(BufStrAt(M, 0, MinL(M.N, 255)), 1, 255);
    End;
  End
  Else If T = OtTag Then
  Begin
    If ReadObject(X, TT, M) Then
    Begin
      If (A = 'subject') Or ((A = 'contents') And (Md = 'subject')) Then
      Begin
        K := BufFind(M, 0, M.N, #10#10);
        If K >= 0 Then
        Begin
          R := BufStrAt(M, K + 2, MinL(M.N - K - 2, 255));
          If Pos(#10, R) > 0 Then R := Copy(R, 1, Pos(#10, R) - 1);
        End;
      End
      Else If (A = 'taggername') Or (A = 'taggeremail') Or (A = 'taggerdate') Or (A = 'creatordate') Then
      Begin
        K := BufFind(M, 0, M.N, #10'tagger ');
        If K >= 0 Then
        Begin
          Up := BufStrAt(M, K + 8, 200);
          Up := Copy(Up, 1, Pos(#10, Up + #10) - 1);
          SplitIdent(Up, R, Md, K, A);
          If At = 'taggeremail' Then R := '<' + Md + '>'
          Else If (At = 'taggerdate') Or (At = 'creatordate') Then R := FerDate(K, A, '');
        End;
      End
      Else If A = 'object' Then
      Begin
        If TagTarget(X, Tg, TT) Then R := ShaHex(Tg);
      End
      Else If A = 'type' Then
      Begin
        If TagTarget(X, Tg, TT) Then R := TypeName(TT);
      End;
    End;
  End;
  BufFree(M);
  FerAtom := R;
End;

Function FerDate(T : LongInt; Const Tz, Md : String) : String;
Begin
  If Md = 'unix' Then FerDate := IStr(T)
  Else If (Md = 'short') Or (Md = 'iso') Or (Md = 'iso8601') Or (Md = 'iso-strict') Or (Md = 'rfc') Or (Md = 'relative') Or (Md = 'raw') Then
  Begin
    If Md = 'raw' Then FerDate := IStr(T) + ' ' + Tz Else FerDate := FmtDate(T, Tz, Md);
  End
  Else FerDate := FmtDate(T, Tz, 'default');
End;

Function TrackShort(Const Br : String) : String;
Var A, B : LongInt; H, Up : TSha; R : String;
Begin
  R := '';
  If RefRead('refs/heads/' + Br, H) And RefRead(UpstreamOf(Br), Up) Then
  Begin
    AheadBehind(H, Up, A, B);
    If (A > 0) And (B > 0) Then R := '[ahead ' + IStr(A) + ', behind ' + IStr(B) + ']'
    Else If A > 0 Then R := '[ahead ' + IStr(A) + ']'
    Else If B > 0 Then R := '[behind ' + IStr(B) + ']';
  End
  Else R := '[gone]';
  TrackShort := R;
End;

Function FerFormat(Const F, Ref : String; Const H : TSha) : String;
Var R, At : String; I, K : LongInt;
Begin
  R := ''; I := 1;
  While I <= Length(F) Do
  Begin
    If (F[I] = '%') And (I < Length(F)) And (F[I + 1] = '(') Then
    Begin
      K := I + 2;
      While (K <= Length(F)) And (F[K] <> ')') Do Inc(K);
      At := Copy(F, I + 2, K - I - 2);
      If StartsWith(At, 'color:') Then
      Begin
        If UseColor Then R := R + ColorCode(Copy(At, 7, 50));
      End
      Else If StartsWith(At, 'align:') Or (At = 'end') Or StartsWith(At, 'if') Or (At = 'then') Or (At = 'else') Then
      Else R := R + FerAtom(At, Ref, H);
      I := K + 1;
    End
    Else If (F[I] = '%') And (I < Length(F)) And (F[I + 1] = '%') Then
    Begin
      R := R + '%'; I := I + 2;
    End
    Else If (F[I] = '%') And (I + 2 <= Length(F)) And (Pos(UpCase(F[I + 1]), '0123456789ABCDEF') > 0) Then
    Begin
      R := R + Chr(HexVal(F[I + 1]) * 16 + HexVal(F[I + 2])); I := I + 3;
    End
    Else
    Begin
      R := R + F[I]; Inc(I);
    End;
  End;
  FerFormat := R;
End;

Function ColorCode(Const S : String) : String;
Var R, L : String;
Begin
  L := LowStr(S);
  If L = 'reset' Then R := CReset
  Else If Pos('red', L) > 0 Then R := CRed
  Else If Pos('green', L) > 0 Then R := CGreen
  Else If Pos('yellow', L) > 0 Then R := CYellow
  Else If Pos('blue', L) > 0 Then R := CBlue
  Else If Pos('magenta', L) > 0 Then R := CMagenta
  Else If Pos('cyan', L) > 0 Then R := CCyan
  Else If Pos('bold', L) > 0 Then R := CBold
  Else R := '';
  ColorCode := R;
End;

Procedure CmdForEachRef;
Var I, K, J, Cnt, Mx : LongInt; A, Fmt, SortK, Pts : String; Pats : TFlat; Desc, Ok : Boolean; Ord1 : ^TLongA;
    Keys : TFlat; H, X : TSha; Contains, PointsAt, Merged : String; CH, PH : TSha;
Begin
  NeedRepo;
  Fmt := '%(objectname) %(objecttype)'#9'%(refname)'; SortK := 'refname'; Mx := -1;
  Contains := ''; PointsAt := ''; Merged := '';
  FlatInit(Pats); FlatInit(Keys);
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If StartsWith(A, '--format=') Then Fmt := Copy(A, 10, 255)
    Else If (A = '--format') And (I + 1 < NArg) Then
    Begin
      Fmt := Arg[I + 1]; Inc(I);
    End
    Else If StartsWith(A, '--sort=') Then SortK := Copy(A, 8, 50)
    Else If StartsWith(A, '--count=') Then Mx := StrToIntDef(Copy(A, 9, 10), -1)
    Else If StartsWith(A, '--contains=') Then Contains := Copy(A, 12, 255)
    Else If StartsWith(A, '--points-at=') Then PointsAt := Copy(A, 13, 255)
    Else If StartsWith(A, '--merged=') Then Merged := Copy(A, 10, 255)
    Else If (A = '--contains') And (I + 1 < NArg) Then
    Begin
      Contains := Arg[I + 1]; Inc(I);
    End
    Else If (A = '--points-at') And (I + 1 < NArg) Then
    Begin
      PointsAt := Arg[I + 1]; Inc(I);
    End
    Else If (A = '--shell') Or (A = '--perl') Or (A = '--python') Or (A = '--tcl') Or (A = '--ignore-case') Then
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 3, 255) + '''')
    Else K := FlatAdd(Pats, A);
    Inc(I);
  End;
  If Contains <> '' Then RevOrDie(Contains, CH);
  If PointsAt <> '' Then RevOrDie(PointsAt, PH);
  RefsList(RefsT, 'refs/');
  Desc := (SortK <> '') And (SortK[1] = '-');
  If Desc Then Delete(SortK, 1, 1);
  For I := 0 To RefsT.N - 1 Do
  Begin
    If Not RefPatMatch(RefsT.Name[I], Pats, False) Then Continue;
    If PointsAt <> '' Then
    Begin
      X := RefsT.Sha[I];
      If Not ShaEq(X, PH) Then
      Begin
        If (ObjType(X) <> OtTag) Or (Peel(X) <= 0) Or Not ShaEq(X, PH) Then Continue;
      End;
    End;
    If Contains <> '' Then
    Begin
      X := RefsT.Sha[I];
      If Not ToCommit(X) Or Not IsAncestor(CH, X) Then Continue;
    End;
    K := FlatAdd(Keys, FerFormat('%(' + SortK + ')', RefsT.Name[I], RefsT.Sha[I]));
    Keys.E^[K].Size := I;
    If (SortK = 'committerdate') Or (SortK = 'authordate') Or (SortK = 'creatordate') Or (SortK = 'taggerdate') Then
      Keys.E^[K].Path := PadL(FerFormat('%(' + SortK + ':unix)', RefsT.Name[I], RefsT.Sha[I]), 12);
    Keys.E^[K].Path := Keys.E^[K].Path + #1 + RefsT.Name[I];
  End;
  FlatSort(Keys);
  Cnt := 0;
  For J := 0 To Keys.N - 1 Do
  Begin
    If Desc Then K := Keys.E^[Keys.N - 1 - J].Size Else K := Keys.E^[J].Size;
    If (Mx >= 0) And (Cnt >= Mx) Then Break;
    Inc(Cnt);
    OutLn(FerFormat(Fmt, RefsT.Name[K], RefsT.Sha[K]));
  End;
End;

Procedure CmdWriteTree;
Var H : TSha;
Begin
  NeedRepo;
  IdxLoad;
  If IdxAnyConflict Then
  Begin
    ErrLn('error: unmerged entries in index');
    Die('git-write-tree: error building trees');
  End;
  If Not IdxWriteTree(H) Then Die('git-write-tree: error building trees');
  OutLn(ShaHex(H));
End;

Procedure CmdReadTree;
Var I : LongInt; A, Tr : String; Upd, Reset1, Merge, Empty : Boolean; H : TSha; F, E : TFlat;
Begin
  NeedRepo;
  Upd := False; Reset1 := False; Merge := False; Empty := False; Tr := '';
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If A = '-u' Then Upd := True
    Else If A = '--reset' Then Reset1 := True
    Else If A = '-m' Then Merge := True
    Else If A = '--empty' Then Empty := True
    Else If (A = '-v') Or (A = '-n') Or (A = '--dry-run') Or (A = '-i') Or (A = '-q') Then
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option `' + Copy(A, 3, 255) + '''')
    Else If Tr = '' Then Tr := A
    Else Die('Zero Git: read-tree with several trees is not supported (use git merge)');
  End;
  FlatInit(F); FlatInit(E);
  If Not Empty Then
  Begin
    If Tr = '' Then
    Begin
      ErrLn('usage: git read-tree [(-m [--trivial] [--aggressive] | --reset | --prefix=<prefix>)'); Quit(129);
    End;
    If Not RevParse(Tr, H) Or Not ToTree(H) Then Die('failed to unpack tree object ' + Tr);
    If Not TreeFlat(H, '', F) Then Die('failed to unpack tree object ' + Tr);
    FlatSort(F);
  End;
  IdxLoad;
  If Upd And (WorkDir <> '') Then
  Begin
    IdxToFlat(E);
    If Not SwitchTrees(E, F, Reset1, 'checkout') Then Quit(128);
  End
  Else
  Begin
    IdxFromFlat(F, False);
  End;
  IdxSave;
End;

Procedure CmdCommitTree;
Var I : LongInt; A : String; T, P : TSha; M, B : TBuf; HaveMsg : Boolean; H : TSha;
Begin
  NeedRepo;
  BufInit(M); BufInit(B);
  CommitPN := 0; HaveMsg := False;
  FillChar(T, SizeOf(T), 0);
  A := '';
  I := 1;
  While I < NArg Do
  Begin
    If (Arg[I] = '-p') And (I + 1 < NArg) Then
    Begin
      CommitOrDie(Arg[I + 1], P);
      If CommitPN < 16 Then
      Begin
        CommitPar[CommitPN] := P; Inc(CommitPN);
      End;
      Inc(I);
    End
    Else If (Arg[I] = '-m') And (I + 1 < NArg) Then
    Begin
      If HaveMsg Then BufStr(M, #10);
      BufStr(M, ToUtf8(Arg[I + 1]) + #10); HaveMsg := True; Inc(I);
    End
    Else If (Arg[I] = '-F') And (I + 1 < NArg) Then
    Begin
      B.N := 0;
      If Arg[I + 1] = '-' Then ReadStdin(B)
      Else If Not FileLoad(AbsPath(Arg[I + 1]), B) Then Die('could not read log file ''' + Arg[I + 1] + '''');
      BufAppend(M, B, 0, B.N); HaveMsg := True; Inc(I);
    End
    Else If (Arg[I] <> '') And (Arg[I][1] <> '-') Then A := Arg[I];
    Inc(I);
  End;
  If A = '' Then Die('must give exactly one tree');
  If Not RevParse(A, T) Or Not ToTree(T) Then Die('not a valid object name ' + A);
  If Not HaveMsg Then ReadStdin(M);
  If Not MakeCommit(T, AuthorIdent, CommitterIdent, M, H) Then Die('failed to write commit object');
  OutLn(ShaHex(H));
End;

Procedure CmdMergeBase;
Var I, K, N : LongInt; A : String; All, IsAnc, Oct, Indep : Boolean; L : TFlat; H, X : TSha;
Begin
  NeedRepo;
  All := False; IsAnc := False; Oct := False; Indep := False;
  FlatInit(L);
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If (A = '-a') Or (A = '--all') Then All := True
    Else If A = '--is-ancestor' Then IsAnc := True
    Else If A = '--octopus' Then Oct := True
    Else If A = '--independent' Then Indep := True
    Else If A = '--fork-point' Then
    Else
    Begin
      CommitOrDie(A, H);
      K := FlatAdd(L, A); L.E^[K].Sha := H;
    End;
  End;
  If IsAnc Then
  Begin
    If L.N <> 2 Then Die('--is-ancestor takes exactly two commits');
    If IsAncestor(L.E^[0].Sha, L.E^[1].Sha) Then Quit(0) Else Quit(1);
  End;
  If L.N < 2 Then
  Begin
    ErrLn('usage: git merge-base [-a | --all] <commit> <commit>...'); Quit(129);
  End;
  H := L.E^[0].Sha;
  For I := 1 To L.N - 1 Do
  Begin
    MergeBases(H, L.E^[I].Sha);
    N := MbL.N;
    If N = 0 Then Quit(1);
    If (I = L.N - 1) And All Then
    Begin
      For K := 0 To N - 1 Do OutLn(ShaHex(MbL.H^[K]));
      Exit;
    End;
    H := MbL.H^[0];
  End;
  OutLn(ShaHex(H));
End;

{ nom symbolique d'un commit (tags et branches) : ref~N^M }
Function NameRevOf(Const T : TSha; TagsOnly : Boolean; Var Name : String) : Boolean;
Var I, K, Best, J, P, Pass, Qn : LongInt; Nm, Bn, Cur : String; H : TSha; C : TCommit; Q : TFlat; Seen : TShaSet;
Begin
  NameRevOf := False;
  Best := $7FFFFFF; Bn := '';
  RefsList(RefsT, 'refs/');
  FlatInit(Q);
  For Pass := 0 To 1 Do
    For I := 0 To RefsT.N - 1 Do
    Begin
      Nm := RefsT.Name[I];
      If (Pass = 0) <> StartsWith(Nm, 'refs/tags/') Then Continue;
      If TagsOnly And Not StartsWith(Nm, 'refs/tags/') Then Continue;
      If StartsWith(Nm, 'refs/stash') Or StartsWith(Nm, 'refs/notes/') Or StartsWith(Nm, 'refs/bisect/') Then Continue;
      H := RefsT.Sha[I];
      If Not ToCommit(H) Then Continue;
      If StartsWith(Nm, 'refs/heads/') Then Nm := Copy(Nm, 12, 255)
      Else If StartsWith(Nm, 'refs/tags/') Then Nm := 'tags/' + Copy(Nm, 11, 255)
      Else If StartsWith(Nm, 'refs/') Then Nm := Copy(Nm, 6, 255);
      SetInit(Seen, 256);
      Q.N := 0;
      K := FlatAdd(Q, Nm); Q.E^[K].Sha := H; Q.E^[K].Size := 0; Q.E^[K].Mode := 0;
      P := 0;
      While P < Q.N Do
      Begin
        If Q.E^[P].Size >= Best Then Break;
        If ShaEq(Q.E^[P].Sha, T) Then
        Begin
          Best := Q.E^[P].Size; Bn := Q.E^[P].Path;
          If Q.E^[P].Mode > 0 Then Bn := Bn + '~' + IStr(Q.E^[P].Mode);
          Break;
        End;
        If SetAdd(Seen, Q.E^[P].Sha) And CommitRead(Q.E^[P].Sha, C, Nil) And (Q.N < 20000) Then
          For J := 0 To C.PN - 1 Do
          Begin
            If J = 0 Then
            Begin
              K := FlatAdd(Q, Q.E^[P].Path);
              Q.E^[K].Mode := Q.E^[P].Mode + 1;
              Q.E^[K].Size := Q.E^[P].Size + 1;
            End
            Else
            Begin
              Cur := Q.E^[P].Path;
              If Q.E^[P].Mode > 0 Then Cur := Cur + '~' + IStr(Q.E^[P].Mode);
              K := FlatAdd(Q, Cur + '^' + IStr(J + 1));
              Q.E^[K].Mode := 0;
              Q.E^[K].Size := Q.E^[P].Size + 2;
            End;
            Q.E^[K].Sha := C.Parent[J];
          End;
        Inc(P);
      End;
      SetFree(Seen);
    End;
  FlatFree(Q);
  Name := Bn;
  NameRevOf := Bn <> '';
End;

Procedure CmdNameRev;
Var I : LongInt; A, Nm : String; NameOnly, TagsOnly, Always : Boolean; H : TSha;
Begin
  NeedRepo;
  NameOnly := False; TagsOnly := False; Always := False;
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If A = '--name-only' Then NameOnly := True
    Else If A = '--tags' Then TagsOnly := True
    Else If A = '--always' Then Always := True
    Else If (A <> '') And (A[1] = '-') Then
    Else
    Begin
      CommitOrDie(A, H);
      If Not NameRevOf(H, TagsOnly, Nm) Then
      Begin
        If Always Then Nm := Short(H) Else Nm := 'undefined';
      End;
      If NameOnly Then OutLn(Nm) Else OutLn(A + ' ' + Nm);
    End;
  End;
End;

Procedure CmdCheckIgnore;
Var I, Cnt : LongInt; A, P : String; Q, Verbose, NonMatch : Boolean;
Begin
  NeedWork;
  Q := False; Verbose := False; NonMatch := False; Cnt := 0;
  LoadIgnores;
  IdxLoad;
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If (A = '-q') Or (A = '--quiet') Then Q := True
    Else If (A = '-v') Or (A = '--verbose') Then Verbose := True
    Else If (A = '-n') Or (A = '--non-matching') Then NonMatch := True
    Else If (A = '--no-index') Or (A = '--stdin') Or (A = '-z') Then
    Else
    Begin
      P := RepoRel(A);
      If Not IdxHas(P) And Ignored(P, DirExist(AbsPath(A))) Then
      Begin
        Inc(Cnt);
        If Not Q Then
        Begin
          If Verbose Then OutLn('.gitignore:0:' + #9 + A) Else OutLn(A);
        End;
      End
      Else If NonMatch And Verbose And Not Q Then OutLn('::' + #9 + A);
    End;
  End;
  If Cnt = 0 Then Quit(1);
End;

Procedure CmdUpdateIndex;
Var I, K, Md, Sz, Tm : LongInt; A, P, S : String; Add, Remove, ForceRm : Boolean; H : TSha;
Begin
  NeedWork;
  IdxLoad;
  Add := False; Remove := False; ForceRm := False;
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If A = '--add' Then Add := True
    Else If A = '--remove' Then Remove := True
    Else If A = '--force-remove' Then ForceRm := True
    Else If (A = '--refresh') Or (A = '--really-refresh') Or (A = '-q') Or (A = '--assume-unchanged') Or
            (A = '--no-assume-unchanged') Or (A = '--skip-worktree') Or (A = '--no-skip-worktree') Or (A = '--ignore-missing') Then
    Else If (A = '--cacheinfo') And (I + 1 < NArg) Then
    Begin
      S := Arg[I + 1]; Inc(I);
      If (Pos(',', S) = 0) And (I + 2 < NArg) Then
      Begin
        S := S + ',' + Arg[I + 1] + ',' + Arg[I + 2]; I := I + 2;
      End;
      Md := OctParse(Copy(S, 1, Pos(',', S) - 1)); Delete(S, 1, Pos(',', S));
      If Not ShaParse(Copy(S, 1, 40), H) Then Die('git update-index: --cacheinfo cannot add ' + S);
      P := Copy(S, 42, 255);
      IdxSet(P, H, Md, 0, 0);
    End
    Else If StartsWith(A, '--chmod=') Then
    Begin
      For K := I + 1 To NArg - 1 Do
      Begin
        P := RepoRel(Arg[K]);
        Md := IdxFind(P);
        If Md < 0 Then Die('git update-index: cannot chmod ' + A + ' ''' + Arg[K] + '''');
        If A = '--chmod=+x' Then Idx.E^[Md].Mode := $81ED Else Idx.E^[Md].Mode := $81A4;
        IdxDirty := True;
      End;
      Break;
    End
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option ' + A)
    Else
    Begin
      P := RepoRel(A);
      If ForceRm Then IdxRemove(P)
      Else If Not WorkExists(P) Then
      Begin
        If Remove Then IdxRemove(P)
        Else Die('git update-index: --add cannot add ' + A + #10 + 'error: ' + A + ': cannot add to the index - missing --add option?');
      End
      Else If Not IdxHas(P) And Not Add Then
      Begin
        ErrLn('error: ' + A + ': cannot add to the index - missing --add option?');
        Die('Unable to process path ' + A);
      End
      Else If Not AddFile(P) Then Die('Unable to process path ' + A);
    End;
    Inc(I);
  End;
  IdxSave;
End;

Procedure CmdVar;
Var A : String;
Begin
  If NArg < 2 Then
  Begin
    ErrLn('usage: git var (-l | <variable>)'); Quit(129);
  End;
  A := Arg[1];
  If A = '-l' Then
  Begin
    OutLn('GIT_COMMITTER_IDENT=' + CommitterIdent);
    OutLn('GIT_AUTHOR_IDENT=' + AuthorIdent);
    OutLn('GIT_EDITOR=' + EditorCmd);
    OutLn('GIT_PAGER=');
    OutLn('GIT_DEFAULT_BRANCH=' + CfgS('init.defaultbranch', 'master'));
  End
  Else If A = 'GIT_AUTHOR_IDENT' Then OutLn(AuthorIdent)
  Else If A = 'GIT_COMMITTER_IDENT' Then OutLn(CommitterIdent)
  Else If A = 'GIT_EDITOR' Then OutLn(EditorCmd)
  Else If A = 'GIT_SEQUENCE_EDITOR' Then OutLn(EditorCmd)
  Else If A = 'GIT_PAGER' Then OutLn('')
  Else If A = 'GIT_DEFAULT_BRANCH' Then OutLn(CfgS('init.defaultbranch', 'master'))
  Else If A = 'GIT_SHELL_PATH' Then OutLn('C:\CMD.EXE')
  Else
  Begin
    ErrLn('usage: git var (-l | <variable>)'); Quit(129);
  End;
End;

Procedure CmdStripspace;
Var B : TBuf; Mode : String;
Begin
  BufInit(B);
  Mode := 'whitespace';
  If (NArg > 1) And ((Arg[1] = '-s') Or (Arg[1] = '--strip-comments')) Then Mode := 'strip';
  ReadStdin(B);
  If (NArg > 1) And ((Arg[1] = '-c') Or (Arg[1] = '--comment-lines')) Then
  Begin
    CleanMsg(B, 'whitespace');
    OutMem(B, 0, 0);
    StripComment(B);
  End
  Else CleanMsg(B, Mode);
  OutMem(B, 0, B.N);
End;

Procedure StripComment(Var B : TBuf);
Var P : LongInt; S : String; O : TBuf;
Begin
  BufInit(O);
  P := 0;
  While BufLine(B, P, S) Do
    If S = '' Then BufStr(O, '#' + #10) Else BufStr(O, '# ' + S + #10);
  B.N := 0; BufAppend(B, O, 0, O.N);
  BufFree(O);
End;

{ identifiant de correctif (patch-id) : empreinte du diff sans numeros de ligne }
Function PatchId(Const H : TSha; Var Id : TSha) : Boolean;
Var C : TCI; M, B : TBuf; Par : TSha; Col : Boolean; P : LongInt; S : String;
Begin
  PatchId := False;
  BufInit(M); BufInit(B);
  If Not CiRead(H, C, M) Or (C.PN > 1) Then Exit;
  If C.PN > 0 Then Par := C.Par[0] Else Par := ShaZero;
  DqCommits(Par, H);
  Col := UseColor; UseColor := False;
  CapStart; OutPatch; CapStop(B);
  UseColor := Col;
  M.N := 0;
  P := 0;
  While BufLine(B, P, S) Do
  Begin
    If StartsWith(S, 'index ') Or StartsWith(S, '@@') Then Continue;
    BufStr(M, S + #10);
  End;
  ObjHash(OtBlob, M, 0, M.N, Id);
  BufFree(M); BufFree(B);
  PatchId := True;
End;

Procedure CmdCherry;
Var I, K, J : LongInt; A, Up, Hd, Lim : String; Verbose, Found : Boolean; UH, HH, LH, Id : TSha; Ids : TFlat; L : TFlat;
    C : TCI; M : TBuf;
Begin
  NeedRepo;
  Verbose := False; Up := ''; Hd := 'HEAD'; Lim := '';
  K := 0;
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If A = '-v' Then Verbose := True
    Else If (A <> '') And (A[1] = '-') Then
    Else
    Begin
      If K = 0 Then Up := A Else If K = 1 Then Hd := A Else Lim := A;
      Inc(K);
    End;
  End;
  If Up = '' Then
  Begin
    If HeadBranch <> '' Then Up := UpstreamOf(HeadBranch);
    If Up = '' Then Die('could not find a tracked remote branch, please specify <upstream> manually');
  End;
  CommitOrDie(Up, UH); CommitOrDie(Hd, HH);
  FlatInit(Ids); FlatInit(L); BufInit(M);
  { patch-ids de l'amont depuis la base }
  RvReset; ListAdd(RvInc, UH); ListAdd(RvExc, HH); RvWalk;
  For I := 0 To RvN - 1 Do
  Begin
    K := FlatAdd(L, ''); L.E^[K].Sha := Nd^[RvOut^[I]].Sha;
  End;
  NdClear(NfSeen Or NfUnint Or NfAdded);
  For I := 0 To L.N - 1 Do
    If PatchId(L.E^[I].Sha, Id) Then
    Begin
      K := FlatAdd(Ids, ShaHex(Id));
    End;
  FlatSort(Ids);
  L.N := 0;
  RvReset; ListAdd(RvInc, HH); ListAdd(RvExc, UH);
  If Lim <> '' Then
  Begin
    CommitOrDie(Lim, LH); ListAdd(RvExc, LH);
  End;
  RvWalk;
  For I := RvN - 1 DownTo 0 Do
  Begin
    K := FlatAdd(L, ''); L.E^[K].Sha := Nd^[RvOut^[I]].Sha;
  End;
  NdClear(NfSeen Or NfUnint Or NfAdded);
  For I := 0 To L.N - 1 Do
  Begin
    Found := PatchId(L.E^[I].Sha, Id) And (FlatFind(Ids, ShaHex(Id)) >= 0);
    If Found Then A := '- ' Else A := '+ ';
    A := A + ShaHex(L.E^[I].Sha);
    If Verbose Then A := A + ' ' + SubjectOf(L.E^[I].Sha);
    OutLn(A);
  End;
End;

Procedure CmdReflog;
Var Sub, Ref : String; I, K, J : LongInt; L : TFlat;
Begin
  NeedRepo;
  Sub := 'show';
  If (NArg > 1) And ((Arg[1] = 'show') Or (Arg[1] = 'expire') Or (Arg[1] = 'delete') Or (Arg[1] = 'exists') Or (Arg[1] = 'list')) Then
    Sub := Arg[1];
  If Sub = 'list' Then
  Begin
    RefsList(RefsT, 'refs/');
    If FileExist(GitPath('logs/HEAD')) Then OutLn('HEAD');
    For I := 0 To RefsT.N - 1 Do If FileExist(GitPath('logs/' + RefsT.Name[I])) Then OutLn(RefsT.Name[I]);
    Exit;
  End;
  If Sub = 'exists' Then
  Begin
    If NArg < 3 Then Die('reflog exists requires a ref');
    Ref := Arg[2];
    If FileExist(GitPath('logs/' + Ref)) Then Quit(0) Else Quit(1);
  End;
  If Sub = 'expire' Then
  Begin
    { --expire=now --all : vide les journaux }
    For I := 2 To NArg - 1 Do
      If (Arg[I] = '--expire=now') Or (Arg[I] = '--expire=all') Then
      Begin
        RefsList(RefsT, 'refs/');
        If FileExist(GitPath('logs/HEAD')) Then If FileSaveStr(GitPath('logs/HEAD'), '') Then ;
        For K := 0 To RefsT.N - 1 Do
          If FileExist(GitPath('logs/' + RefsT.Name[K])) Then If FileSaveStr(GitPath('logs/' + RefsT.Name[K]), '') Then ;
      End;
    Exit;
  End;
  If Sub = 'delete' Then
  Begin
    For I := 2 To NArg - 1 Do
      If Pos('@{', Arg[I]) > 0 Then
      Begin
        Ref := Copy(Arg[I], 1, Pos('@{', Arg[I]) - 1);
        K := StrToIntDef(Copy(Arg[I], Pos('@{', Arg[I]) + 2, Length(Arg[I]) - Pos('@{', Arg[I]) - 2), -1);
        If (Ref = '') Or (Ref = 'HEAD') Then Ref := 'HEAD' Else If Not StartsWith(Ref, 'refs/') Then Ref := 'refs/heads/' + Ref;
        RlLoad(Ref);
        If (K < 0) Or (K >= RlN) Then Die('reflog entry ' + Arg[I] + ' not found');
        Move(Rl^[K + 1], Rl^[K], (RlN - K - 1) * SizeOf(TRlE)); Dec(RlN);
        RlSave(Ref);
      End;
    Exit;
  End;
  { show : git log -g --abbrev-commit --pretty=oneline }
  K := 1;
  If (NArg > 1) And (Arg[1] = 'show') Then K := 2;
  FlatInit(L);
  For I := K To NArg - 1 Do J := FlatAdd(L, Arg[I]);
  Arg[0] := 'log'; Arg[1] := '-g'; Arg[2] := '--oneline';
  NArg := 3;
  For I := 0 To L.N - 1 Do
  Begin
    Arg[NArg] := L.E^[I].Path; Inc(NArg);
  End;
  CmdLog(False, False);
End;

{ ==================================================================== }
{ Reseau : remote, fetch, pull, push, clone, ls-remote                  }
{ Transports : http(s):// et git:// (protocole intelligent du moteur),  }
{ chemin local (copie des objets), fichier paquet (bundle)              }
{ ==================================================================== }

Var
  TrKind : LongInt;                    { 0 reseau, 1 depot local, 2 bundle }
  TrGit : String;                      { dossier .git du depot local distant }
  TrBare : Boolean;
  TrBuf : TBuf;                        { contenu du bundle }
  TrShow : String;                     { URL affichee }
  CredAsked : Boolean;

Function CredHome : String;
Var S : String;
Begin
  S := HomeDir;
  If S = '' Then S := 'C:';
  CredHome := S;
End;

Function UrlDecode(Const S : String) : String;
Var R : String; I : LongInt;
Begin
  R := ''; I := 1;
  While I <= Length(S) Do
  Begin
    If (S[I] = '%') And (I + 2 <= Length(S)) Then
    Begin
      R := R + Chr(HexVal(S[I + 1]) * 16 + HexVal(S[I + 2])); I := I + 3;
    End
    Else
    Begin
      R := R + S[I]; Inc(I);
    End;
  End;
  UrlDecode := R;
End;

{ identifiants HTTP : URL, environnement, ~/.git-credentials, console ;
  jamais affiches ni ecrits dans un journal }
Procedure CredLoad(Const Url : String; Ask : Boolean);
Var B : TBuf; P, K : LongInt; S, Host, HostP, U, Pw, Line : String;
Begin
  If Not UrlSplit(Url) Then Exit;
  Host := UrlHost;
  HostP := Host;
  If Not (((UrlScheme = 'https') And (UrlPort = 443)) Or ((UrlScheme = 'http') And (UrlPort = 80))) Then HostP := Host + ':' + IStr(UrlPort);
  { utilisateur:motdepasse@ dans l'URL }
  K := Pos('://', Url);
  S := Copy(Url, K + 3, 255);
  If (Pos('@', S) > 0) And (Pos('@', S) < Pos('/', S + '/')) Then
  Begin
    S := Copy(S, 1, Pos('@', S) - 1);
    If Pos(':', S) > 0 Then
    Begin
      RemUser := UrlDecode(Copy(S, 1, Pos(':', S) - 1)); RemPass := UrlDecode(Copy(S, Pos(':', S) + 1, 255));
    End
    Else RemUser := UrlDecode(S);
    If RemPass <> '' Then Exit;
  End;
  If (GetEnvS('GIT_USERNAME') <> '') Or (GetEnvS('GIT_PASSWORD') <> '') Then
  Begin
    If GetEnvS('GIT_USERNAME') <> '' Then RemUser := GetEnvS('GIT_USERNAME');
    RemPass := GetEnvS('GIT_PASSWORD');
    If RemPass <> '' Then Exit;
  End;
  If (GetEnvS('GITHUB_TOKEN') <> '') And (Pos('github', LowStr(Host)) > 0) Then
  Begin
    If RemUser = '' Then RemUser := 'x-access-token';
    RemPass := GetEnvS('GITHUB_TOKEN');
    Exit;
  End;
  BufInit(B);
  If FileLoad(CredHome + '\.git-credentials', B) Then
  Begin
    P := 0;
    While BufLine(B, P, Line) Do
    Begin
      Line := TrimS(Line);
      K := Pos('://', Line);
      If K = 0 Then Continue;
      S := Copy(Line, K + 3, 255);
      If Pos('@', S) = 0 Then Continue;
      If LowStr(Copy(S, Pos('@', S) + 1, 255)) <> LowStr(Host) Then
        If LowStr(Copy(Copy(S, Pos('@', S) + 1, 255), 1, Length(Host) + 1)) <> LowStr(Host) + '/' Then Continue;
      S := Copy(S, 1, Pos('@', S) - 1);
      U := S; Pw := '';
      If Pos(':', S) > 0 Then
      Begin
        U := Copy(S, 1, Pos(':', S) - 1); Pw := Copy(S, Pos(':', S) + 1, 255);
      End;
      If (RemUser = '') Or (RemUser = UrlDecode(U)) Then
      Begin
        RemUser := UrlDecode(U); RemPass := UrlDecode(Pw);
        BufFree(B); Exit;
      End;
    End;
  End;
  BufFree(B);
  If Not Ask Then Exit;
  If (GetEnvS('GIT_TERMINAL_PROMPT') = '0') Or Not InTty Then
  Begin
    ErrLn('fatal: could not read Username for ''' + UrlScheme + '://' + HostP + ''': terminal prompts disabled');
    Quit(128);
  End;
  If RemUser = '' Then RemUser := ReadLineCon('Username for ''' + UrlScheme + '://' + HostP + ''': ', True);
  RemPass := ReadLineCon('Password for ''' + UrlScheme + '://' + RemUser + '@' + HostP + ''': ', False);
  CredAsked := True;
End;

{ memorise les identifiants saisis (credential.helper=store) }
Procedure CredStore(Const Url : String);
Var Line : String;
Begin
  If Not CredAsked Or (CfgS('credential.helper', '') <> 'store') Then Exit;
  If Not UrlSplit(Url) Then Exit;
  Line := UrlScheme + '://' + RemUser + ':' + RemPass + '@' + UrlHost;
  If FAppendStr(CredHome + '\.git-credentials', Line + #10) Then ;
  CredAsked := False;
End;

{ URL sans identifiants (pour l'affichage) }
Function UrlNoCred(Const Url : String) : String;
Var K, A : LongInt; S : String;
Begin
  S := Url;
  K := Pos('://', S);
  If K > 0 Then
  Begin
    A := Pos('@', S);
    If (A > K) And ((Pos('/', Copy(S, K + 3, 255)) = 0) Or (A < K + 3 + Pos('/', Copy(S, K + 3, 255)))) Then
      Delete(S, K + 3, A - K - 2);
  End;
  UrlNoCred := S;
End;

Function IsNetUrl(Const U : String) : Boolean;
Var L : String;
Begin
  L := LowStr(U);
  IsNetUrl := StartsWith(L, 'http://') Or StartsWith(L, 'https://') Or StartsWith(L, 'git://');
End;

Function LocalUrlPath(Const U : String) : String;
Var S : String; I : LongInt;
Begin
  S := U;
  If StartsWith(LowStr(S), 'file:///') Then S := Copy(S, 9, 255)
  Else If StartsWith(LowStr(S), 'file://') Then S := Copy(S, 8, 255);
  For I := 1 To Length(S) Do If S[I] = '/' Then S[I] := '\';
  S := AbsPath(S);
  While (Length(S) > 3) And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  LocalUrlPath := S;
End;

{ URL d'un nom de distant (ou l'argument lui-meme) }
Function RemoteUrlOf(Const Name : String) : String;
Var S : String;
Begin
  S := CfgS('remote.' + Name + '.url', '');
  If S = '' Then S := Name;
  RemoteUrlOf := S;
End;

Function IsRemoteName(Const Name : String) : Boolean;
Begin
  IsRemoteName := CfgS('remote.' + Name + '.url', '') <> '';
End;

{ lit les references d'un depot local (sans toucher aux objets) }
Procedure LocalRefs(Const G : String);
Var SG, SC, H1 : String; I : LongInt;
Begin
  SG := GitDir; SC := ComDir;
  GitDir := G; ComDir := G;
  RefsList(RemRefs, 'refs/');
  I := 0;
  While I < RemRefs.N Do
  Begin
    If Not (StartsWith(RemRefs.Name[I], 'refs/heads/') Or StartsWith(RemRefs.Name[I], 'refs/tags/')) Then
    Begin
      Move(RemRefs.Name[I + 1], RemRefs.Name[I], (RemRefs.N - I - 1) * SizeOf(RemRefs.Name[0]));
      Move(RemRefs.Sha[I + 1], RemRefs.Sha[I], (RemRefs.N - I - 1) * SizeOf(TSha));
      Dec(RemRefs.N);
    End
    Else Inc(I);
  End;
  H1 := FileFirst(G + '\HEAD');
  If StartsWith(H1, 'ref: ') Then RemHead := Copy(H1, 6, 255) Else RemHead := '';
  GitDir := SG; ComDir := SC;
End;

{ ouvre le transport : RemRefs, RemHead ; Service pour le reseau }
Function TransOpen(Const Url0, Service : String; Var Err : String) : Boolean;
Var P : String; Tries : LongInt;
Begin
  TransOpen := False;
  RemRefs.N := 0; RemHead := ''; Err := '';
  TrShow := UrlNoCred(Url0);
  If IsNetUrl(Url0) Then
  Begin
    TrKind := 0;
    RemUrl := Url0;
    RemUser := ''; RemPass := '';
    CredLoad(Url0, Service = 'git-receive-pack');
    For Tries := 1 To 2 Do
    Begin
      GitErr := '';
      If RemDiscover(Service) Then
      Begin
        TransOpen := True; Exit;
      End;
      If (Pos('401', GitErr) > 0) And (Tries = 1) And Not CredAsked Then
      Begin
        RemPass := '';
        CredLoad(Url0, True);
        Continue;
      End;
      Break;
    End;
    If Pos('401', GitErr) > 0 Then Err := 'Authentication failed for ''' + TrShow + ''''
    Else If Pos('404', GitErr) > 0 Then Err := 'repository ''' + TrShow + ''' not found'
    Else Err := 'unable to access ''' + TrShow + '''' + ': ' + GitErr;
    Exit;
  End;
  P := LocalUrlPath(Url0);
  If IsBundleFile(P) Then
  Begin
    TrKind := 2;
    BufInit(TrBuf);
    If Not BundleRead(P, TrBuf) Then
    Begin
      Err := '''' + Url0 + ''' does not look like a v2 or v3 bundle file'; Exit;
    End;
    RemRefs.N := 0;
    For Tries := 0 To BdlRefs.N - 1 Do
      If BdlRefs.Name[Tries] = 'HEAD' Then RemHead := ''
      Else RefsAdd(RemRefs, BdlRefs.Name[Tries], BdlRefs.Sha[Tries]);
    For Tries := 0 To RemRefs.N - 1 Do
      If (RemHead = '') And StartsWith(RemRefs.Name[Tries], 'refs/heads/') Then RemHead := RemRefs.Name[Tries];
    TransOpen := True; Exit;
  End;
  TrKind := 1;
  If DirExist(P + '\.git') Then
  Begin
    TrGit := P + '\.git'; TrBare := False;
    If FileExist(TrGit) And Not DirExist(TrGit) Then TrGit := ReadGitFile(TrGit, P);
  End
  Else If FileExist(P + '\HEAD') And DirExist(P + '\objects') Then
  Begin
    TrGit := P; TrBare := True;
  End
  Else If FileExist(P + '\.git') Then
  Begin
    TrGit := ReadGitFile(P + '\.git', P); TrBare := False;
  End
  Else
  Begin
    Err := '''' + Url0 + ''' does not appear to be a git repository' + #10 +
      'fatal: Could not read from remote repository.' + #10#10 +
      'Please make sure you have the correct access rights' + #10 + 'and the repository exists.';
    Exit;
  End;
  If FileExist(TrGit + '\commondir') Then TrGit := TrGit + '\' + OsPath(FileFirst(TrGit + '\commondir'));
  LocalRefs(TrGit);
  TransOpen := True;
End;


Function CopyFile1(Const A, B : String) : Boolean;
Var D : TBuf;
Begin
  BufInit(D);
  CopyFile1 := FileLoad(A, D) And FileSave(B, D, 0, D.N);
  BufFree(D);
End;

{ copie les objets absents de SrcG vers DstG (fichiers libres et packs) }
Function CopyObjects(Const SrcG, DstG : String) : LongInt;
Var L, M : TFlat; I, J, N : LongInt; D, S, T : String;
Begin
  N := 0;
  FlatInit(L); FlatInit(M);
  DirList(SrcG + '\objects', L, False);
  For I := 0 To L.N - 1 Do
  Begin
    D := L.E^[I].Path;
    If (L.E^[I].Mode <> 0) And (Length(D) = 2) Then
    Begin
      M.N := 0;
      DirList(SrcG + '\objects\' + D, M, False);
      For J := 0 To M.N - 1 Do
      Begin
        S := SrcG + '\objects\' + D + '\' + M.E^[J].Path;
        T := DstG + '\objects\' + D + '\' + M.E^[J].Path;
        If Not FileExist(T) Then
        Begin
          MkDirs(DstG + '\objects\' + D);
          If CopyFile1(S, T) Then Inc(N);
        End;
      End;
    End;
  End;
  M.N := 0;
  DirList(SrcG + '\objects\pack', M, False);
  MkDirs(DstG + '\objects\pack');
  For J := 0 To M.N - 1 Do
  Begin
    S := M.E^[J].Path;
    If EndsWith(LowStr(S), '.pack') Or EndsWith(LowStr(S), '.idx') Then
      If Not FileExist(DstG + '\objects\pack\' + S) Then
        If CopyFile1(SrcG + '\objects\pack\' + S, DstG + '\objects\pack\' + S) Then Inc(N);
  End;
  FlatFree(L); FlatFree(M);
  PacksRead := False; PackN := 0;
  CopyObjects := N;
End;

{ recupere par le reseau les objets de Wants (Depth > 0 : superficiel) }
Function SmartFetch(Var Wants : TShaList; Depth : LongInt) : Boolean;
Var Req, Resp : TBuf; I, Cnt : LongInt; Seen : TShaSet; Nm, Caps : String; Ok : Boolean;
Begin
  SmartFetch := False;
  BufInit(Req); BufInit(Resp);
  Caps := Copy(RemCaps, Pos(' ofs', RemCaps), 10);
  If Depth > 0 Then Caps := Caps + ' shallow';
  For I := 0 To Wants.N - 1 Do
    If I = 0 Then PktStr(Req, 'want ' + ShaHex(Wants.H^[0]) + Caps + ' agent=' + AgentName + #10)
    Else PktStr(Req, 'want ' + ShaHex(Wants.H^[I]) + #10);
  If Depth > 0 Then PktStr(Req, 'deepen ' + IStr(Depth) + #10);
  PktFlush(Req);
  SetInit(Seen, 1024);
  Cnt := 0;
  If Depth <= 0 Then
  Begin
    RefsList(LocRefs, 'refs/');
    For I := 0 To LocRefs.N - 1 Do AddHaves(Req, LocRefs.Sha[I], Seen, Cnt, 256);
  End;
  SetFree(Seen);
  PktStr(Req, 'done' + #10);
  Nm := TmpPath('recv.pack');
  RecvH := FCreate(Nm);
  If RecvH < 0 Then
  Begin
    GitErr := 'cannot create ' + Nm; Exit;
  End;
  RecvOn := True; RecvStarted := False; RecvErr := ''; RecvTot := 0; RecvLast := 0;
  Ok := RemRpc('git-upload-pack', Req, Resp);
  RecvOn := False;
  FClose(RecvH);
  If Ok And (RecvErr <> '') Then
  Begin
    GitErr := RecvErr; Ok := False;
  End;
  If Ok And Not RecvStarted Then
  Begin
    GitErr := 'no pack in server response'; Ok := False;
  End;
  If Ok Then Ok := IndexPackFile(Nm);
  FileDel(Nm);
  ProgEnd;
  PacksRead := False; PackN := 0;
  BufFree(Req); BufFree(Resp);
  SmartFetch := Ok;
End;

{ obtient les objets des references choisies }
Function TransFetch(Var Wants : TShaList; Depth : LongInt) : Boolean;
Begin
  TransFetch := True;
  If Wants.N = 0 Then Exit;
  If TrKind = 0 Then TransFetch := SmartFetch(Wants, Depth)
  Else If TrKind = 1 Then
  Begin
    CopyObjects(TrGit, ComDir);
  End
  Else
  Begin
    TransFetch := BundleUnpack(TrBuf);
  End;
End;

{ commits superficiels : parents absents }
Procedure WriteShallow(Var Tips : TShaList);
Var Q : TShaList; Seen : TShaSet; I, Cnt0 : LongInt; H : TSha; C : TCommit; Sh : TBuf; Miss : Boolean;
Begin
  FillChar(Q, SizeOf(Q), 0);
  SetInit(Seen, 1024); BufInit(Sh);
  For I := 0 To Tips.N - 1 Do ListAdd(Q, Tips.H^[I]);
  I := 0;
  While I < Q.N Do
  Begin
    H := Q.H^[I]; Inc(I);
    If Not SetAdd(Seen, H) Then Continue;
    If Not ToCommit(H) Or Not CommitRead(H, C, Nil) Then Continue;
    Miss := False;
    For Cnt0 := 0 To C.PN - 1 Do
      If Not HasObject(C.Parent[Cnt0]) Then Miss := True;
    If Miss Then BufStr(Sh, ShaHex(H) + #10)
    Else For Cnt0 := 0 To C.PN - 1 Do ListAdd(Q, C.Parent[Cnt0]);
  End;
  If Sh.N > 0 Then If FileSave(GitPath('shallow'), Sh, 0, Sh.N) Then ;
  ListFree(Q); SetFree(Seen); BufFree(Sh);
End;

Var
  FtLines : TFlat;                     { lignes du compte rendu }
  FtW : LongInt;

Procedure FtAdd(Flag : Char; Const Summ, From, To1, Extra : String);
Var K : LongInt;
Begin
  K := FlatAdd(FtLines, ' ' + Flag + ' ' + PadR(Summ, 17) + ' ' + From + #1 + ' -> ' + To1 + Extra);
  If Length(From) > FtW Then FtW := Length(From);
End;

Procedure FtFlush(Quiet1 : Boolean);
Var I, K : LongInt; S : String;
Begin
  For I := 0 To FtLines.N - 1 Do
  Begin
    S := FtLines.E^[I].Path;
    K := Pos(#1, S);
    If Not Quiet1 Then ErrLn(PadR(Copy(S, 1, K - 1), 21 + FtW) + Copy(S, K + 1, 255));
  End;
  FtLines.N := 0; FtW := 0;
End;

{ met a jour une reference de suivi et ajoute la ligne de compte rendu }
Procedure FtUpdate(Const Local, FromShort, ToShort : String; Const New : TSha; IsTag : Boolean; Const Url : String);
Var Old : TSha; Had : Boolean;
Begin
  Had := RefRead(Local, Old);
  If Had And ShaEq(Old, New) Then Exit;
  If Not Had Then
  Begin
    If IsTag Then FtAdd('*', '[new tag]', FromShort, ToShort, '')
    Else If StartsWith(Local, 'refs/remotes/') Or StartsWith(Local, 'refs/heads/') Then FtAdd('*', '[new branch]', FromShort, ToShort, '')
    Else FtAdd('*', '[new ref]', FromShort, ToShort, '');
  End
  Else If IsTag Then
  Begin
    FtAdd('t', '[tag update]', FromShort, ToShort, '');
  End
  Else If IsAncestor(Old, New) Then FtAdd(' ', Short(Old) + '..' + Short(New), FromShort, ToShort, '')
  Else FtAdd('+', Short(Old) + '...' + Short(New), FromShort, ToShort, '  (forced update)');
  If Not UpdateRef(Local, New, 'fetch: fast-forward') Then ;
End;

{ git fetch d'un distant ; Only : branche demandee ('' : toutes) }
Function FetchOne(Const Remote : String; Var Only : TFlat; Depth : LongInt; AllTags, NoTags, Prune, Quiet1 : Boolean) : Boolean;
Var Url, Err, Nm, Br, Fh, Pfx : String; I, K : LongInt; Wants, Tips : TShaList; Seen : TShaSet; Sel : Boolean; Fhb : TBuf;
    Named : Boolean; H : TSha;
Begin
  FetchOne := False;
  Url := RemoteUrlOf(Remote);
  Named := IsRemoteName(Remote);
  If Not TransOpen(Url, 'git-upload-pack', Err) Then
  Begin
    ErrLn('fatal: ' + Err); Quit(128);
  End;
  FillChar(Wants, SizeOf(Wants), 0); FillChar(Tips, SizeOf(Tips), 0);
  SetInit(Seen, 256);
  For I := 0 To RemRefs.N - 1 Do
  Begin
    Nm := RemRefs.Name[I];
    Sel := False;
    If StartsWith(Nm, 'refs/heads/') Then
    Begin
      If Only.N = 0 Then Sel := True
      Else For K := 0 To Only.N - 1 Do
        If (Only.E^[K].Path = Copy(Nm, 12, 255)) Or (Only.E^[K].Path = Nm) Then Sel := True;
    End
    Else If StartsWith(Nm, 'refs/tags/') Then
    Begin
      Sel := Not NoTags And ((Only.N = 0) Or AllTags);
      For K := 0 To Only.N - 1 Do
        If (Only.E^[K].Path = Copy(Nm, 11, 255)) Or (Only.E^[K].Path = Nm) Then Sel := True;
    End;
    If Not Sel Then Continue;
    ListAdd(Tips, RemRefs.Sha[I]);
    If Not HasObject(RemRefs.Sha[I]) And SetAdd(Seen, RemRefs.Sha[I]) Then ListAdd(Wants, RemRefs.Sha[I]);
  End;
  SetFree(Seen);
  If Only.N > 0 Then
    For K := 0 To Only.N - 1 Do
    Begin
      Sel := False;
      For I := 0 To RemRefs.N - 1 Do
        If (Copy(RemRefs.Name[I], 12, 255) = Only.E^[K].Path) Or (RemRefs.Name[I] = Only.E^[K].Path) Or
           (Copy(RemRefs.Name[I], 11, 255) = Only.E^[K].Path) Then Sel := True;
      If Not Sel Then
      Begin
        RemClose;
        ErrLn('fatal: couldn''t find remote ref ' + Only.E^[K].Path); Quit(128);
      End;
    End;
  If Not TransFetch(Wants, Depth) Then
  Begin
    RemClose;
    ErrLn('fatal: ' + GitErr); Quit(128);
  End;
  RemClose;
  If Depth > 0 Then WriteShallow(Tips);
  CredStore(Url);
  { references }
  FlatInit(FtLines); FtW := 0;
  BufInit(Fhb);
  For I := 0 To RemRefs.N - 1 Do
  Begin
    Nm := RemRefs.Name[I];
    If Not HasObject(RemRefs.Sha[I]) Then Continue;
    If StartsWith(Nm, 'refs/heads/') Then
    Begin
      Br := Copy(Nm, 12, 255);
      Sel := Only.N = 0;
      For K := 0 To Only.N - 1 Do If (Only.E^[K].Path = Br) Or (Only.E^[K].Path = Nm) Then Sel := True;
      If Not Sel Then Continue;
      If (Only.N > 0) Or (Br = Copy(RemHead, 12, 255)) Then Fh := '' Else Fh := 'not-for-merge';
      If (Only.N = 0) And (HeadBranch <> '') And (CfgS('branch.' + HeadBranch + '.merge', '') <> '') Then
      Begin
        If CfgS('branch.' + HeadBranch + '.merge', '') = Nm Then Fh := '' Else Fh := 'not-for-merge';
      End;
      BufStr(Fhb, ShaHex(RemRefs.Sha[I]) + #9 + Fh + #9 + 'branch ''' + Br + ''' of ' + FhUrl(TrShow) + #10);
      If Named Then FtUpdate('refs/remotes/' + Remote + '/' + Br, Br, Remote + '/' + Br, RemRefs.Sha[I], False, Url)
      Else FtAdd('*', 'branch', Br, 'FETCH_HEAD', '');
    End
    Else If StartsWith(Nm, 'refs/tags/') And Not NoTags Then
    Begin
      Br := Copy(Nm, 11, 255);
      Sel := (Only.N = 0) Or AllTags;
      For K := 0 To Only.N - 1 Do If (Only.E^[K].Path = Br) Or (Only.E^[K].Path = Nm) Then Sel := True;
      If Not Sel Then Continue;
      If Only.N > 0 Then BufStr(Fhb, ShaHex(RemRefs.Sha[I]) + #9#9 + 'tag ''' + Br + ''' of ' + FhUrl(TrShow) + #10);
      If Not RefExists(Nm) Or AllTags Then FtUpdate(Nm, Br, Br, RemRefs.Sha[I], True, Url);
    End;
  End;
  If Named And (RemHead <> '') And Not FileExist(GitPath('refs/remotes/' + Remote + '/HEAD')) Then
    If FileSaveStr(GitPath('refs/remotes/' + Remote + '/HEAD'), 'ref: refs/remotes/' + Remote + '/' + Copy(RemHead, 12, 255) + #10) Then ;
  If Prune And Named Then
  Begin
    RefsList(LocRefs, 'refs/remotes/' + Remote + '/');
    For I := 0 To LocRefs.N - 1 Do
    Begin
      Br := Copy(LocRefs.Name[I], Length(Remote) + 15, 255);
      If Br = 'HEAD' Then Continue;
      Sel := False;
      For K := 0 To RemRefs.N - 1 Do If RemRefs.Name[K] = 'refs/heads/' + Br Then Sel := True;
      If Not Sel Then
      Begin
        DeleteRef(LocRefs.Name[I]);
        K := FlatAdd(FtLines, ' - ' + PadR('[deleted]', 17) + ' ' + '(none)' + #1 + ' -> ' + Remote + '/' + Br);
        If FtW < 6 Then FtW := 6;
      End;
    End;
  End;
  If Fhb.N > 0 Then If FileSave(GitPath('FETCH_HEAD'), Fhb, 0, Fhb.N) Then ;
  If (FtLines.N > 0) And Not Quiet1 Then ErrLn('From ' + TrShow);
  FtFlush(Quiet1);
  BufFree(Fhb);
  ListFree(Wants); ListFree(Tips);
  FetchOne := True;
End;

Function DefaultRemote : String;
Var R : String;
Begin
  R := '';
  If HeadBranch <> '' Then R := CfgS('branch.' + HeadBranch + '.remote', '');
  If R = '' Then R := 'origin';
  DefaultRemote := R;
End;

Procedure RemoteNames(Var L : TFlat);
Var I, K : LongInt; S : String;
Begin
  L.N := 0;
  For I := 0 To CfgN - 1 Do
    If StartsWith(CfgK[I], 'remote.') And EndsWith(CfgK[I], '.url') Then
    Begin
      S := Copy(CfgK[I], 8, Length(CfgK[I]) - 11);
      If FlatFind(L, S) < 0 Then
      Begin
        K := FlatAdd(L, S); FlatSort(L);
      End;
    End;
End;

Procedure CmdFetch;
Var I, K, Depth : LongInt; A, Remote : String; Only, Rems : TFlat; AllTags, NoTags, Prune, Quiet1, All : Boolean;
Begin
  NeedRepo;
  Depth := 0; AllTags := False; NoTags := False; Prune := CfgB('fetch.prune', False); Quiet1 := Quiet; All := False;
  Remote := '';
  FlatInit(Only); FlatInit(Rems);
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-t') Or (A = '--tags') Then AllTags := True
    Else If (A = '-n') Or (A = '--no-tags') Then NoTags := True
    Else If (A = '-p') Or (A = '--prune') Then Prune := True
    Else If (A = '-q') Or (A = '--quiet') Then Quiet1 := True
    Else If A = '--all' Then All := True
    Else If StartsWith(A, '--depth=') Then Depth := StrToIntDef(Copy(A, 9, 10), 0)
    Else If (A = '--depth') And (I + 1 < NArg) Then
    Begin
      Depth := StrToIntDef(Arg[I + 1], 0); Inc(I);
    End
    Else If (A = '-v') Or (A = '--verbose') Or (A = '--progress') Or (A = '--no-progress') Or (A = '-f') Or (A = '--force') Or
            (A = '--update-head-ok') Or (A = '--unshallow') Or (A = '--multiple') Or (A = '--prune-tags') Or StartsWith(A, '--recurse-submodules') Then
    Else If (A <> '') And (A[1] = '-') Then
    Begin
      ErrLn('error: unknown option `' + Copy(A, 3, 255) + '''');
      ErrLn('usage: git fetch [<options>] [<repository> [<refspec>...]]'); Quit(129);
    End
    Else If Remote = '' Then Remote := A
    Else
    Begin
      If (A <> '') And (A[1] = '+') Then Delete(A, 1, 1);
      If Pos(':', A) > 0 Then A := Copy(A, 1, Pos(':', A) - 1);
      K := FlatAdd(Only, A);
    End;
    Inc(I);
  End;
  If All Then
  Begin
    RemoteNames(Rems);
    For I := 0 To Rems.N - 1 Do
    Begin
      If Not Quiet1 Then OutLn('Fetching ' + Rems.E^[I].Path);
      If FetchOne(Rems.E^[I].Path, Only, Depth, AllTags, NoTags, Prune, Quiet1) Then ;
    End;
    Exit;
  End;
  If Remote = '' Then
  Begin
    Remote := DefaultRemote;
    If Not IsRemoteName(Remote) Then
    Begin
      ErrLn('fatal: No remote repository specified.  Please, specify either a URL or a');
      ErrLn('remote name from which new revisions should be fetched.');
      Quit(128);
    End;
  End;
  If FetchOne(Remote, Only, Depth, AllTags, NoTags, Prune, Quiet1) Then ;
End;

Procedure CmdLsRemote;
Var I, K : LongInt; A, Url, Err : String; Heads, Tags, RefsOnly, Sym, Q : Boolean; Pats : TFlat;
Begin
  Heads := False; Tags := False; RefsOnly := False; Sym := False; Q := False; Url := '';
  FlatInit(Pats);
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If (A = '--heads') Or (A = '-h') Or (A = '--branches') Or (A = '-b') Then Heads := True
    Else If (A = '--tags') Or (A = '-t') Then Tags := True
    Else If A = '--refs' Then RefsOnly := True
    Else If A = '--symref' Then Sym := True
    Else If (A = '-q') Or (A = '--quiet') Then Q := True
    Else If (A = '--exit-code') Or (A = '--get-url') Then
    Else If (A <> '') And (A[1] = '-') Then
    Else If Url = '' Then Url := A
    Else K := FlatAdd(Pats, A);
  End;
  If Url = '' Then
  Begin
    If Not HaveRepo Then Die('No remote configured to list refs from.');
    Url := DefaultRemote;
  End;
  If HaveRepo Then Url := RemoteUrlOf(Url);
  If Not TransOpen(Url, 'git-upload-pack', Err) Then
  Begin
    ErrLn('fatal: ' + Err); Quit(128);
  End;
  RemClose;
  If Q Then Exit;
  If Not (Heads Or Tags Or RefsOnly) Then
  Begin
    If Sym And (RemHead <> '') Then OutLn('ref: ' + RemHead + #9 + 'HEAD');
    For I := 0 To RemRefs.N - 1 Do
      If (RemRefs.Name[I] = RemHead) And RefPatMatch('HEAD', Pats, True) Then OutLn(ShaHex(RemRefs.Sha[I]) + #9 + 'HEAD');
  End;
  For I := 0 To RemRefs.N - 1 Do
  Begin
    A := RemRefs.Name[I];
    If A = 'HEAD' Then
    Begin
      If Not (Heads Or Tags Or RefsOnly) And (RemHead = '') Then OutLn(ShaHex(RemRefs.Sha[I]) + #9 + 'HEAD');
      Continue;
    End;
    If (Heads Or Tags) And Not ((Heads And StartsWith(A, 'refs/heads/')) Or (Tags And StartsWith(A, 'refs/tags/'))) Then Continue;
    If Not RefPatMatch(A, Pats, True) Then Continue;
    OutLn(ShaHex(RemRefs.Sha[I]) + #9 + A);
  End;
End;

{ ---- git push ---- }

Var
  PsRef : TFlat;                       { Path = src#1dst, Flag 1 force, 2 suppression }

Procedure PushHints(Kind : LongInt);
Begin
  If Kind = 1 Then
  Begin
    ErrLn('hint: Updates were rejected because the remote contains work that you do not');
    ErrLn('hint: have locally. This is usually caused by another repository pushing to');
    ErrLn('hint: the same ref. If you want to integrate the remote changes, use');
    ErrLn('hint: ''git pull'' before pushing again.');
    ErrLn('hint: See the ''Note about fast-forwards'' in ''git push --help'' for details.');
  End
  Else
  Begin
    ErrLn('hint: Updates were rejected because the tip of your current branch is behind');
    ErrLn('hint: its remote counterpart. If you want to integrate the remote changes,');
    ErrLn('hint: use ''git pull'' before pushing again.');
    ErrLn('hint: See the ''Note about fast-forwards'' in ''git push --help'' for details.');
  End;
End;

Function RemOld(Const Ref : String; Var H : TSha) : Boolean;
Var I : LongInt;
Begin
  RemOld := False; H := ShaZero;
  For I := 0 To RemRefs.N - 1 Do
    If RemRefs.Name[I] = Ref Then
    Begin
      H := RemRefs.Sha[I]; RemOld := True;
    End;
End;

Procedure CmdPush;
Var I, K, J, Rej, RejKind, NObj : LongInt; A, Remote, Url, Err, Src, Dst, Line, S, SG, SC : String;
    Force, Dry, SetUp, Del, AllB, Tags, Quiet1, Ok, Any, Porcelain : Boolean;
    New, Old, X : TSha; Tips, Bases, L : TShaList; Req, Resp, Pk : TBuf; Pp, Ofs, Len : LongInt;
    Upd : TFlat; Status : TFlat;
Begin
  NeedRepo;
  Force := False; Dry := False; SetUp := False; Del := False; AllB := False; Tags := False; Quiet1 := Quiet; Porcelain := False;
  Remote := '';
  FlatInit(PsRef); FlatInit(Upd); FlatInit(Status);
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-f') Or (A = '--force') Or StartsWith(A, '--force-with-lease') Then Force := True
    Else If (A = '-n') Or (A = '--dry-run') Then Dry := True
    Else If (A = '-u') Or (A = '--set-upstream') Then SetUp := True
    Else If (A = '-d') Or (A = '--delete') Then Del := True
    Else If (A = '--all') Or (A = '--branches') Then AllB := True
    Else If A = '--tags' Then Tags := True
    Else If (A = '-q') Or (A = '--quiet') Then Quiet1 := True
    Else If A = '--porcelain' Then Porcelain := True
    Else If (A = '-v') Or (A = '--verbose') Or (A = '--progress') Or (A = '--no-verify') Or (A = '--follow-tags') Or
            (A = '--atomic') Or (A = '--no-progress') Then
    Else If (A = '-o') Or (A = '--push-option') Then Inc(I)
    Else If (A <> '') And (A[1] = '-') Then
    Begin
      ErrLn('error: unknown option `' + Copy(A, 3, 255) + '''');
      ErrLn('usage: git push [<options>] [<repository> [<refspec>...]]'); Quit(129);
    End
    Else If Remote = '' Then Remote := A
    Else
    Begin
      K := 0;
      If (A <> '') And (A[1] = '+') Then
      Begin
        Delete(A, 1, 1); K := 1;
      End;
      If Pos(':', A) > 0 Then
      Begin
        Src := Copy(A, 1, Pos(':', A) - 1); Dst := Copy(A, Pos(':', A) + 1, 255);
      End
      Else
      Begin
        Src := A; Dst := A;
      End;
      If Del Then
      Begin
        Dst := Src; Src := '';
      End;
      If Src = '' Then K := 2;
      J := FlatAdd(PsRef, Src + #1 + Dst); PsRef.E^[J].Flag := K;
    End;
    Inc(I);
  End;
  If Remote = '' Then Remote := DefaultRemote;
  If Not IsRemoteName(Remote) And Not IsNetUrl(Remote) And Not DirExist(LocalUrlPath(Remote)) Then
  Begin
    ErrLn('fatal: ''' + Remote + ''' does not appear to be a git repository');
    ErrLn('fatal: Could not read from remote repository.');
    ErrLn('');
    ErrLn('Please make sure you have the correct access rights');
    ErrLn('and the repository exists.');
    Quit(128);
  End;
  { references a envoyer par defaut }
  If AllB Then
  Begin
    RefsList(RefsT, 'refs/heads/');
    For K := 0 To RefsT.N - 1 Do
    Begin
      J := FlatAdd(PsRef, Copy(RefsT.Name[K], 12, 255) + #1 + Copy(RefsT.Name[K], 12, 255)); PsRef.E^[J].Flag := 0;
    End;
  End;
  If Tags Then
  Begin
    RefsList(RefsT, 'refs/tags/');
    For K := 0 To RefsT.N - 1 Do
    Begin
      J := FlatAdd(PsRef, RefsT.Name[K] + #1 + RefsT.Name[K]); PsRef.E^[J].Flag := 0;
    End;
  End;
  If (PsRef.N = 0) And Not Tags Then
  Begin
    If HeadBranch = '' Then
    Begin
      ErrLn('fatal: You are not currently on a branch.');
      ErrLn('To push the history leading to the current (detached HEAD)');
      ErrLn('state now, use');
      ErrLn('');
      ErrLn('    git push ' + Remote + ' HEAD:<name-of-remote-branch>');
      ErrLn('');
      Quit(128);
    End;
    S := CfgS('branch.' + HeadBranch + '.merge', '');
    If (S = '') And Not SetUp And Not CfgB('push.autosetupremote', False) Then
    Begin
      ErrLn('fatal: The current branch ' + HeadBranch + ' has no upstream branch.');
      ErrLn('To push the current branch and set the remote as upstream, use');
      ErrLn('');
      ErrLn('    git push --set-upstream ' + Remote + ' ' + HeadBranch);
      ErrLn('');
      ErrLn('To have this happen automatically for branches without a tracking');
      ErrLn('upstream, see ''push.autoSetupRemote'' in ''git help config''.');
      ErrLn('');
      Quit(128);
    End;
    If S = '' Then S := 'refs/heads/' + HeadBranch;
    If (S <> 'refs/heads/' + HeadBranch) And (CfgS('push.default', 'simple') = 'simple') Then
    Begin
      ErrLn('fatal: The upstream branch of your current branch does not match');
      ErrLn('the name of your current branch.');
      Quit(128);
    End;
    J := FlatAdd(PsRef, HeadBranch + #1 + S); PsRef.E^[J].Flag := 0;
    If CfgB('push.autosetupremote', False) And (CfgS('branch.' + HeadBranch + '.merge', '') = '') Then SetUp := True;
  End;
  Url := RemoteUrlOf(Remote);
  If Not TransOpen(Url, 'git-receive-pack', Err) Then
  Begin
    ErrLn('fatal: ' + Err); Quit(128);
  End;
  If TrKind = 2 Then
  Begin
    RemClose; Die('Zero Git: cannot push to a bundle');
  End;
  { resolution des references }
  FillChar(Tips, SizeOf(Tips), 0); FillChar(Bases, SizeOf(Bases), 0); FillChar(L, SizeOf(L), 0);
  Rej := 0; RejKind := 0;
  For K := 0 To PsRef.N - 1 Do
  Begin
    A := PsRef.E^[K].Path;
    Src := Copy(A, 1, Pos(#1, A) - 1); Dst := Copy(A, Pos(#1, A) + 1, 255);
    If PsRef.E^[K].Flag = 2 Then
    Begin
      If Not StartsWith(Dst, 'refs/') Then
      Begin
        If RemOld('refs/tags/' + Dst, X) Then Dst := 'refs/tags/' + Dst Else Dst := 'refs/heads/' + Dst;
      End;
      If Not RemOld(Dst, Old) Then
      Begin
        ErrLn('error: unable to delete ''' + Copy(Dst, 12, 255) + ''': remote ref does not exist');
        Inc(Rej); Continue;
      End;
      J := FlatAdd(Upd, Dst); Upd.E^[J].Old := Old; Upd.E^[J].Sha := ShaZero; Upd.E^[J].Flag := 2;
      Continue;
    End;
    If Not RevParse(Src, New) Then
    Begin
      ErrLn('error: src refspec ' + Src + ' does not match any');
      Inc(Rej); Continue;
    End;
    If Not StartsWith(Dst, 'refs/') Then
    Begin
      If Src = 'HEAD' Then
      Begin
        If HeadBranch <> '' Then Dst := 'refs/heads/' + Dst;
      End;
      If Not StartsWith(Dst, 'refs/') Then
      Begin
        If RefExists('refs/tags/' + Dst) And (Src = Dst) Then Dst := 'refs/tags/' + Dst
        Else If RemOld('refs/tags/' + Dst, X) Then Dst := 'refs/tags/' + Dst
        Else Dst := 'refs/heads/' + Dst;
      End;
    End;
    RemOld(Dst, Old);
    J := FlatAdd(Upd, Dst + #1 + Src); Upd.E^[J].Old := Old; Upd.E^[J].Sha := New;
    Upd.E^[J].Flag := PsRef.E^[K].Flag Or Ord(Force);
    If ShaEq(Old, New) Then
    Begin
      Upd.E^[J].Flag := 8; Continue;
    End;
    If Not ShaIsZero(Old) And (Upd.E^[J].Flag And 1 = 0) And Not StartsWith(Dst, 'refs/tags/') Then
    Begin
      X := New;
      If Not HasObject(Old) Then
      Begin
        Upd.E^[J].Flag := 4; RejKind := 1; Inc(Rej); Continue;
      End;
      If Not ToCommit(X) Or Not IsAncestor(Old, X) Then
      Begin
        Upd.E^[J].Flag := 5; If RejKind = 0 Then RejKind := 2; Inc(Rej); Continue;
      End;
    End
    Else If Not ShaIsZero(Old) And StartsWith(Dst, 'refs/tags/') And (Upd.E^[J].Flag And 1 = 0) Then
    Begin
      Upd.E^[J].Flag := 6; Inc(Rej); Continue;
    End;
    ListAdd(Tips, New);
  End;
  For K := 0 To RemRefs.N - 1 Do
    If HasObject(RemRefs.Sha[K]) Then ListAdd(Bases, RemRefs.Sha[K]);
  { envoi }
  Any := False;
  For K := 0 To Upd.N - 1 Do If (Upd.E^[K].Flag And 12) = 0 Then Any := True;
  For K := 0 To Upd.N - 1 Do
    If (Upd.E^[K].Flag = 4) Or (Upd.E^[K].Flag = 5) Or (Upd.E^[K].Flag = 6) Then Upd.E^[K].Flag := Upd.E^[K].Flag Or 16;
  Ok := True; NObj := 0;
  BufInit(Req); BufInit(Resp); BufInit(Pk);
  If Any And Not Dry Then
  Begin
    CollectObjects(Tips, Bases, L);
    NObj := L.N;
    If TrKind = 1 Then
    Begin
      { depot local : copie des objets puis des references }
      If Not TrBare Then
      Begin
        S := FileFirst(TrGit + '\HEAD');
        For K := 0 To Upd.N - 1 Do
          If ((Upd.E^[K].Flag And 28) = 0) And (S = 'ref: ' + Copy(Upd.E^[K].Path, 1, Pos(#1, Upd.E^[K].Path + #1) - 1)) And
             (CfgS('receive.denycurrentbranch', 'refuse') <> 'ignore') And (CfgS('receive.denycurrentbranch', 'refuse') <> 'updateInstead') Then
          Begin
            ErrLn('remote: error: refusing to update checked out branch: ' + Copy(S, 6, 255));
            ErrLn('remote: error: By default, updating the current branch in a non-bare repository');
            ErrLn('remote: is denied, because it will make the index and work tree inconsistent');
            ErrLn('remote: with what you pushed, and will require ''git reset --hard'' to match');
            ErrLn('remote: the work tree to HEAD.');
            Upd.E^[K].Flag := Upd.E^[K].Flag Or 32 Or 16;
            Inc(Rej);
          End;
      End;
      If NObj > 0 Then CopyObjects(ComDir, TrGit);
      SG := GitDir; SC := ComDir;
      GitDir := TrGit; ComDir := TrGit;
      For K := 0 To Upd.N - 1 Do
        If (Upd.E^[K].Flag And 28) = 0 Then
        Begin
          A := Upd.E^[K].Path;
          If Pos(#1, A) > 0 Then A := Copy(A, 1, Pos(#1, A) - 1);
          If Upd.E^[K].Flag = 2 Then DeleteRef(A)
          Else If Not RefWrite(A, Upd.E^[K].Sha) Then Ok := False;
        End;
      GitDir := SG; ComDir := SC;
    End
    Else
    Begin
      For K := 0 To Upd.N - 1 Do
        If (Upd.E^[K].Flag And 28) = 0 Then
        Begin
          A := Upd.E^[K].Path;
          If Pos(#1, A) > 0 Then A := Copy(A, 1, Pos(#1, A) - 1);
          Line := ShaHex(Upd.E^[K].Old) + ' ' + ShaHex(Upd.E^[K].Sha) + ' ' + A;
          If Req.N = 0 Then PktStr0(Req, Line, 'report-status delete-refs agent=' + AgentName + #10, False)
          Else PktStr(Req, Line + #10);
        End;
      PktFlush(Req);
      If Tips.N > 0 Then
      Begin
        If Not BuildPack(L, Pk) Then
        Begin
          RemClose; Die(GitErr);
        End;
        BufAppend(Req, Pk, 0, Pk.N);
      End;
      Ok := RemRpc('git-receive-pack', Req, Resp);
      If Not Ok Then
      Begin
        RemClose; ErrLn('fatal: unable to access ''' + TrShow + ''': ' + GitErr); Quit(128);
      End;
      Pp := 0;
      While PktNext(Resp, Pp, Ofs, Len) Do
      Begin
        If Len < 0 Then Continue;
        S := BufStrAt(Resp, Ofs, MinL(Len, 250));
        If (S <> '') And (S[Length(S)] = #10) Then Delete(S, Length(S), 1);
        If StartsWith(S, 'ng ') Then
        Begin
          A := Copy(S, 4, 255);
          J := FlatAdd(Status, Copy(A, 1, Pos(' ', A + ' ') - 1));
          Status.E^[J].Flag := 1;
          Status.E^[J].Path := Status.E^[J].Path + #1 + Copy(A, Pos(' ', A + ' ') + 1, 255);
        End
        Else If StartsWith(S, 'unpack ') And (S <> 'unpack ok') Then
          ErrLn('error: remote unpack failed: ' + Copy(S, 8, 255));
      End;
      CredStore(Url);
    End;
  End;
  RemClose;
  If Not Quiet1 And (NObj > 0) Then
  Begin
    ErrLn('Enumerating objects: ' + IStr(NObj) + ', done.');
    ErrLn('Total ' + IStr(NObj) + ' (delta 0), reused 0 (delta 0), pack-reused 0');
  End;
  { compte rendu }
  If Not Quiet1 Or (Rej > 0) Then ErrLn('To ' + TrShow);
  For K := 0 To Upd.N - 1 Do
  Begin
    A := Upd.E^[K].Path;
    Src := ''; Dst := A;
    If Pos(#1, A) > 0 Then
    Begin
      Dst := Copy(A, 1, Pos(#1, A) - 1); Src := Copy(A, Pos(#1, A) + 1, 255);
    End;
    S := '';
    For J := 0 To Status.N - 1 Do
      If Copy(Status.E^[J].Path, 1, Pos(#1, Status.E^[J].Path) - 1) = Dst Then
        S := Copy(Status.E^[J].Path, Pos(#1, Status.E^[J].Path) + 1, 255);
    If StartsWith(Src, 'refs/heads/') Or StartsWith(Src, 'refs/tags/') Then Src := ShortRef(Src);
    Dst := ShortRef(Dst);
    If S <> '' Then
    Begin
      ErrLn(' ! [remote rejected] ' + Src + ' -> ' + Dst + ' (' + S + ')'); Inc(Rej); Continue;
    End;
    J := Upd.E^[K].Flag;
    If (J And 32) <> 0 Then ErrLn(' ! [remote rejected] ' + Src + ' -> ' + Dst + ' (branch is currently checked out)')
    Else If (J And 15) = 8 Then
    Begin
      If Not Quiet1 And (Upd.N = 1) Then
      Begin
        ErrLn('Everything up-to-date');
      End;
    End
    Else If (J And 15) = 4 Then ErrLn(' ! [rejected]        ' + Src + ' -> ' + Dst + ' (fetch first)')
    Else If (J And 15) = 5 Then ErrLn(' ! [rejected]        ' + Src + ' -> ' + Dst + ' (non-fast-forward)')
    Else If (J And 15) = 6 Then ErrLn(' ! [rejected]        ' + Src + ' -> ' + Dst + ' (already exists)')
    Else If (J And 3) = 2 Then
    Begin
      If Not Quiet1 Then ErrLn(' - [deleted]         ' + Dst);
      If IsRemoteName(Remote) And Not Dry Then DeleteRef('refs/remotes/' + Remote + '/' + Dst);
    End
    Else
    Begin
      If Not Quiet1 Then
      Begin
        If ShaIsZero(Upd.E^[K].Old) Then
        Begin
          If StartsWith(Copy(Upd.E^[K].Path, 1, 10), 'refs/tags/') Then ErrLn(' * [new tag]         ' + Src + ' -> ' + Dst)
          Else If StartsWith(Copy(Upd.E^[K].Path, 1, 11), 'refs/heads/') Then ErrLn(' * [new branch]      ' + Src + ' -> ' + Dst)
          Else ErrLn(' * [new reference]   ' + Upd.E^[K].Path + ' -> ' + Upd.E^[K].Path);
        End
        Else If (J And 1) <> 0 Then ErrLn(' + ' + Short(Upd.E^[K].Old) + '...' + Short(Upd.E^[K].Sha) + ' ' + Src + ' -> ' + Dst + ' (forced update)')
        Else ErrLn('   ' + Short(Upd.E^[K].Old) + '..' + Short(Upd.E^[K].Sha) + '  ' + Src + ' -> ' + Dst);
      End;
      If Not Dry And IsRemoteName(Remote) And StartsWith(Copy(Upd.E^[K].Path, 1, 11), 'refs/heads/') Then
      Begin
        If UpdateRef('refs/remotes/' + Remote + '/' + Dst, Upd.E^[K].Sha, 'update by push') Then ;
        If SetUp And (Pos('/', Src) = 0) And RefExists('refs/heads/' + Src) Then
        Begin
          CfgSetLocal('branch.' + Src + '.remote', Remote);
          CfgSetLocal('branch.' + Src + '.merge', 'refs/heads/' + Dst);
          OutLn('branch ''' + Src + ''' set up to track ''' + Remote + '/' + Dst + '''.');
        End;
      End;
    End;
  End;
  If Rej > 0 Then
  Begin
    ErrLn('error: failed to push some refs to ''' + TrShow + '''');
    If RejKind > 0 Then PushHints(RejKind);
    Quit(1);
  End;
  BufFree(Req); BufFree(Resp); BufFree(Pk);
End;

{ ---- git clone ---- }

Function CloneDirName(Const Url : String) : String;
Var S : String; K : LongInt;
Begin
  S := Url;
  While (S <> '') And ((S[Length(S)] = '/') Or (S[Length(S)] = '\')) Do Delete(S, Length(S), 1);
  If EndsWith(LowStr(S), '/.git') Or EndsWith(LowStr(S), '\.git') Then S := Copy(S, 1, Length(S) - 5);
  K := Length(S);
  While (K > 0) And (S[K] <> '/') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  S := Copy(S, K + 1, 255);
  If EndsWith(LowStr(S), '.git') Then S := Copy(S, 1, Length(S) - 4);
  If EndsWith(LowStr(S), '.bundle') Then S := Copy(S, 1, Length(S) - 7);
  CloneDirName := S;
End;

Procedure CmdClone;
Var I, K, Depth : LongInt; A, Url, Dir, Br, Origin, Err, Full, ShowUrl : String; Bare, NoCo, Quiet1, Mirror : Boolean;
    Wants, Tips : TShaList; Seen : TShaSet; H : TSha; E, F : TFlat; Only : TFlat;
Begin
  Bare := False; NoCo := False; Quiet1 := Quiet; Mirror := False; Depth := 0;
  Url := ''; Dir := ''; Br := ''; Origin := 'origin';
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If A = '--bare' Then Bare := True
    Else If A = '--mirror' Then
    Begin
      Bare := True; Mirror := True;
    End
    Else If (A = '-n') Or (A = '--no-checkout') Then NoCo := True
    Else If (A = '-q') Or (A = '--quiet') Then Quiet1 := True
    Else If ((A = '-b') Or (A = '--branch')) And (I + 1 < NArg) Then
    Begin
      Br := Arg[I + 1]; Inc(I);
    End
    Else If StartsWith(A, '--branch=') Then Br := Copy(A, 10, 255)
    Else If ((A = '-o') Or (A = '--origin')) And (I + 1 < NArg) Then
    Begin
      Origin := Arg[I + 1]; Inc(I);
    End
    Else If StartsWith(A, '--depth=') Then Depth := StrToIntDef(Copy(A, 9, 10), 0)
    Else If (A = '--depth') And (I + 1 < NArg) Then
    Begin
      Depth := StrToIntDef(Arg[I + 1], 0); Inc(I);
    End
    Else If (A = '--single-branch') Or (A = '--no-single-branch') Or (A = '-l') Or (A = '--local') Or (A = '--no-hardlinks') Or
            (A = '-s') Or (A = '--shared') Or (A = '--progress') Or (A = '-v') Or (A = '--verbose') Or StartsWith(A, '--recurse-submodules') Or
            (A = '--recursive') Or (A = '--no-tags') Or StartsWith(A, '--filter') Then
    Else If ((A = '-c') Or (A = '--config')) And (I + 1 < NArg) Then Inc(I)
    Else If (A <> '') And (A[1] = '-') Then
    Begin
      ErrLn('error: unknown option `' + Copy(A, 3, 255) + '''');
      ErrLn('usage: git clone [<options>] [--] <repo> [<dir>]'); Quit(129);
    End
    Else If Url = '' Then Url := A
    Else Dir := A;
    Inc(I);
  End;
  If Url = '' Then
  Begin
    ErrLn('fatal: You must specify a repository to clone.'); ErrLn('');
    ErrLn('usage: git clone [<options>] [--] <repo> [<dir>]'); Quit(129);
  End;
  If Dir = '' Then
  Begin
    Dir := CloneDirName(Url);
    If Bare Then Dir := Dir + '.git';
  End;
  ShowUrl := Url;
  If Not IsNetUrl(Url) Then
  Begin
    If Not DirExist(LocalUrlPath(Url)) And Not IsBundleFile(LocalUrlPath(Url)) Then
    Begin
      ErrLn('fatal: repository ''' + Url + ''' does not exist'); Quit(128);
    End;
    Url := SlashPath(LocalUrlPath(Url));
  End;
  A := AbsPath(Dir);
  If DirExist(A) And Not DirEmpty(A) Then
  Begin
    ErrLn('fatal: destination path ''' + Dir + ''' already exists and is not an empty directory.'); Quit(128);
  End;
  If Not Quiet1 Then
  Begin
    If Bare Then ErrLn('Cloning into bare repository ''' + Dir + '''...')
    Else ErrLn('Cloning into ''' + Dir + '''...');
  End;
  If Not TransOpen(Url, 'git-upload-pack', Err) Then
  Begin
    ErrLn('fatal: ' + Err); Quit(128);
  End;
  If Not DoInit(A, 'main', Bare, True) Then Quit(128);
  Prefix := '';
  CfgSetLocal('remote.' + Origin + '.url', Url);
  If Mirror Then
  Begin
    CfgSetLocal('remote.' + Origin + '.fetch', '+refs/*:refs/*');
    CfgSetLocal('remote.' + Origin + '.mirror', 'true');
  End
  Else If Not Bare Then CfgSetLocal('remote.' + Origin + '.fetch', '+refs/heads/*:refs/remotes/' + Origin + '/*');
  FillChar(Wants, SizeOf(Wants), 0); FillChar(Tips, SizeOf(Tips), 0);
  SetInit(Seen, 256);
  For I := 0 To RemRefs.N - 1 Do
    If StartsWith(RemRefs.Name[I], 'refs/heads/') Or StartsWith(RemRefs.Name[I], 'refs/tags/') Then
    Begin
      ListAdd(Tips, RemRefs.Sha[I]);
      If SetAdd(Seen, RemRefs.Sha[I]) And Not HasObject(RemRefs.Sha[I]) Then ListAdd(Wants, RemRefs.Sha[I]);
    End;
  SetFree(Seen);
  If Not TransFetch(Wants, Depth) Then
  Begin
    RemClose;
    ErrLn('fatal: ' + GitErr); Quit(128);
  End;
  RemClose;
  If Depth > 0 Then WriteShallow(Tips);
  CredStore(Url);
  For I := 0 To RemRefs.N - 1 Do
  Begin
    Full := RemRefs.Name[I];
    If Not HasObject(RemRefs.Sha[I]) Then Continue;
    If StartsWith(Full, 'refs/heads/') Then
    Begin
      If Bare Then
      Begin
        If RefWrite(Full, RemRefs.Sha[I]) Then ;
      End
      Else If RefWrite('refs/remotes/' + Origin + '/' + Copy(Full, 12, 255), RemRefs.Sha[I]) Then ;
    End
    Else If StartsWith(Full, 'refs/tags/') Then
      If RefWrite(Full, RemRefs.Sha[I]) Then ;
  End;
  { branche a extraire }
  If Br <> '' Then
  Begin
    If Not RemOld('refs/heads/' + Br, H) Then
    Begin
      If RemOld('refs/tags/' + Br, H) Then Full := 'refs/tags/' + Br
      Else
      Begin
        ErrLn('warning: Could not find remote branch ' + Br + ' to clone.');
        ErrLn('fatal: Remote branch ' + Br + ' not found in upstream ' + Origin); Quit(128);
      End;
    End
    Else Full := 'refs/heads/' + Br;
  End
  Else
  Begin
    Full := RemHead;
    If (Full = '') Or Not RemOld(Full, H) Then
    Begin
      Full := '';
      For I := 0 To RemRefs.N - 1 Do
        If (Full = '') And StartsWith(RemRefs.Name[I], 'refs/heads/') Then
        Begin
          Full := RemRefs.Name[I]; H := RemRefs.Sha[I];
        End;
    End;
  End;
  If Full = '' Then
  Begin
    ErrLn('warning: You appear to have cloned an empty repository.');
    Exit;
  End;
  If Not Bare And (RemHead <> '') Then
    If FileSaveStr(GitPath('refs/remotes/' + Origin + '/HEAD'), 'ref: refs/remotes/' + Origin + '/' + Copy(RemHead, 12, 255) + #10) Then ;
  If StartsWith(Full, 'refs/tags/') Then
  Begin
    If FileSaveStr(GitPath('HEAD'), ShaHex(H) + #10) Then ;
  End
  Else
  Begin
    SetHead(Full);
    If Not Bare Then
    Begin
      If Not UpdateRef(Full, H, 'clone: from ' + UrlNoCred(Url)) Then ;
      CfgSetLocal('branch.' + Copy(Full, 12, 255) + '.remote', Origin);
      CfgSetLocal('branch.' + Copy(Full, 12, 255) + '.merge', Full);
    End;
  End;
  If Not Bare And Not NoCo Then
  Begin
    FlatInit(E); FlatInit(F);
    FlatOf(H, F);
    IdxLoaded := True; Idx.N := 0; IdxDirty := True;
    If Not SwitchTrees(E, F, True, 'checkout') Then Quit(128);
    IdxSave;
  End;
  If (TrKind = 1) And Not Quiet1 Then ErrLn('done.');
End;

{ ---- git pull ---- }

{ URL telle que git l'ecrit dans FETCH_HEAD : sans / ni .git final }
Function FhUrl(Const U : String) : String;
Var R : String;
Begin
  R := U;
  While (R <> '') And (R[Length(R)] = '/') Do Delete(R, Length(R), 1);
  If EndsWith(R, '.git') Then Delete(R, Length(R) - 3, 4);
  FhUrl := R;
End;

Function PullTarget : String;
Var B : TBuf; P : LongInt; S, R : String;
Begin
  R := '';
  BufInit(B);
  If FileLoad(GitPath('FETCH_HEAD'), B) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do
      If (Pos(#9'not-for-merge'#9, S) = 0) And (Length(S) > 40) Then
      Begin
        R := S; Break;
      End;
  End;
  BufFree(B);
  PullTarget := R;
End;

Procedure CmdPull;
Var I, K, Depth : LongInt; A, Remote, Br, Up, Url, Msg : String; Rebase, Quiet1, FfOnly, NoFf, Squash, NoCommit, Explicit, Chosen : Boolean;
    Only : TFlat; H, X : TSha; Mode : String;
Begin
  NeedWork;
  Remote := ''; Br := ''; Depth := 0; Quiet1 := Quiet;
  Mode := CfgS('pull.rebase', 'false');
  Rebase := (Mode = 'true') Or (Mode = 'merges') Or (Mode = 'interactive');
  FfOnly := CfgB('pull.ff', False) And (CfgS('pull.ff', '') = 'only');
  NoFf := False; Squash := False; NoCommit := False;
  Chosen := (CfgS('pull.rebase', '') <> '') Or (CfgS('pull.ff', '') <> '');
  FlatInit(Only);
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If (A = '-r') Or (A = '--rebase') Or (A = '--rebase=true') Or (A = '--no-rebase') Or (A = '--rebase=false') Or
       (A = '--ff-only') Or (A = '--no-ff') Or (A = '--ff') Or (A = '--squash') Then Chosen := True;
    If (A = '-r') Or (A = '--rebase') Or (A = '--rebase=true') Then Rebase := True
    Else If (A = '--no-rebase') Or (A = '--rebase=false') Then Rebase := False
    Else If A = '--ff-only' Then FfOnly := True
    Else If A = '--no-ff' Then NoFf := True
    Else If A = '--squash' Then Squash := True
    Else If A = '--no-commit' Then NoCommit := True
    Else If (A = '-q') Or (A = '--quiet') Then Quiet1 := True
    Else If StartsWith(A, '--depth=') Then Depth := StrToIntDef(Copy(A, 9, 10), 0)
    Else If (A = '-v') Or (A = '--ff') Or (A = '--no-edit') Or (A = '--progress') Or (A = '--autostash') Or (A = '--no-autostash') Or
            (A = '--tags') Or (A = '-t') Or (A = '--prune') Or (A = '-p') Or (A = '--allow-unrelated-histories') Then
    Else If (A <> '') And (A[1] = '-') Then
    Begin
      ErrLn('error: unknown option `' + Copy(A, 3, 255) + '''');
      ErrLn('usage: git pull [<options>] [<repository> [<refspec>...]]'); Quit(129);
    End
    Else If Remote = '' Then Remote := A
    Else If Br = '' Then Br := A;
  End;
  Explicit := Br <> '';
  If HeadBranch = '' Then
  Begin
    If (Br = '') Then
    Begin
      ErrLn('You are not currently on a branch.');
      ErrLn('Please specify which branch you want to merge with.');
      ErrLn('See git-pull(1) for details.');
      ErrLn('');
      ErrLn('    git pull <remote> <branch>');
      ErrLn('');
      Quit(1);
    End;
  End;
  If Br = '' Then
  Begin
    Up := CfgS('branch.' + HeadBranch + '.merge', '');
    If (Remote = '') Then Remote := CfgS('branch.' + HeadBranch + '.remote', '');
    If (Up = '') Then
    Begin
      If Remote = '' Then Remote := 'origin';
      ErrLn('There is no tracking information for the current branch.');
      ErrLn('Please specify which branch you want to merge with.');
      ErrLn('See git-pull(1) for details.');
      ErrLn('');
      ErrLn('    git pull <remote> <branch>');
      ErrLn('');
      ErrLn('If you wish to set tracking information for this branch you can do so with:');
      ErrLn('');
      ErrLn('    git branch --set-upstream-to=' + Remote + '/<branch> ' + HeadBranch);
      ErrLn('');
      Quit(1);
    End;
    Br := Up;
    If StartsWith(Br, 'refs/heads/') Then Br := Copy(Br, 12, 255);
  End;
  If Remote = '' Then Remote := DefaultRemote;
  If Explicit Then K := FlatAdd(Only, Br);
  If Not FetchOne(Remote, Only, Depth, False, False, False, Quiet1) Then Quit(1);
  { cible : premiere ligne de FETCH_HEAD sans not-for-merge }
  Url := PullTarget;
  If Not ShaParse(Copy(Url, 1, 40), H) Then Die('no candidates for merging among the refs that you just fetched.');
  If Not IsRemoteName(Remote) Then Url := Remote Else Url := FhUrl(TrShow);
  If Not IsRemoteName(Remote) Then Msg := 'Merge branch ''' + Br + ''' of ' + Url
  Else Msg := 'Merge branch ''' + Br + ''' of ' + Url;
  { git 2.27+ : branches divergentes sans choix explicite }
  If Not Chosen And RefRead('HEAD', X) And Not IsAncestor(X, H) And Not IsAncestor(H, X) Then
  Begin
    ErrLn('hint: You have divergent branches and need to specify how to reconcile them.');
    ErrLn('hint: You can do so by running one of the following commands sometime before');
    ErrLn('hint: your next pull:');
    ErrLn('hint:');
    ErrLn('hint:   git config pull.rebase false  # merge');
    ErrLn('hint:   git config pull.rebase true   # rebase');
    ErrLn('hint:   git config pull.ff only       # fast-forward only');
    ErrLn('hint:');
    ErrLn('hint: You can replace "git config" with "git config --global" to set a default');
    ErrLn('hint: preference for all repositories. You can also pass --rebase, --no-rebase,');
    ErrLn('hint: or --ff-only on the command line to override the configured default per');
    ErrLn('hint: invocation.');
    ErrLn('fatal: Need to specify how to reconcile divergent branches.');
    Quit(128);
  End;
  If Rebase Then
  Begin
    Arg[0] := 'rebase'; Arg[1] := ShaHex(H); NArg := 2;
    If Quiet1 Then
    Begin
      Arg[2] := '-q'; NArg := 3;
    End;
    CmdRebase;
    Exit;
  End;
  NArg := 1; Arg[0] := 'merge';
  If FfOnly Then
  Begin
    Arg[NArg] := '--ff-only'; Inc(NArg);
  End;
  If NoFf Then
  Begin
    Arg[NArg] := '--no-ff'; Inc(NArg);
  End;
  If Squash Then
  Begin
    Arg[NArg] := '--squash'; Inc(NArg);
  End;
  If NoCommit Then
  Begin
    Arg[NArg] := '--no-commit'; Inc(NArg);
  End;
  If Quiet1 Then
  Begin
    Arg[NArg] := '-q'; Inc(NArg);
  End;
  Arg[NArg] := '-m'; Arg[NArg + 1] := Msg; Arg[NArg + 2] := ShaHex(H); NArg := NArg + 3;
  CmdMerge;
End;

{ ---- git remote ---- }

Procedure CmdRemote;
Var I, K : LongInt; Sub, A, Nm, Url, Err : String; Verbose, Fetch1 : Boolean; L : TFlat; Only : TFlat;
Begin
  NeedRepo;
  Verbose := False;
  I := 1;
  While (I < NArg) And ((Arg[I] = '-v') Or (Arg[I] = '--verbose')) Do
  Begin
    Verbose := True; Inc(I);
  End;
  FlatInit(L); FlatInit(Only);
  RemoteNames(L);
  If I >= NArg Then
  Begin
    For K := 0 To L.N - 1 Do
      If Verbose Then
      Begin
        Url := CfgS('remote.' + L.E^[K].Path + '.url', '');
        OutLn(L.E^[K].Path + #9 + Url + ' (fetch)');
        OutLn(L.E^[K].Path + #9 + CfgS('remote.' + L.E^[K].Path + '.pushurl', Url) + ' (push)');
      End
      Else OutLn(L.E^[K].Path);
    Exit;
  End;
  Sub := Arg[I]; Inc(I);
  If Sub = 'add' Then
  Begin
    Fetch1 := False; Nm := ''; Url := '';
    While I < NArg Do
    Begin
      A := Arg[I];
      If A = '-f' Then Fetch1 := True
      Else If (A = '-t') Or (A = '-m') Then Inc(I)
      Else If (A = '--tags') Or (A = '--no-tags') Then
      Else If Nm = '' Then Nm := A
      Else Url := A;
      Inc(I);
    End;
    If Url = '' Then
    Begin
      ErrLn('usage: git remote add [<options>] <name> <url>'); Quit(129);
    End;
    If FlatFind(L, Nm) >= 0 Then Die('remote ' + Nm + ' already exists.');
    If Not ValidRefName('refs/remotes/' + Nm) Then Die('''' + Nm + ''' is not a valid remote name');
    CfgSetLocal('remote.' + Nm + '.url', Url);
    CfgSetLocal('remote.' + Nm + '.fetch', '+refs/heads/*:refs/remotes/' + Nm + '/*');
    If Fetch1 Then If FetchOne(Nm, Only, 0, False, False, False, Quiet) Then ;
    Exit;
  End;
  If (Sub = 'remove') Or (Sub = 'rm') Then
  Begin
    If I >= NArg Then Die('usage: git remote remove <name>');
    Nm := Arg[I];
    If FlatFind(L, Nm) < 0 Then
    Begin
      ErrLn('error: No such remote: ''' + Nm + ''''); Quit(2);
    End;
    If CfgSection(LocalCfg, 'remote.' + Nm, '') Then ;
    RefsList(RefsT, 'refs/remotes/' + Nm + '/');
    For K := 0 To RefsT.N - 1 Do DeleteRef(RefsT.Name[K]);
    FileDel(GitPath('refs/remotes/' + Nm + '/HEAD'));
    RmEmptyDirs('');
    { branches qui suivaient ce distant }
    For K := CfgN - 1 DownTo 0 Do
      If StartsWith(CfgK[K], 'branch.') And EndsWith(CfgK[K], '.remote') And (CfgV[K] = Nm) Then
      Begin
        A := Copy(CfgK[K], 8, Length(CfgK[K]) - 14);
        CfgUnsetLocal('branch.' + A + '.remote'); CfgUnsetLocal('branch.' + A + '.merge');
      End;
    CfgReload;
    Exit;
  End;
  If Sub = 'rename' Then
  Begin
    If I + 1 >= NArg Then Die('usage: git remote rename <old> <new>');
    Nm := Arg[I]; A := Arg[I + 1];
    If FlatFind(L, Nm) < 0 Then
    Begin
      ErrLn('error: No such remote: ''' + Nm + ''''); Quit(2);
    End;
    If FlatFind(L, A) >= 0 Then Die('remote ' + A + ' already exists.');
    If CfgSection(LocalCfg, 'remote.' + Nm, 'remote.' + A) Then ;
    CfgReload;
    CfgSetLocal('remote.' + A + '.fetch', '+refs/heads/*:refs/remotes/' + A + '/*');
    RefsList(RefsT, 'refs/remotes/' + Nm + '/');
    For K := 0 To RefsT.N - 1 Do
    Begin
      If RefWrite('refs/remotes/' + A + '/' + Copy(RefsT.Name[K], Length(Nm) + 15, 255), RefsT.Sha[K]) Then ;
      DeleteRef(RefsT.Name[K]);
    End;
    If FileExist(GitPath('refs/remotes/' + Nm + '/HEAD')) Then
    Begin
      Url := FileFirst(GitPath('refs/remotes/' + Nm + '/HEAD'));
      FileDel(GitPath('refs/remotes/' + Nm + '/HEAD'));
      If FileSaveStr(GitPath('refs/remotes/' + A + '/HEAD'), ReplaceAll(Url, 'refs/remotes/' + Nm + '/', 'refs/remotes/' + A + '/') + #10) Then ;
    End;
    For K := CfgN - 1 DownTo 0 Do
      If StartsWith(CfgK[K], 'branch.') And EndsWith(CfgK[K], '.remote') And (CfgV[K] = Nm) Then
        CfgSetLocal(Copy(CfgK[K], 1, 255), A);
    RmEmptyDirs('');
    Exit;
  End;
  If Sub = 'get-url' Then
  Begin
    While (I < NArg) And (Arg[I][1] = '-') Do Inc(I);
    If I >= NArg Then Die('usage: git remote get-url <name>');
    Nm := Arg[I];
    If FlatFind(L, Nm) < 0 Then
    Begin
      ErrLn('error: No such remote ''' + Nm + ''''); Quit(2);
    End;
    OutLn(CfgS('remote.' + Nm + '.url', ''));
    Exit;
  End;
  If Sub = 'set-url' Then
  Begin
    Verbose := False;
    While (I < NArg) And (Arg[I][1] = '-') Do
    Begin
      If Arg[I] = '--push' Then Verbose := True;
      Inc(I);
    End;
    If I + 1 >= NArg Then Die('usage: git remote set-url <name> <newurl>');
    Nm := Arg[I];
    If FlatFind(L, Nm) < 0 Then
    Begin
      ErrLn('error: No such remote ''' + Nm + ''''); Quit(2);
    End;
    If Verbose Then CfgSetLocal('remote.' + Nm + '.pushurl', Arg[I + 1]) Else CfgSetLocal('remote.' + Nm + '.url', Arg[I + 1]);
    Exit;
  End;
  If Sub = 'set-head' Then
  Begin
    If I + 1 >= NArg Then Die('usage: git remote set-head <name> (-a | -d | <branch>)');
    Nm := Arg[I]; A := Arg[I + 1];
    If (A = '-d') Or (A = '--delete') Then FileDel(GitPath('refs/remotes/' + Nm + '/HEAD'))
    Else
    Begin
      If (A = '-a') Or (A = '--auto') Then
      Begin
        If Not TransOpen(RemoteUrlOf(Nm), 'git-upload-pack', Err) Then Die(Err);
        RemClose;
        A := Copy(RemHead, 12, 255);
      End;
      If Not RefExists('refs/remotes/' + Nm + '/' + A) Then Die('Not a valid ref: refs/remotes/' + Nm + '/' + A);
      If FileSaveStr(GitPath('refs/remotes/' + Nm + '/HEAD'), 'ref: refs/remotes/' + Nm + '/' + A + #10) Then ;
      OutLn(Nm + '/HEAD set to ' + A);
    End;
    Exit;
  End;
  If (Sub = 'prune') Or (Sub = 'update') Then
  Begin
    While I < NArg Do
    Begin
      If Arg[I][1] <> '-' Then If FetchOne(Arg[I], Only, 0, False, False, Sub = 'prune', Quiet) Then ;
      Inc(I);
    End;
    If (Sub = 'update') And (NArg = 2) Then
      For K := 0 To L.N - 1 Do If FetchOne(L.E^[K].Path, Only, 0, False, False, False, Quiet) Then ;
    Exit;
  End;
  If Sub = 'show' Then
  Begin
    If I >= NArg Then
    Begin
      For K := 0 To L.N - 1 Do OutLn(L.E^[K].Path);
      Exit;
    End;
    Nm := Arg[I];
    If FlatFind(L, Nm) < 0 Then
    Begin
      ErrLn('error: No such remote ''' + Nm + ''''); Quit(2);
    End;
    Url := CfgS('remote.' + Nm + '.url', '');
    OutLn('* remote ' + Nm);
    OutLn('  Fetch URL: ' + Url);
    OutLn('  Push  URL: ' + CfgS('remote.' + Nm + '.pushurl', Url));
    If TransOpen(Url, 'git-upload-pack', Err) Then
    Begin
      RemClose;
      If RemHead <> '' Then OutLn('  HEAD branch: ' + Copy(RemHead, 12, 255)) Else OutLn('  HEAD branch: (unknown)');
      OutLn('  Remote branches:');
      For K := 0 To RemRefs.N - 1 Do
        If StartsWith(RemRefs.Name[K], 'refs/heads/') Then
        Begin
          A := Copy(RemRefs.Name[K], 12, 255);
          If RefExists('refs/remotes/' + Nm + '/' + A) Then OutLn('    ' + PadR(A, 20) + ' tracked')
          Else OutLn('    ' + PadR(A, 20) + ' new (next fetch will store in remotes/' + Nm + ')');
        End;
    End
    Else OutLn('  HEAD branch: (unknown)');
    Exit;
  End;
  ErrLn('error: unknown subcommand: `' + Sub + '''');
  Quit(129);
End;

{ ==================================================================== }
{ Entretien : gc, repack, prune, pack-refs, count-objects, fsck         }
{ ==================================================================== }

{ empreintes d'un index de pack v2 (.idx) }
Procedure IdxShas(Const Path : String; Var L : TShaList);
Var B : TBuf; N, I : LongInt; H : TSha;
Begin
  BufInit(B);
  If FileLoad(Path, B) And (B.N > 1032) And (B.P^[0] = $FF) And (B.P^[1] = $74) Then
  Begin
    N := BE32(B, 8 + 255 * 4);
    For I := 0 To N - 1 Do
      If 1032 + I * 20 + 20 <= B.N Then
      Begin
        ShaFrom(B, 1032 + I * 20, H); ListAdd(L, H);
      End;
  End;
  BufFree(B);
End;

{ objets libres : liste et taille totale }
Procedure LooseList(Var L : TShaList; Var Size : LongInt);
Var D, F : TFlat; I, J : LongInt; H : TSha; S : String;
Begin
  FlatInit(D); FlatInit(F);
  Size := 0;
  DirList(ComDir + '\objects', D, False);
  For I := 0 To D.N - 1 Do
    If (D.E^[I].Mode <> 0) And (Length(D.E^[I].Path) = 2) Then
    Begin
      F.N := 0;
      DirList(ComDir + '\objects\' + D.E^[I].Path, F, False);
      For J := 0 To F.N - 1 Do
      Begin
        S := LowStr(D.E^[I].Path + F.E^[J].Path);
        If (Length(S) = 40) And ShaParse(S, H) Then
        Begin
          ListAdd(L, H); Size := Size + F.E^[J].Size;
        End;
      End;
    End;
  FlatFree(D); FlatFree(F);
End;

{ fichiers .idx des packs }
Procedure PackFiles(Var F : TFlat);
Var L : TFlat; I, K : LongInt;
Begin
  F.N := 0;
  FlatInit(L);
  DirList(ComDir + '\objects\pack', L, False);
  For I := 0 To L.N - 1 Do
    If EndsWith(LowStr(L.E^[I].Path), '.idx') Then
    Begin
      K := FlatAdd(F, ComDir + '\objects\pack\' + L.E^[I].Path);
      F.E^[K].Size := L.E^[I].Size;
    End;
  FlatFree(L);
End;

{ toutes les extremites : references, HEAD, journaux, index }
Procedure AllTips(Var Tips : TShaList; Var Extra : TShaList);
Var I, J : LongInt; H : TSha;
Begin
  RefsList(RefsT, 'refs/');
  For I := 0 To RefsT.N - 1 Do ListAdd(Tips, RefsT.Sha[I]);
  If RefRead('HEAD', H) Then ListAdd(Tips, H);
  For I := 0 To RefsT.N - 1 Do
  Begin
    RlLoad(RefsT.Name[I]);
    For J := 0 To RlN - 1 Do
      If Not ShaIsZero(Rl^[J].New) And HasObject(Rl^[J].New) Then ListAdd(Tips, Rl^[J].New);
  End;
  RlLoad('HEAD');
  For J := 0 To RlN - 1 Do
    If Not ShaIsZero(Rl^[J].New) And HasObject(Rl^[J].New) Then ListAdd(Tips, Rl^[J].New);
  If (WorkDir <> '') Or FileExist(GitPath('index')) Then
  Begin
    IdxLoad;
    For I := 0 To Idx.N - 1 Do
      If (Idx.E^[I].Mode <> $E000) And HasObject(Idx.E^[I].Sha) Then ListAdd(Extra, Idx.E^[I].Sha);
  End;
End;

Procedure ReachableSet(Var S : TShaSet; Var L : TShaList);
Var Tips, Extra, Bases : TShaList; I : LongInt;
Begin
  FillChar(Tips, SizeOf(Tips), 0); FillChar(Extra, SizeOf(Extra), 0); FillChar(Bases, SizeOf(Bases), 0);
  AllTips(Tips, Extra);
  CollectObjects(Tips, Bases, L);
  For I := 0 To L.N - 1 Do If SetAdd(S, L.H^[I]) Then ;
  For I := 0 To Extra.N - 1 Do
    If SetAdd(S, Extra.H^[I]) Then ListAdd(L, Extra.H^[I]);
  ListFree(Tips); ListFree(Extra); ListFree(Bases);
End;

Procedure PackRefs(All : Boolean);
Var B : TBuf; I : LongInt; H : TSha; Nm : String;
Begin
  RefsList(RefsT, 'refs/');
  BufInit(B);
  BufStr(B, '# pack-refs with: peeled fully-peeled sorted ' + #10);
  For I := 0 To RefsT.N - 1 Do
  Begin
    Nm := RefsT.Name[I];
    If Not All And Not StartsWith(Nm, 'refs/tags/') Then Continue;
    If StartsWith(Nm, 'refs/stash') Or StartsWith(Nm, 'refs/bisect/') Then Continue;
    BufStr(B, ShaHex(RefsT.Sha[I]) + ' ' + Nm + #10);
    If ObjType(RefsT.Sha[I]) = OtTag Then
    Begin
      H := RefsT.Sha[I];
      If Peel(H) > 0 Then BufStr(B, '^' + ShaHex(H) + #10);
    End;
  End;
  { les references deja tassees et non reecrites sont conservees par RefsList }
  If FileSave(ComDir + '\packed-refs', B, 0, B.N) Then
    For I := 0 To RefsT.N - 1 Do
    Begin
      Nm := RefsT.Name[I];
      If Not All And Not StartsWith(Nm, 'refs/tags/') Then Continue;
      If StartsWith(Nm, 'refs/stash') Or StartsWith(Nm, 'refs/bisect/') Then Continue;
      FileDel(ComDir + '\' + OsPath(Nm));
    End;
  RmEmptyRefDirs;
  BufFree(B);
End;

Procedure RmEmptyRefDirs;
Var L : TFlat; I : LongInt;
Begin
  FlatInit(L);
  DirList(ComDir + '\refs\heads', L, False);
  For I := 0 To L.N - 1 Do
    If L.E^[I].Mode <> 0 Then Dummy0 := DosDeleteDir(FZa(ComDir + '\refs\heads\' + L.E^[I].Path));
  L.N := 0;
  DirList(ComDir + '\refs\tags', L, False);
  For I := 0 To L.N - 1 Do
    If L.E^[I].Mode <> 0 Then Dummy0 := DosDeleteDir(FZa(ComDir + '\refs\tags\' + L.E^[I].Path));
  FlatFree(L);
End;

{ reconditionne tous les objets accessibles dans un seul pack }
Function Repack(Quiet1, Prune : Boolean) : Boolean;
Var S : TShaSet; L, Loose, Old : TShaList; P : TBuf; Nm : String; PF0, PF1 : TFlat; I, J, Sz, NewCnt : LongInt; AllIn : Boolean;
Begin
  Repack := False;
  SetInit(S, 4096);
  FillChar(L, SizeOf(L), 0); FillChar(Loose, SizeOf(Loose), 0); FillChar(Old, SizeOf(Old), 0);
  ReachableSet(S, L);
  If Not Quiet1 Then ErrLn('Enumerating objects: ' + IStr(L.N) + ', done.');
  FlatInit(PF0); FlatInit(PF1);
  PackFiles(PF0);
  If L.N > 0 Then
  Begin
    BufInit(P);
    If Not BuildPack(L, P) Then
    Begin
      ErrLn('fatal: ' + GitErr); Exit;
    End;
    Nm := TmpPath('gc.pack');
    If Not FileSave(Nm, P, 0, P.N) Then Exit;
    BufFree(P);
    If Not IndexPackFile(Nm) Then
    Begin
      FileDel(Nm); ErrLn('fatal: ' + GitErr); Exit;
    End;
    FileDel(Nm);
    If Not Quiet1 Then
    Begin
      ErrLn('Counting objects: 100% (' + IStr(L.N) + '/' + IStr(L.N) + '), done.');
      ErrLn('Writing objects: 100% (' + IStr(L.N) + '/' + IStr(L.N) + '), done.');
      ErrLn('Total ' + IStr(L.N) + ' (delta 0), reused 0 (delta 0), pack-reused 0');
    End;
  End;
  PackFiles(PF1);
  { ferme les packs ouverts avant d'en supprimer }
  For I := 0 To PackN - 1 Do PackFree(I);
  PackN := 0; PacksRead := False;
  DcClear;
  { anciens packs entierement contenus dans le nouveau (qui porte un autre nom) }
  NewCnt := 0;
  For I := 0 To PF1.N - 1 Do If FlatFind(PF0, PF1.E^[I].Path) < 0 Then Inc(NewCnt);
  If NewCnt > 0 Then
    For I := 0 To PF0.N - 1 Do
    Begin
      Old.N := 0;
      IdxShas(PF0.E^[I].Path, Old);
      AllIn := True;
      For J := 0 To Old.N - 1 Do If Not SetHas(S, Old.H^[J]) Then AllIn := False;
      If AllIn Or Prune Then
      Begin
        Nm := Copy(PF0.E^[I].Path, 1, Length(PF0.E^[I].Path) - 4);
        FileDel(Nm + '.idx'); FileDel(Nm + '.pack');
      End;
    End;
  { objets libres desormais dans le pack (ou inaccessibles avec --prune) }
  LooseList(Loose, Sz);
  For I := 0 To Loose.N - 1 Do
    If SetHas(S, Loose.H^[I]) Or Prune Then FileDel(ObjPath(Loose.H^[I]));
  RmEmptyObjDirs;
  ListFree(L); ListFree(Loose); ListFree(Old); SetFree(S);
  Repack := True;
End;

Procedure RmEmptyObjDirs;
Var D, F : TFlat; I : LongInt;
Begin
  FlatInit(D); FlatInit(F);
  DirList(ComDir + '\objects', D, False);
  For I := 0 To D.N - 1 Do
    If (D.E^[I].Mode <> 0) And (Length(D.E^[I].Path) = 2) Then
    Begin
      F.N := 0;
      DirList(ComDir + '\objects\' + D.E^[I].Path, F, False);
      If F.N = 0 Then Dummy0 := DosDeleteDir(FZa(ComDir + '\objects\' + D.E^[I].Path));
    End;
  FlatFree(D); FlatFree(F);
End;

Procedure CmdGc;
Var I : LongInt; A : String; Quiet1, Prune : Boolean;
Begin
  NeedRepo;
  Quiet1 := Quiet; Prune := False;
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If (A = '-q') Or (A = '--quiet') Then Quiet1 := True
    Else If (A = '--prune=now') Or (A = '--prune=all') Then Prune := True
    Else If (A = '--aggressive') Or (A = '--auto') Or StartsWith(A, '--prune') Or (A = '--no-prune') Or (A = '--force') Or (A = '--keep-largest-pack') Then
    Else
    Begin
      ErrLn('error: unknown option `' + Copy(A, 3, 255) + '''');
      ErrLn('usage: git gc [<options>]'); Quit(129);
    End;
  End;
  If (NArg > 1) And (Arg[1] = '--auto') Then Exit;
  PackRefs(True);
  If Not Repack(Quiet1, Prune) Then Quit(1);
  If FileExist(GitPath('gc.log')) Then FileDel(GitPath('gc.log'));
End;

Procedure CmdRepack;
Var I : LongInt; Q : Boolean;
Begin
  NeedRepo;
  Q := Quiet;
  For I := 1 To NArg - 1 Do If (Arg[I] = '-q') Or (Arg[I] = '--quiet') Then Q := True;
  If Not Repack(Q, False) Then Quit(1);
End;

Procedure CmdPackRefs;
Var I : LongInt; All : Boolean;
Begin
  NeedRepo;
  All := False;
  For I := 1 To NArg - 1 Do If Arg[I] = '--all' Then All := True;
  PackRefs(All);
End;

Procedure CmdPrune;
Var I, T, Sz : LongInt; S : TShaSet; L, Loose : TShaList; Dry, Verbose : Boolean;
Begin
  NeedRepo;
  Dry := False; Verbose := False;
  For I := 1 To NArg - 1 Do
  Begin
    If (Arg[I] = '-n') Or (Arg[I] = '--dry-run') Then Dry := True;
    If (Arg[I] = '-v') Or (Arg[I] = '--verbose') Then Verbose := True;
  End;
  SetInit(S, 4096);
  FillChar(L, SizeOf(L), 0); FillChar(Loose, SizeOf(Loose), 0);
  ReachableSet(S, L);
  LooseList(Loose, Sz);
  For I := 0 To Loose.N - 1 Do
    If Not SetHas(S, Loose.H^[I]) Then
    Begin
      If Dry Or Verbose Then OutLn(ShaHex(Loose.H^[I]) + ' ' + TypeName(ObjType(Loose.H^[I])));
      If Not Dry Then FileDel(ObjPath(Loose.H^[I]));
    End;
  If Not Dry Then RmEmptyObjDirs;
End;

Function KiB(N : LongInt) : String;
Begin
  KiB := IStr((N + 1023) Div 1024);
End;

Procedure CmdCountObjects;
Var I, Sz, InPack, SzPack, Packable : LongInt; V : Boolean; L, P : TShaList; F : TFlat; S : TShaSet;
Begin
  NeedRepo;
  V := False;
  For I := 1 To NArg - 1 Do If (Arg[I] = '-v') Or (Arg[I] = '--verbose') Then V := True;
  FillChar(L, SizeOf(L), 0); FillChar(P, SizeOf(P), 0);
  LooseList(L, Sz);
  If Not V Then
  Begin
    OutLn(IStr(L.N) + ' objects, ' + IStr(Sz Div 1024) + ' kilobytes'); Exit;
  End;
  FlatInit(F);
  PackFiles(F);
  SzPack := 0;
  For I := 0 To F.N - 1 Do
  Begin
    IdxShas(F.E^[I].Path, P);
    SzPack := SzPack + F.E^[I].Size + FSizeOf(Copy(F.E^[I].Path, 1, Length(F.E^[I].Path) - 4) + '.pack');
  End;
  InPack := P.N;
  SetInit(S, P.N * 2 + 16);
  For I := 0 To P.N - 1 Do If SetAdd(S, P.H^[I]) Then ;
  Packable := 0;
  For I := 0 To L.N - 1 Do If SetHas(S, L.H^[I]) Then Inc(Packable);
  OutLn('count: ' + IStr(L.N));
  OutLn('size: ' + IStr(Sz Div 1024));
  OutLn('in-pack: ' + IStr(InPack));
  OutLn('packs: ' + IStr(F.N));
  OutLn('size-pack: ' + IStr(SzPack Div 1024));
  OutLn('prune-packable: ' + IStr(Packable));
  OutLn('garbage: 0');
  OutLn('size-garbage: 0');
End;

Function FSizeOf(Const P : String) : LongInt;
Var H : LongInt;
Begin
  FSizeOf := 0;
  H := FOpenR(P);
  If H < 0 Then Exit;
  FSizeOf := FSize(H);
  FClose(H);
End;

{ objets cites par un objet (commit, arbre, etiquette) }
Procedure ObjRefs(Const H : TSha; T : LongInt; Var D : TBuf; Var Out1 : TShaList);
Var P, Q : LongInt; S : TSha; Md, Line : String; K : LongInt;
Begin
  If T = OtTree Then
  Begin
    P := 0;
    While P < D.N Do
    Begin
      Q := P;
      While (Q < D.N) And (D.P^[Q] <> 32) Do Inc(Q);
      Md := BufStrAt(D, P, Q - P);
      While (Q < D.N) And (D.P^[Q] <> 0) Do Inc(Q);
      If Q + 21 > D.N Then Break;
      ShaFrom(D, Q + 1, S);
      P := Q + 21;
      If Md <> '160000' Then ListAdd(Out1, S);
    End;
  End
  Else If (T = OtCommit) Or (T = OtTag) Then
  Begin
    P := 0;
    While BufLine(D, P, Line) Do
    Begin
      If Line = '' Then Break;
      If (StartsWith(Line, 'tree ') Or StartsWith(Line, 'parent ') Or StartsWith(Line, 'object ')) Then
      Begin
        K := Pos(' ', Line);
        If ShaParse(Copy(Line, K + 1, 40), S) Then ListAdd(Out1, S);
      End;
    End;
  End;
End;

Procedure CmdFsck;
Var I, J, T, Sz, Err, Unr : LongInt; Loose, All, Q, R : TShaList; Seen, Refd, LooseS : TShaSet; D : TBuf; H, X : TSha;
    F : TFlat; NoDangling, Unreach, Verbose : Boolean;
Begin
  NeedRepo;
  NoDangling := False; Unreach := False; Verbose := False;
  For I := 1 To NArg - 1 Do
  Begin
    If Arg[I] = '--no-dangling' Then NoDangling := True;
    If Arg[I] = '--unreachable' Then Unreach := True;
    If (Arg[I] = '-v') Or (Arg[I] = '--verbose') Then Verbose := True;
  End;
  Err := 0;
  BufInit(D);
  FillChar(Loose, SizeOf(Loose), 0); FillChar(Q, SizeOf(Q), 0); FillChar(R, SizeOf(R), 0); FillChar(All, SizeOf(All), 0);
  LooseList(Loose, Sz);
  SetInit(LooseS, Loose.N * 2 + 16);
  { 1. integrite des objets libres }
  For I := 0 To Loose.N - 1 Do
  Begin
    If SetAdd(LooseS, Loose.H^[I]) Then ;
    D.N := 0;
    If Not ReadObject(Loose.H^[I], T, D) Then
    Begin
      ErrLn('error: ' + ShaHex(Loose.H^[I]) + ': object corrupt or missing: ' + SlashPath(ObjPath(Loose.H^[I])));
      Err := Err Or 1; Continue;
    End;
    ObjHash(T, D, 0, D.N, X);
    If Not ShaEq(X, Loose.H^[I]) Then
    Begin
      ErrLn('error: hash mismatch for ' + SlashPath(ObjPath(Loose.H^[I])) + ' (expected ' + ShaHex(Loose.H^[I]) + ', got ' + ShaHex(X) + ')');
      Err := Err Or 1;
    End;
    If Verbose Then ErrLn('Checking ' + TypeName(T) + ' ' + ShaHex(Loose.H^[I]));
  End;
  { 2. connectivite depuis les references }
  FlatInit(F);
  PackFiles(F);
  For I := 0 To F.N - 1 Do IdxShas(F.E^[I].Path, All);
  For I := 0 To Loose.N - 1 Do ListAdd(All, Loose.H^[I]);
  FillChar(X, SizeOf(X), 0);
  AllTips(Q, R);
  For I := 0 To R.N - 1 Do ListAdd(Q, R.H^[I]);
  SetInit(Seen, All.N * 2 + 64);
  I := 0;
  While I < Q.N Do
  Begin
    H := Q.H^[I]; Inc(I);
    If Not SetAdd(Seen, H) Then Continue;
    D.N := 0;
    If Not ReadObject(H, T, D) Then
    Begin
      ErrLn('missing ' + GuessType(H) + ' ' + ShaHex(H));
      Err := Err Or 2; Continue;
    End;
    ObjRefs(H, T, D, Q);
  End;
  { 3. objets pendants (inaccessibles et non cites par d'autres inaccessibles) }
  SetInit(Refd, 256);
  Unr := 0;
  R.N := 0;
  For I := 0 To All.N - 1 Do
  Begin
    H := All.H^[I];
    If SetHas(Seen, H) Then Continue;
    Inc(Unr);
    D.N := 0;
    If ReadObject(H, T, D) Then
    Begin
      R.N := 0;
      ObjRefs(H, T, D, R);
      For J := 0 To R.N - 1 Do If SetAdd(Refd, R.H^[J]) Then ;
    End;
  End;
  If Not NoDangling Or Unreach Then
    For I := 0 To All.N - 1 Do
    Begin
      H := All.H^[I];
      If SetHas(Seen, H) Then Continue;
      If Unreach Then OutLn('unreachable ' + TypeName(ObjType(H)) + ' ' + ShaHex(H))
      Else If Not SetHas(Refd, H) Then
      Begin
        If SetAdd(Seen, H) Then OutLn('dangling ' + TypeName(ObjType(H)) + ' ' + ShaHex(H));
      End;
    End;
  BufFree(D);
  If Err <> 0 Then Quit(Err);
End;

Function GuessType(Const H : TSha) : String;
Begin
  GuessType := 'object';
End;

{ ==================================================================== }
{ git blame                                                             }
{ ==================================================================== }

Procedure CmdBlame;
Var I, K, J, N, Lo, Hi, Unas, AW, NW, Ab : LongInt; A, Path, Rev, S, Hx : String;
    H, Cur, Par, BH : TSha; Md : LongInt; Cb, Pb : TBuf;
    Own : TFlat; CurL, OrigL : PLongArr; C : TCI; Msg : TBuf; Final : TBuf; LF : TLines; Sup, Email, Long1, Work, Root : Boolean;
    Commits : TFlat; Ci : LongInt; Bound : Boolean;
Begin
  NeedRepo;
  Rev := ''; Path := ''; Lo := 1; Hi := -1; Sup := False; Email := False; Long1 := False;
  I := 1;
  While I < NArg Do
  Begin
    A := Arg[I];
    If (A = '-L') And (I + 1 < NArg) Then
    Begin
      S := Arg[I + 1]; Inc(I);
      If Pos(',', S) > 0 Then
      Begin
        Lo := StrToIntDef(Copy(S, 1, Pos(',', S) - 1), 1);
        S := Copy(S, Pos(',', S) + 1, 255);
        If (S <> '') And (S[1] = '+') Then Hi := Lo + StrToIntDef(Copy(S, 2, 10), 1) - 1
        Else If S <> '' Then Hi := StrToIntDef(S, -1);
      End
      Else Lo := StrToIntDef(S, 1);
    End
    Else If StartsWith(A, '-L') Then
    Begin
      S := Copy(A, 3, 255);
      Lo := StrToIntDef(Copy(S, 1, Pos(',', S + ',') - 1), 1);
      If Pos(',', S) > 0 Then Hi := StrToIntDef(Copy(S, Pos(',', S) + 1, 10), -1);
    End
    Else If A = '-s' Then Sup := True
    Else If (A = '-e') Or (A = '--show-email') Then Email := True
    Else If A = '-l' Then Long1 := True
    Else If (A = '-w') Or (A = '-M') Or (A = '-C') Or (A = '--root') Or (A = '-t') Or (A = '-f') Or (A = '--show-name') Or (A = '-n') Then
    Else If A = '--' Then
    Begin
      If I + 1 < NArg Then Path := Arg[I + 1];
      Break;
    End
    Else If (A <> '') And (A[1] = '-') Then Die('unknown option ''' + A + '''')
    Else If (Path = '') And (Rev = '') And (I + 1 < NArg) Then Rev := A
    Else Path := A;
    Inc(I);
  End;
  If Path = '' Then
  Begin
    ErrLn('usage: git blame [<options>] [<rev-opts>] [<rev>] [--] <file>'); Quit(129);
  End;
  Path := RepoRel(Path);
  BufInit(Cb); BufInit(Pb); BufInit(Msg); BufInit(Final);
  FillChar(LF, SizeOf(LF), 0);
  Work := Rev = '';
  If Rev = '' Then Rev := 'HEAD';
  CommitOrDie(Rev, Cur);
  { contenu de depart }
  If Work Then
  Begin
    NeedWork;
    If Not FileLoad(WorkPath(Path), Final) Then Die('no such path ''' + Path + ''' in HEAD');
    If CommitFlatHas(Cur, Path, BH, Md) And BlobLoad(BH, Pb) And (Pb.N = Final.N) And (CompareMem1(Pb, Final)) Then Work := False;
  End
  Else
  Begin
    If Not CommitFlatHas(Cur, Path, BH, Md) Or Not BlobLoad(BH, Final) Then Die('no such path ' + Path + ' in ' + Rev);
  End;
  LinesOf(Final, LF);
  N := LF.N;
  If Hi < 0 Then Hi := N;
  If (Lo < 1) Or (Lo > N) Or (Hi > N) Then Die('file ' + Path + ' has only ' + IStr(N) + ' lines');
  GetMem(CurL, (N + 1) * 4); GetMem(OrigL, (N + 1) * 4);
  FlatInit(Own); FlatInit(Commits);
  For K := 0 To N - 1 Do
  Begin
    CurL^[K] := K; J := FlatAdd(Own, ''); Own.E^[J].Flag := -1;
  End;
  Unas := N;
  Cb.N := 0; BufAppend(Cb, Final, 0, Final.N);
  { pseudo-commit : arbre de travail }
  Ci := -1;
  If Work Then
  Begin
    J := FlatAdd(Commits, '0000000000000000000000000000000000000000'); Commits.E^[J].Sha := ShaZero;
    Commits.E^[J].Flag := 0; Ci := J;
    Pb.N := 0;
    If CommitFlatHas(Cur, Path, BH, Md) Then If BlobLoad(BH, Pb) Then ;
    BlameStep(Cb, Pb, Own, CurL, OrigL, N, Ci, Unas);
    Cb.N := 0; BufAppend(Cb, Pb, 0, Pb.N);
  End;
  While Unas > 0 Do
  Begin
    J := FlatAdd(Commits, ShaHex(Cur)); Commits.E^[J].Sha := Cur; Ci := J;
    Msg.N := 0;
    If Not CiRead(Cur, C, Msg) Then Break;
    Pb.N := 0;
    Root := True;
    If C.PN > 0 Then
    Begin
      Par := C.Par[0];
      If HasObject(Par) And CommitFlatHas(Par, Path, BH, Md) And BlobLoad(BH, Pb) Then Root := False;
      LoadShallow;
      If (Shallow.N > 0) And SetHas(Shallow, Cur) Then Root := True;
    End;
    Commits.E^[J].Flag := Ord(C.PN = 0);
    If Root Then
    Begin
      For K := 0 To N - 1 Do
        If Own.E^[K].Flag < 0 Then
        Begin
          Own.E^[K].Flag := Ci; OrigL^[K] := CurL^[K];
        End;
      Unas := 0; Break;
    End;
    BlameStep(Cb, Pb, Own, CurL, OrigL, N, Ci, Unas);
    Cb.N := 0; BufAppend(Cb, Pb, 0, Pb.N);
    Cur := Par;
  End;
  { largeurs }
  AW := 0; NW := Length(IStr(Hi));
  For K := Lo - 1 To Hi - 1 Do
  Begin
    Ci := Own.E^[K].Flag;
    If Ci < 0 Then Continue;
    S := BlameWho(Commits.E^[Ci].Sha, Email);
    If Length(S) > AW Then AW := Length(S);
  End;
  If Long1 Then Ab := 40 Else Ab := AbbrevLen + 1;
  For K := Lo - 1 To Hi - 1 Do
  Begin
    Ci := Own.E^[K].Flag;
    If Ci < 0 Then Ci := 0;
    H := Commits.E^[Ci].Sha;
    Bound := Commits.E^[Ci].Flag = 1;
    If ShaIsZero(H) Then Hx := Copy('0000000000000000000000000000000000000000', 1, Ab)
    Else If Bound And Not Long1 Then Hx := '^' + Copy(ShaHex(H), 1, Ab - 1)
    Else Hx := Copy(ShaHex(H), 1, Ab);
    S := Hx + ' (';
    If Not Sup Then S := S + PadR(BlameWho(H, Email), AW) + ' ' + BlameDate(H) + ' '
    Else S := Hx + ' ';
    If Sup Then S := S + PadL(IStr(K + 1), NW) + ') '
    Else S := S + PadL(IStr(K + 1), NW) + ') ';
    If Sup Then S := Hx + ' ' + PadL(IStr(K + 1), NW) + ') ';
    OutS(U(S));
    OutMem(Final, LF.St^[K], LineLenNoEol(Final, LF, K));
    OutLn('');
  End;
End;

Function LineLenNoEol(Var B : TBuf; Var L : TLines; K : LongInt) : LongInt;
Var A, E : LongInt;
Begin
  A := L.St^[K]; E := L.St^[K + 1];
  If (E > A) And (B.P^[E - 1] = 10) Then Dec(E);
  If (E > A) And (B.P^[E - 1] = 13) Then Dec(E);
  LineLenNoEol := E - A;
End;

Function CompareMem1(Var A, B : TBuf) : Boolean;
Var I : LongInt;
Begin
  CompareMem1 := False;
  If A.N <> B.N Then Exit;
  For I := 0 To A.N - 1 Do If A.P^[I] <> B.P^[I] Then Exit;
  CompareMem1 := True;
End;

Function CommitFlatHas(Const C : TSha; Const P : String; Var H : TSha; Var Md : LongInt) : Boolean;
Var Ci : TCommit;
Begin
  CommitFlatHas := False;
  If Not CommitRead(C, Ci, Nil) Then Exit;
  CommitFlatHas := TreeLookup(Ci.Tree, P, H, Md);
End;

{ une etape : Child (contenu courant) contre Parent ; lignes sans
  correspondance attribuees a Ci }
Procedure BlameStep(Var Child, Parent : TBuf; Var Own : TFlat; CurL, OrigL : PLongArr; N, Ci : LongInt; Var Unas : LongInt);
Var LC, LP : TLines; M : PLongArr; MB : PLongArr; I, K : LongInt;
Begin
  FillChar(LC, SizeOf(LC), 0); FillChar(LP, SizeOf(LP), 0);
  LinesOf(Parent, LP); LinesOf(Child, LC);
  LineMatch(Parent, LP, Child, LC, M);
  GetMem(MB, (LC.N + 1) * 4);
  For I := 0 To LC.N Do MB^[I] := -1;
  For I := 0 To LP.N - 1 Do If M^[I] >= 0 Then MB^[M^[I]] := I;
  For K := 0 To N - 1 Do
    If Own.E^[K].Flag < 0 Then
    Begin
      If (CurL^[K] < LC.N) And (MB^[CurL^[K]] >= 0) Then CurL^[K] := MB^[CurL^[K]]
      Else
      Begin
        Own.E^[K].Flag := Ci; OrigL^[K] := CurL^[K]; Dec(Unas);
      End;
    End;
  FreeMem(MB, (LC.N + 1) * 4);
  FreeMem(M, (LP.N + 1) * 4);
  LinesFree(LC); LinesFree(LP);
End;

Function BlameWho(Const H : TSha; Email : Boolean) : String;
Var C : TCI; M : TBuf; R : String;
Begin
  If ShaIsZero(H) Then
  Begin
    If Email Then BlameWho := '<not.committed.yet>' Else BlameWho := 'Not Committed Yet';
    Exit;
  End;
  BufInit(M);
  R := '';
  If CiRead(H, C, M) Then
  Begin
    If Email Then R := '<' + C.AMail + '>' Else R := C.AName;
  End;
  BufFree(M);
  BlameWho := R;
End;

Function BlameDate(Const H : TSha) : String;
Var C : TCI; M : TBuf; R : String;
Begin
  If ShaIsZero(H) Then
  Begin
    BlameDate := FmtDate(NowUnix, '+0000', 'iso'); Exit;
  End;
  BufInit(M);
  R := '';
  If CiRead(H, C, M) Then R := FmtDate(C.ATime, C.ATz, 'iso');
  BufFree(M);
  BlameDate := R;
End;

{ ==================================================================== }
{ git range-diff                                                        }
{ ==================================================================== }

Procedure RdRange(Const A : String; Var L : TFlat);
Var I, K : LongInt;
Begin
  L.N := 0;
  RvReset;
  If Not RvArg(A, False) Then Die('could not parse log for ''' + A + '''');
  RvMaxPar := 1;
  RvWalk;
  For I := RvN - 1 DownTo 0 Do
  Begin
    K := FlatAdd(L, ''); L.E^[K].Sha := Nd^[RvOut^[I]].Sha; L.E^[K].Flag := -1;
  End;
  NdClear(NfSeen Or NfUnint Or NfAdded);
  For I := 0 To L.N - 1 Do
  Begin
    If PatchId(L.E^[I].Sha, L.E^[I].Old) Then ;
    L.E^[I].Path := SubjectOf(L.E^[I].Sha);
  End;
End;

Procedure RdPatchText(Const H : TSha; Var B : TBuf);
Var C : TCI; M : TBuf; Par : TSha; Col : Boolean;
Begin
  BufInit(M);
  B.N := 0;
  If Not CiRead(H, C, M) Then Exit;
  BufStr(B, ' ## Commit message ##' + #10);
  BufAppend(B, M, 0, M.N);
  If C.PN > 0 Then Par := C.Par[0] Else Par := ShaZero;
  DqCommits(Par, H);
  Col := UseColor; UseColor := False;
  CapStart; OutPatch; CapStop(B);
  UseColor := Col;
  BufFree(M);
End;

Procedure CmdRangeDiff;
Var I, J, K, W : LongInt; A, R1, R2 : String; L1, L2 : TFlat; P1, P2 : TBuf; NoPatch : Boolean; S : String;
Begin
  NeedRepo;
  R1 := ''; R2 := ''; NoPatch := False;
  FlatInit(L1); FlatInit(L2); BufInit(P1); BufInit(P2);
  K := 0;
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If (A = '-s') Or (A = '--no-patch') Then NoPatch := True
    Else If (A <> '') And (A[1] = '-') Then
    Else
    Begin
      Inc(K);
      If K = 1 Then R1 := A Else If K = 2 Then R2 := A
      Else
      Begin
        { base rev1 rev2 }
        S := R1; R1 := S + '..' + R2; R2 := S + '..' + A;
      End;
    End;
  End;
  If (K = 1) And (Pos('...', R1) > 0) Then
  Begin
    A := R1;
    R1 := Copy(A, Pos('...', A) + 3, 255) + '..' + Copy(A, 1, Pos('...', A) - 1);
    R2 := Copy(A, 1, Pos('...', A) - 1) + '..' + Copy(A, Pos('...', A) + 3, 255);
    { git : A...B = B..A contre A..B }
    S := R1; R1 := R2; R2 := S;
    S := Copy(A, 1, Pos('...', A) - 1);
    R1 := Copy(A, Pos('...', A) + 3, 255) + '..' + S;
    R2 := S + '..' + Copy(A, Pos('...', A) + 3, 255);
    S := R1; R1 := R2; R2 := S;
  End;
  If (R1 = '') Or (R2 = '') Then
  Begin
    ErrLn('usage: git range-diff [<options>] <old-base>..<old-tip> <new-base>..<new-tip>');
    ErrLn('   or: git range-diff [<options>] <old-tip>...<new-tip>');
    ErrLn('   or: git range-diff [<options>] <base> <old-tip> <new-tip>');
    Quit(129);
  End;
  RdRange(R1, L1); RdRange(R2, L2);
  { appariement : meme patch-id, puis meme sujet }
  For I := 0 To L1.N - 1 Do
    For J := 0 To L2.N - 1 Do
      If (L2.E^[J].Flag < 0) And (L1.E^[I].Flag < 0) And ShaEq(L1.E^[I].Old, L2.E^[J].Old) Then
      Begin
        L1.E^[I].Flag := J; L2.E^[J].Flag := I; L1.E^[I].Mode := 1;
      End;
  For I := 0 To L1.N - 1 Do
    For J := 0 To L2.N - 1 Do
      If (L2.E^[J].Flag < 0) And (L1.E^[I].Flag < 0) And (L1.E^[I].Path = L2.E^[J].Path) Then
      Begin
        L1.E^[I].Flag := J; L2.E^[J].Flag := I; L1.E^[I].Mode := 2;
      End;
  W := Length(IStr(MaxL(L1.N, L2.N)));
  I := 0; J := 0;
  While (I < L1.N) Or (J < L2.N) Do
  Begin
    If (J < L2.N) And (L2.E^[J].Flag < 0) Then
    Begin
      OutLn(Clr(CGreen, PadL('-', W) + ':  ' + '-------' + ' > ' + PadL(IStr(J + 1), W) + ':  ' + Short(L2.E^[J].Sha) + ' ' + L2.E^[J].Path));
      Inc(J); Continue;
    End;
    If (I < L1.N) And (L1.E^[I].Flag < 0) Then
    Begin
      OutLn(Clr(CRed, PadL(IStr(I + 1), W) + ':  ' + Short(L1.E^[I].Sha) + ' < ' + PadL('-', W) + ':  ' + '-------' + ' ' + L1.E^[I].Path));
      Inc(I); Continue;
    End;
    If I < L1.N Then
    Begin
      K := L1.E^[I].Flag;
      If L1.E^[I].Mode = 1 Then
        OutLn(PadL(IStr(I + 1), W) + ':  ' + Short(L1.E^[I].Sha) + ' = ' + PadL(IStr(K + 1), W) + ':  ' + Short(L2.E^[K].Sha) + ' ' + L2.E^[K].Path)
      Else
      Begin
        OutLn(Clr(CYellow, PadL(IStr(I + 1), W) + ':  ' + Short(L1.E^[I].Sha) + ' ! ' + PadL(IStr(K + 1), W) + ':  ' + Short(L2.E^[K].Sha) + ' ' + L2.E^[K].Path));
        If Not NoPatch Then
        Begin
          RdPatchText(L1.E^[I].Sha, P1); RdPatchText(L2.E^[K].Sha, P2);
          DfA.N := 0; BufAppend(DfA, P1, 0, P1.N);
          DfB.N := 0; BufAppend(DfB, P2, 0, P2.N);
          DiffBuild;
          For K := 0 To DfN - 1 Do
          Begin
            If Df^[K].K = DkHunk Then OutLn('    @@')
            Else If Df^[K].K = DkDel Then OutLn(Clr(CRed, '    -' + DiffText(K)))
            Else If Df^[K].K = DkAdd Then OutLn(Clr(CGreen, '    +' + DiffText(K)))
            Else OutLn('     ' + DiffText(K));
          End;
          OutLn('');
        End;
      End;
      Inc(I);
      If (J < L2.N) And (L2.E^[J].Flag >= 0) And (L2.E^[J].Flag < I) Then Inc(J);
      While (J < L2.N) And (L2.E^[J].Flag >= 0) And (L2.E^[J].Flag < I) Do Inc(J);
      Continue;
    End;
    Inc(J);
  End;
End;

{ ==================================================================== }
{ git submodule                                                         }
{ ==================================================================== }

Var
  SmName, SmPath, SmUrl : Array[0..63] Of String;
  SmN : LongInt;

Procedure SmLoad;
Var B : TBuf; P, K : LongInt; S, Nm, Key, V : String;
Begin
  SmN := 0;
  BufInit(B);
  If (WorkDir = '') Or Not FileLoad(WorkDir + '\.gitmodules', B) Then Exit;
  P := 0; Nm := '';
  While BufLine(B, P, S) Do
  Begin
    S := TrimS(S);
    If (S = '') Or (S[1] = '#') Or (S[1] = ';') Then Continue;
    If S[1] = '[' Then
    Begin
      Nm := '';
      K := Pos('"', S);
      If (K > 0) And (LowStr(TrimS(Copy(S, 2, K - 2))) = 'submodule') Then
      Begin
        Nm := Copy(S, K + 1, 255);
        If Pos('"', Nm) > 0 Then Nm := Copy(Nm, 1, Pos('"', Nm) - 1);
        If SmN < 64 Then
        Begin
          SmName[SmN] := Nm; SmPath[SmN] := Nm; SmUrl[SmN] := ''; Inc(SmN);
        End;
      End;
      Continue;
    End;
    If (Nm = '') Or (Pos('=', S) = 0) Then Continue;
    Key := LowStr(TrimS(Copy(S, 1, Pos('=', S) - 1)));
    V := TrimS(Copy(S, Pos('=', S) + 1, 255));
    If Key = 'path' Then SmPath[SmN - 1] := V
    Else If Key = 'url' Then SmUrl[SmN - 1] := V;
  End;
  BufFree(B);
End;

Function SmPathOs(Const P : String) : String;
Begin
  SmPathOs := WorkDir + '\' + OsPath(P);
End;

Function SmHeadOf(Const P : String; Var H : TSha) : Boolean;
Begin
  SmHeadOf := SubHead(P, H);
End;

Function SmIdx(Const P : String; Var H : TSha) : Boolean;
Var K : LongInt;
Begin
  SmIdx := False;
  IdxLoad;
  K := IdxFind(P);
  If (K >= 0) And (Idx.E^[K].Mode = $E000) Then
  Begin
    H := Idx.E^[K].Sha; SmIdx := True;
  End;
End;

{ nom lisible du HEAD du sous-module, comme git : (heads/main), (v1.0)... }
Function SmDescribe(Const P : String) : String;
Var B : TBuf; T, R : String; K : LongInt;
Begin
  R := '';
  T := TmpPath('smdesc.txt');
  OutFlush;
  K := RunCmd(SelfExe + ' -C ' + SmPathOs(P) + ' describe --all --always', T);
  BufInit(B);
  If (K = 0) And FileLoad(T, B) Then R := TrimS(FirstLine(B));
  BufFree(B);
  FileDel(T);
  If R <> '' Then R := ' (' + R + ')';
  SmDescribe := R;
End;

Procedure CmdSubmodule;
Var I, K, Code : LongInt; Sub, A, Url, Path, Nm, Cmd : String; H, W : TSha; Init1, Recursive, Quiet1 : Boolean; Sel : TFlat;
Begin
  NeedWork;
  Sub := 'status';
  I := 1;
  Quiet1 := Quiet;
  While (I < NArg) And ((Arg[I] = '--quiet') Or (Arg[I] = '-q')) Do
  Begin
    Quiet1 := True; Inc(I);
  End;
  If I < NArg Then
  Begin
    Sub := Arg[I]; Inc(I);
  End;
  SmLoad;
  FlatInit(Sel);
  Init1 := False; Recursive := False;
  If Sub = 'add' Then
  Begin
    Url := ''; Path := ''; Nm := '';
    While I < NArg Do
    Begin
      A := Arg[I];
      If (A = '-b') Or (A = '--branch') Or (A = '--name') Then
      Begin
        If A = '--name' Then Nm := Arg[I + 1];
        Inc(I);
      End
      Else If (A = '-f') Or (A = '--force') Or (A = '-q') Or (A = '--quiet') Then
      Else If Url = '' Then Url := A
      Else Path := A;
      Inc(I);
    End;
    If Url = '' Then
    Begin
      ErrLn('usage: git submodule add [<options>] [--] <repository> [<path>]'); Quit(129);
    End;
    If Path = '' Then Path := CloneDirName(Url);
    Path := RepoRel(Path);
    If Nm = '' Then Nm := Path;
    If IdxHas(Path) Then Die('''' + Path + ''' already exists in the index');
    If DirExist(SmPathOs(Path)) And Not DirEmpty(SmPathOs(Path)) Then
      Die('''' + Path + ''' already exists and is not a valid git repo');
    A := Url;
    If Not IsNetUrl(Url) And (Pos(':', Url) <> 2) And Not StartsWith(Url, '/') And Not StartsWith(Url, '\') Then
      A := SlashPath(LocalUrlPath(Url));
    Code := RunShell(SelfExe + ' clone ' + A + ' ' + SmPathOs(Path));
    If Code <> 0 Then Die('clone of ''' + Url + ''' into submodule path ''' + SmPathOs(Path) + ''' failed');
    If Not SubHead(Path, H) Then Die('unable to read submodule HEAD');
    If FAppendStr(WorkDir + '\.gitmodules', '[submodule "' + Nm + '"]' + #10 + #9 + 'path = ' + Path + #10 + #9 + 'url = ' + Url + #10) Then ;
    IdxLoad;
    If Not AddFile('.gitmodules') Then ;
    IdxSet(Path, H, $E000, 0, 0);
    IdxSave;
    CfgSetLocal('submodule.' + Nm + '.url', A);
    CfgSetLocal('submodule.' + Nm + '.active', 'true');
    Exit;
  End;
  While I < NArg Do
  Begin
    A := Arg[I];
    If A = '--init' Then Init1 := True
    Else If A = '--recursive' Then Recursive := True
    Else If (A = '--remote') Or (A = '--checkout') Or (A = '--force') Or (A = '-f') Or (A = '--cached') Or (A = '--all') Then
    Else If (A <> '') And (A[1] = '-') Then
    Else If Sub = 'foreach' Then
    Begin
      Cmd := '';
      For K := I To NArg - 1 Do
      Begin
        If Cmd <> '' Then Cmd := Cmd + ' ';
        Cmd := Cmd + Arg[K];
      End;
      Break;
    End
    Else K := FlatAdd(Sel, RepoRel(A));
    Inc(I);
  End;
  For K := 0 To SmN - 1 Do
  Begin
    If (Sel.N > 0) And (FlatFind(Sel, SmPath[K]) < 0) Then Continue;
    Path := SmPath[K]; Nm := SmName[K];
    If Not SmIdx(Path, H) Then Continue;
    Url := CfgS('submodule.' + Nm + '.url', '');
    If Sub = 'status' Then
    Begin
      If Not SubHead(Path, W) Then OutLn('-' + ShaHex(H) + ' ' + Path)
      Else If ShaEq(W, H) Then OutLn(' ' + ShaHex(H) + ' ' + Path + SmDescribe(Path))
      Else OutLn('+' + ShaHex(W) + ' ' + Path + SmDescribe(Path));
    End
    Else If (Sub = 'init') Or ((Sub = 'update') And Init1) Then
    Begin
      If Url = '' Then
      Begin
        Url := SmUrl[K];
        If StartsWith(Url, './') Or StartsWith(Url, '../') Then
          Url := SlashPath(LocalUrlPath(RemoteUrlOf('origin') + '/' + Url));
        CfgSetLocal('submodule.' + Nm + '.url', Url);
        CfgSetLocal('submodule.' + Nm + '.active', 'true');
        If Not Quiet1 Then OutLn('Submodule ''' + Nm + ''' (' + Url + ') registered for path ''' + Path + '''');
      End;
    End
    Else If Sub = 'sync' Then
    Begin
      If Url <> '' Then
      Begin
        CfgSetLocal('submodule.' + Nm + '.url', SmUrl[K]);
        If Not Quiet1 Then OutLn('Synchronizing submodule url for ''' + Path + '''');
      End;
    End
    Else If Sub = 'deinit' Then
    Begin
      RmTreeAll(SmPathOs(Path));
      MkDirs(SmPathOs(Path));
      If CfgSection(LocalCfg, 'submodule.' + Nm, '') Then ;
      CfgReload;
      If Not Quiet1 Then OutLn('Cleared directory ''' + Path + '''');
      If Not Quiet1 Then OutLn('Submodule ''' + Nm + ''' (' + Url + ') unregistered for path ''' + Path + '''');
    End
    Else If Sub = 'foreach' Then
    Begin
      If Not SubHead(Path, W) Then Continue;
      OutLn('Entering ''' + Path + '''');
      OutFlush;
      If Not ChDirTo(SmPathOs(Path)) Then Die('cannot chdir to ' + SmPathOs(Path));
      Code := RunShell(Cmd);
      If ChDirTo(CwdAbs) Then ;
      If Code <> 0 Then Die('run_command returned non-zero status for ' + Path);
    End;
    If Sub = 'update' Then
    Begin
      Url := CfgS('submodule.' + Nm + '.url', '');
      If Url = '' Then Continue;
      If Not SubHead(Path, W) Then
      Begin
        RmTreeAll(SmPathOs(Path));
        Code := RunShell(SelfExe + ' clone -q ' + Url + ' ' + SmPathOs(Path));
        If Code <> 0 Then Die('clone of ''' + Url + ''' into submodule path ''' + SmPathOs(Path) + ''' failed');
        W := ShaZero;
      End;
      If Not ShaEq(W, H) Then
      Begin
        Code := RunShell(SelfExe + ' -C ' + SmPathOs(Path) + ' checkout -q ' + ShaHex(H));
        If Code <> 0 Then Die('Unable to checkout ''' + ShaHex(H) + ''' in submodule path ''' + Path + '''');
        If Not Quiet1 Then OutLn('Submodule path ''' + Path + ''': checked out ''' + ShaHex(H) + '''');
      End;
      If Recursive Then Code := RunShell(SelfExe + ' -C ' + SmPathOs(Path) + ' submodule update --init --recursive');
    End;
  End;
  If (Sub <> 'status') And (Sub <> 'init') And (Sub <> 'update') And (Sub <> 'sync') And (Sub <> 'deinit') And (Sub <> 'foreach') Then
  Begin
    ErrLn('error: unknown subcommand: `' + Sub + ''''); Quit(129);
  End;
End;

{ ==================================================================== }
{ git citool / git gui : client graphique GITCLI                         }
{ ==================================================================== }

Procedure CmdGui;
Var Code : LongInt; Dir : String;
Begin
  If Not FileExist('C:\GITCLI.EXE') Then
  Begin
    ErrLn('fatal: C:\GITCLI.EXE est absent : le client graphique Git (GITCLI) n''est pas install'#130'.');
    ErrLn('Installez le composant qui le contient, ou utilisez les commandes git en mode texte.');
    Quit(1);
  End;
  If HaveRepo And (WorkDir <> '') Then Dir := WorkDir Else Dir := CwdAbs;
  OutFlush;
  Code := RunCmd('C:\GITCLI.EXE ' + Dir, '');
  If Code < 0 Then Die('impossible de lancer C:\GITCLI.EXE');
End;
{ ==================================================================== }
{ Aide : git help, git <commande> -h (table generee)                    }
{ ==================================================================== }

Const
  HlpN = 75;
  HlpName : Array[0..HlpN - 1] Of String[16] = (
    'clone',
    'init',
    'add',
    'mv',
    'restore',
    'rm',
    'bisect',
    'diff',
    'grep',
    'log',
    'show',
    'status',
    'branch',
    'commit',
    'merge',
    'rebase',
    'reset',
    'switch',
    'tag',
    'fetch',
    'pull',
    'push',
    'am',
    'annotate',
    'apply',
    'archive',
    'blame',
    'bundle',
    'checkout',
    'cherry-pick',
    'citool',
    'clean',
    'config',
    'describe',
    'format-patch',
    'gc',
    'gui',
    'help',
    'notes',
    'range-diff',
    'remote',
    'revert',
    'shortlog',
    'stash',
    'submodule',
    'worktree',
    'cat-file',
    'check-ignore',
    'cherry',
    'commit-tree',
    'count-objects',
    'for-each-ref',
    'fsck',
    'hash-object',
    'ls-files',
    'ls-remote',
    'ls-tree',
    'merge-base',
    'name-rev',
    'pack-refs',
    'prune',
    'read-tree',
    'reflog',
    'repack',
    'rev-list',
    'rev-parse',
    'show-ref',
    'stripspace',
    'symbolic-ref',
    'update-index',
    'update-ref',
    'var',
    'version',
    'whatchanged',
    'write-tree');
  HlpCat : Array[0..HlpN - 1] Of Char = (
    'S',
    'S',
    'W',
    'W',
    'W',
    'W',
    'E',
    'E',
    'E',
    'E',
    'E',
    'E',
    'G',
    'G',
    'G',
    'G',
    'G',
    'G',
    'G',
    'C',
    'C',
    'C',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'A',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P',
    'P');
  HlpDesc : Array[0..HlpN - 1] Of String[100] = (
    'Cloner un d'#130'p'#147't dans un nouveau r'#130'pertoire',
    'Cr'#130'er un d'#130'p'#147't Git vide ou r'#130'initialiser un d'#130'p'#147't existant',
    'Ajouter le contenu de fichiers '#133' l''index',
    'D'#130'placer ou renommer un fichier, un r'#130'pertoire ou un lien',
    'Restaurer des fichiers de l''arbre de travail',
    'Supprimer des fichiers de l''arbre de travail et de l''index',
    'Trouver par dichotomie le commit qui a introduit un d'#130'faut',
    'Afficher les diff'#130'rences entre commits, index et arbre de travail',
    'Afficher les lignes qui correspondent '#133' un motif',
    'Afficher le journal des commits',
    'Afficher divers types d''objets',
    'Afficher l'''#130'tat de l''arbre de travail',
    'Lister, cr'#130'er ou supprimer des branches',
    'Enregistrer des modifications dans le d'#130'p'#147't',
    'Joindre deux historiques de d'#130'veloppement ou plus',
    'R'#130'appliquer des commits sur une autre base',
    'Remettre la t'#136'te courante (HEAD) '#133' l'''#130'tat indiqu'#130,
    'Changer de branche',
    'Cr'#130'er, lister, supprimer ou v'#130'rifier des '#130'tiquettes',
    'T'#130'l'#130'charger objets et r'#130'f'#130'rences d''un autre d'#130'p'#147't',
    'R'#130'cup'#130'rer et int'#130'grer une autre branche ou un autre d'#130'p'#147't',
    'Mettre '#133' jour les r'#130'f'#130'rences distantes et leurs objets',
    'Appliquer des correctifs tir'#130's d''une bo'#140'te aux lettres',
    'Annoter les lignes d''un fichier avec l''information du commit',
    'Appliquer un correctif aux fichiers ou '#133' l''index',
    'Cr'#130'er une archive (tar, tgz, zip) des fichiers d''un arbre',
    'Indiquer la r'#130'vision et l''auteur de chaque ligne d''un fichier',
    'D'#130'placer objets et r'#130'f'#130'rences par archive (paquet)',
    'Changer de branche ou restaurer des fichiers de travail',
    'Appliquer les modifications de commits existants',
    'Interface graphique pour git commit (lance GITCLI)',
    'Supprimer les fichiers non suivis de l''arbre de travail',
    'Lire et d'#130'finir les options du d'#130'p'#147't ou globales',
    'Nommer un objet d''apr'#138's les '#130'tiquettes accessibles',
    'Pr'#130'parer des correctifs pour l''envoi par courrier '#130'lectronique',
    'Nettoyer les fichiers inutiles et optimiser le d'#130'p'#147't local',
    'Interface graphique de Git (lance GITCLI)',
    'Afficher l''aide de Git',
    'Ajouter ou examiner des notes attach'#130'es aux objets',
    'Comparer deux s'#130'ries de commits (deux versions d''une branche)',
    'G'#130'rer l''ensemble des d'#130'p'#147'ts suivis',
    'Annuler des commits existants',
    'R'#130'sumer la sortie de git log',
    'Mettre de c'#147't'#130' les modifications d''un arbre de travail',
    'Initialiser, mettre '#133' jour ou examiner des sous-modules',
    'G'#130'rer plusieurs arbres de travail',
    'Afficher le contenu, le type ou la taille d''objets',
    'D'#130'boguer gitignore et les fichiers d''exclusion',
    'Trouver les commits pas encore appliqu'#130's '#133' l''amont',
    'Cr'#130'er un objet commit',
    'Compter les objets non empaquet'#130's et leur place sur le disque',
    'Afficher des informations sur chaque r'#130'f'#130'rence',
    'V'#130'rifier la connectivit'#130' et la validit'#130' des objets de la base',
    'Calculer l''empreinte d''un objet et cr'#130'er au besoin un blob',
    'Afficher les fichiers de l''index et de l''arbre de travail',
    'Lister les r'#130'f'#130'rences d''un d'#130'p'#147't distant',
    'Lister le contenu d''un objet arbre',
    'Trouver les meilleurs anc'#136'tres communs pour une fusion',
    'Trouver des noms symboliques pour des r'#130'visions',
    'Empaqueter les t'#136'tes et '#130'tiquettes',
    'Supprimer les objets inaccessibles de la base',
    'Lire un arbre dans l''index',
    'G'#130'rer le journal des r'#130'f'#130'rences',
    'Empaqueter les objets non empaquet'#130's',
    'Lister les commits en ordre chronologique inverse',
    'Extraire et pr'#130'parer des param'#138'tres',
    'Lister les r'#130'f'#130'rences d''un d'#130'p'#147't local',
    'Retirer les espaces inutiles',
    'Lire, modifier ou supprimer une r'#130'f'#130'rence symbolique',
    'Inscrire des fichiers de l''arbre de travail dans l''index',
    'Mettre '#133' jour en s'#130'curit'#130' le nom d''objet d''une r'#130'f'#130'rence',
    'Afficher une variable logique de Git',
    'Afficher la version de Git',
    'Afficher les journaux avec les diff'#130'rences de chaque commit',
    'Cr'#130'er un objet arbre '#133' partir de l''index');
  HlpSyn0 : Array[0..HlpN - 1] Of String = (
    'git clone [-q] [-n] [--bare] [--mirror] [-o <name>] [-b <name>] [--depth <depth>] [--] <repo> [<dir>]',
    'git init [-q | --quiet] [--bare] [-b <branch-name> | --initial-branch=<branch-name>] [<directory>]',
    'git add [-n] [-v] [-f] [-u] [-A] [-N] [--] [<pathspec>...]',
    'git mv [-v] [-f] [-n] [-k] <source> <destination>~git mv [-v] [-f] [-n] [-k] <source>... <destination-directory>',
    'git restore [-s <tree>] [-S | --staged] [-W | --worktree] [--] <pathspec>...',
    'git rm [-f] [-n] [-r] [--cached] [-q] [--] <pathspec>...',
    'git bisect start [--term-new=<t>] [--term-old=<t>] [<bad> [<good>...]] [--] [<pathspec>...]~git bisect (bad|new|good|old|skip) [<rev>...]~git bisect (reset|log|terms|visualize|next) | git bisect run <cmd> [<arg>...]',
    'git diff [<options>] [<commit>] [--] [<path>...]~git diff [<options>] --cached [<commit>] [--] [<path>...]~git diff [<options>] <commit> <commit> [--] [<path>...]',
    'git grep [-i] [-v] [-w] [-n] [-l | -L] [-c] [-E | -F] [-e] <pattern> [--cached | <tree>...] [--] [<pathspec>...]',
    'git log [--oneline] [--graph] [--all] [--decorate] [-n <n>] [--stat] [-p] [--format=<fmt>] [<revision-range>] [[--] <path>...]',
    'git show [<options>] [<object>...]',
    'git status [-s] [-b] [--porcelain[=v1]] [-u[<mode>]] [--ignored] [--] [<pathspec>...]',
    'git branch [-a] [-r] [-v] [-vv] [--list] [--merged] [--no-merged] [--contains <c>]~git branch [-f] [-t] <branchname> [<start-point>]~git branch (-m | -M | -c | -C) [<old>] <new> | git branch (-d | -D) [-r] <branchname>...',
    'git commit [-a] [--amend] [--allow-empty] [--no-edit] [-s] [-m <msg> | -F <file> | -C <commit>] [--author=<author>] [--] [<pathspec>...]',
    'git merge [-n] [--stat] [--no-commit] [--squash] [--ff | --no-ff | --ff-only] [-s <strategy>] [-X <option>] [-m <msg>] [<commit>...]~git merge (--continue | --abort | --quit)',
    'git rebase [-i] [--onto <newbase>] [<upstream> [<branch>]]~git rebase (--continue | --skip | --abort | --quit)',
    'git reset [-q] [<tree-ish>] [--] <pathspec>...~git reset [--soft | --mixed | --hard | --merge | --keep] [-q] [<commit>]',
    'git switch [<options>] [--no-guess] <branch>~git switch [<options>] --detach [<start-point>]~git switch [<options>] (-c|-C) <new-branch> [<start-point>]',
    'git tag [-a | -s] [-f] [-m <msg> | -F <file>] <tagname> [<commit>]~git tag -d <tagname>...~git tag [-n[<num>]] -l [--contains <commit>] [--sort=<key>] [<pattern>...]',
    'git fetch [<options>] [<repository> [<refspec>...]]~git fetch --all [<options>]',
    'git pull [--rebase | --no-rebase] [--ff-only] [-q] [<repository> [<refspec>...]]',
    'git push [--all | --tags] [-n | --dry-run] [-f | --force] [-u | --set-upstream] [-d | --delete] [<repository> [<refspec>...]]',
    'git am [-s] [-k] [--ignore-date] [(<mbox> | <Maildir>)...]~git am (--continue | --skip | --abort | --quit | --show-current-patch)',
    'git annotate [<options>] [<rev>] <file>',
    'git apply [--stat] [--numstat] [--summary] [--check] [--index | --cached] [-R] [-p<n>] [-v] [<patch>...]',
    'git archive [--format=<fmt>] [--list] [--prefix=<prefix>/] [-o <file>] [-v] <tree-ish> [<path>...]',
    'git blame [-s] [-e] [-l] [-L <start>,<end>] [<rev>] [--] <file>',
    'git bundle create [-q] <file> <git-rev-list-args>~git bundle verify [-q] <file>~git bundle list-heads <file> [<refname>...]~git bundle unbundle <file> [<refname>...]',
    'git checkout [-q] [-f] [-m] [<branch>]~git checkout [-q] [-f] [-m] --detach [<commit>]~git checkout [-q] [-f] [-m] [[-b|-B|--orphan] <new-branch>] [<start-point>]~git checkout [-f] [<tree-ish>] [--] <pathspec>...',
    'git cherry-pick [--edit] [-n] [-m <parent-number>] [-s] [-x] [--ff] <commit>...~git cherry-pick (--continue | --skip | --abort | --quit)',
    'git citool',
    'git clean [-d] [-f] [-i] [-n] [-q] [-e <pattern>] [-x | -X] [--] [<pathspec>...]',
    'git config [<file-option>] <name> [<value>]~git config [<file-option>] (--get | --get-all | --unset | --unset-all | --add) <name> [<value>]~git config [<file-option>] (-l | --list | -e | --edit | --rename-section | --remove-section)',
    'git describe [--all] [--tags] [--contains] [--abbrev=<n>] [--long] [--always] [--dirty[=<mark>]] [<commit-ish>...]',
    'git format-patch [-k] [(-o|--output-directory) <dir> | --stdout] [--no-numbered | --numbered] [--start-number <n>] [--subject-prefix=<p>] [--rfc] [-v <n>] [--root] [-s] [<since> | <revision-range>]',
    'git gc [--aggressive] [--auto] [--quiet] [--prune=<date> | --no-prune] [--force]',
    'git gui [<command>] [<arguments>]',
    'git help [-a|--all] [<command>]',
    'git notes [list [<object>]]~git notes add [-f] [-m <msg> | -F <file> | (-c | -C) <object>] [<object>]~git notes (append | edit | show | remove | copy | prune | get-ref) [<args>]',
    'git range-diff [--no-patch] <old-base>..<old-tip> <new-base>..<new-tip>~git range-diff [--no-patch] <old-tip>...<new-tip>~git range-diff [--no-patch] <base> <old-tip> <new-tip>',
    'git remote [-v | --verbose]~git remote add [-t <branch>] [-f] <name> <URL>~git remote (rename | remove | get-url | set-url | set-head | show | prune | update) [<args>]',
    'git revert [--[no-]edit] [-n] [-m <parent-number>] [-s] <commit>...~git revert (--continue | --skip | --abort | --quit)',
    'git shortlog [-n] [-s] [-e] [-c] [<revision-range>] [[--] <path>...]',
    'git stash list | show [-p] [<stash>] | drop [-q] [<stash>]~git stash (pop | apply) [--index] [-q] [<stash>] | git stash branch <branchname> [<stash>]~git stash [push [-k] [-u] [-q] [-m <message>] [--] [<pathspec>...]] | clear | create | store',
    'git submodule [--quiet] add [-b <branch>] [--name <name>] [--] <repository> [<path>]~git submodule [--quiet] (status | init | deinit | sync) [--] [<path>...]~git submodule [--quiet] update [--init] [--recursive] [--] [<path>...] | foreach <command>',
    'git worktree add [-f] [--detach] [-b <new-branch>] <path> [<commit-ish>]~git worktree list [--porcelain] | lock [--reason <string>] <worktree> | unlock <worktree>~git worktree (move | remove [-f] | prune [-n] [-v] | repair)',
    'git cat-file (-t | -s | -e | -p | <type>) <object>~git cat-file (--batch | --batch-check)',
    'git check-ignore [-q] [-v] [-n] <pathname>...',
    'git cherry [-v] [<upstream> [<head> [<limit>]]]',
    'git commit-tree <tree> [(-p <parent>)...] [-m <message>] [-F <file>]',
    'git count-objects [-v] [-H]',
    'git for-each-ref [--count=<count>] [--format=<format>] [--sort=<key>] [--points-at <object>] [--contains <commit>] [<pattern>...]',
    'git fsck [--unreachable] [--no-dangling] [-v] [<object>...]',
    'git hash-object [-t <type>] [-w] [--stdin] [--] <file>...',
    'git ls-files [-c] [-d] [-o] [-i] [-m] [-s] [-u] [-t] [-z] [--exclude-standard] [--full-name] [--] [<file>...]',
    'git ls-remote [--heads] [--tags] [--refs] [-q] [<repository> [<patterns>...]]',
    'git ls-tree [-d] [-r] [-t] [-l] [--name-only] [--abbrev[=<n>]] [--full-tree] <tree-ish> [<path>...]',
    'git merge-base [-a | --all] <commit> <commit>...~git merge-base --is-ancestor <commit> <commit>',
    'git name-rev [--tags] [--name-only] (--all | <commit-ish>...)',
    'git pack-refs [--all]',
    'git prune [-n] [-v] [--expire <time>]',
    'git read-tree [-u] [--reset] [--empty] <tree-ish>',
    'git reflog [show] [<log-options>] [<ref>]~git reflog (list | exists <ref> | expire | delete <ref>@{<n>})',
    'git repack [-a] [-d] [-q]',
    'git rev-list [<options>] <commit>... [--] [<path>...]',
    'git rev-parse [--verify] [--short[=<n>]] [--abbrev-ref] [--show-toplevel] [--git-dir] [--is-inside-work-tree] [<args>...]',
    'git show-ref [--head] [-d] [-s] [--heads] [--tags] [--verify] [-q] [<pattern>...]',
    'git stripspace [-s | --strip-comments]~git stripspace [-c | --comment-lines]',
    'git symbolic-ref [-m <reason>] <name> <ref>~git symbolic-ref [-q] [--short] <name> | git symbolic-ref --delete [-q] <name>',
    'git update-index [--add] [--remove | --force-remove] [--chmod=(+|-)x] [--cacheinfo <mode>,<object>,<path>] [--] [<file>...]',
    'git update-ref [-m <reason>] [--no-deref] (-d <ref> [<old-oid>] | <ref> <new-oid> [<old-oid>])',
    'git var (-l | <variable>)',
    'git version',
    'git whatchanged [<options>]',
    'git write-tree');
  HlpSyn1 : Array[0..HlpN - 1] Of String = (
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '');
  HlpSyn2 : Array[0..HlpN - 1] Of String = (
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '');

Function HlpFind(Const C : String) : LongInt;
Var I : LongInt;
Begin
  HlpFind := -1;
  For I := 0 To HlpN - 1 Do
    If HlpName[I] = C Then
    Begin
      HlpFind := I; Exit;
    End;
End;

{ lignes du synopsis (separees par ~) }
Procedure HlpSynLines(K : LongInt; Var L : TFlat);
Var S, T : String; P, J : LongInt;
Begin
  L.N := 0;
  For J := 0 To 2 Do
  Begin
    If J = 0 Then S := HlpSyn0[K] Else If J = 1 Then S := HlpSyn1[K] Else S := HlpSyn2[K];
    While S <> '' Do
    Begin
      P := Pos('~', S);
      If P = 0 Then
      Begin
        T := S; S := '';
      End
      Else
      Begin
        T := Copy(S, 1, P - 1); Delete(S, 1, P);
      End;
      If T <> '' Then P := FlatAdd(L, T);
    End;
  End;
End;

Procedure ShortUsage(Const C : String);
Var K, I : LongInt; L : TFlat;
Begin
  K := HlpFind(C);
  If K < 0 Then
  Begin
    OutLn('usage: git ' + C + ' [<options>]'); Exit;
  End;
  FlatInit(L);
  HlpSynLines(K, L);
  For I := 0 To L.N - 1 Do
    If I = 0 Then OutLn('usage: ' + L.E^[I].Path) Else OutLn('   or: ' + L.E^[I].Path);
  OutLn('');
  OutLn('    Zero Git : voir ''git help ' + C + ''' pour l''aide en fran'#135'ais.');
  FlatFree(L);
End;

Procedure HlpCatList(Cat : Char; Const Title : String);
Var I : LongInt;
Begin
  OutLn('');
  OutLn(Title);
  For I := 0 To HlpN - 1 Do
    If HlpCat[I] = Cat Then OutLn('   ' + PadR(HlpName[I], 14) + HlpDesc[I]);
End;

Procedure HlpZero;
Begin
  OutLn('Zero Git (git version ' + ZgVersion + ') est le git d''OS2-Zero. Il est compatible');
  OutLn('avec git : m'#136'mes commandes, m'#136'mes options principales, m'#136'mes sorties et m'#136'me');
  OutLn('format de d'#130'p'#147't .git (lisible par le git d''origine et inversement), avec');
  OutLn('quelques ajouts : aide en fran'#135'ais ; ''git citool'' et ''git gui'' lancent');
  OutLn('le client graphique GITCLI ; l''option globale --stderr-to-stdout met la sortie');
  OutLn('d''erreur dans la sortie standard, sans question '#133' la console (Zero Lazygit).');
End;

Procedure HlpMain;
Begin
  OutLn('usage: git [-v | --version] [-h | --help] [-C <path>] [-c <name>=<value>]');
  OutLn('           [-p | --paginate | -P | --no-pager] [--no-replace-objects]');
  OutLn('           [--git-dir=<path>] [--work-tree=<path>] [--namespace=<name>]');
  OutLn('           <command> [<args>]');
  OutLn('');
  HlpZero;
  OutLn('');
  OutLn('Voici les commandes Git courantes, selon la situation :');
  HlpCatList('S', 'commencer une zone de travail');
  HlpCatList('W', 'travailler sur la modification en cours');
  HlpCatList('E', 'examiner l''historique et l'''#130'tat');
  HlpCatList('G', 'faire grandir, marquer et retoucher l''historique commun');
  HlpCatList('C', 'collaborer');
  OutLn('');
  OutLn('''git help -a'' affiche toutes les commandes disponibles ; ''git help <commande>''');
  OutLn('d'#130'crit une commande (synopsis, description, particularit'#130's de Zero Git).');
End;

Procedure HlpAll;
Begin
  OutLn('Voir ''git help <commande>'' pour en savoir plus sur une commande.');
  HlpCatList('S', 'Commandes principales : zone de travail');
  HlpCatList('W', 'Commandes principales : modification en cours');
  HlpCatList('E', 'Commandes principales : historique et '#130'tat');
  HlpCatList('G', 'Commandes principales : historique commun');
  HlpCatList('C', 'Commandes principales : collaboration');
  HlpCatList('A', 'Commandes auxiliaires et autres commandes');
  HlpCatList('P', 'Commandes de bas niveau (plomberie)');
  OutLn('');
  HlpZero;
End;

{ particularites d'OS2-Zero pour certaines commandes }
Procedure HlpNotes(Const C : String);
Begin
  If (C = 'citool') Or (C = 'gui') Then
  Begin
    OutLn('   Lance C:\GITCLI.EXE (client graphique Git d''OS2-Zero, port'#130' de Pasdows 95)');
    OutLn('   sur le d'#130'p'#147't courant. Si GITCLI n''est pas install'#130', un message l''indique.');
  End
  Else If (C = 'push') Or (C = 'fetch') Or (C = 'pull') Or (C = 'clone') Or (C = 'ls-remote') Then
  Begin
    OutLn('   Transports : HTTP et HTTPS (protocole smart de git), d'#130'p'#147't local ');
    OutLn('   (chemin ou file://) et paquet (bundle). Identifiants HTTPS, dans l''ordre :');
    OutLn('   l''URL, les variables GIT_USERNAME et GIT_PASSWORD (ou GITHUB_TOKEN pour ');
    OutLn('   github.com), le fichier .git-credentials du dossier personnel (HOME, ');
    OutLn('   sinon C:\), puis une question '#133' la console (mot de passe non affich'#130').');
    OutLn('   Les identifiants ne sont jamais '#130'crits dans le d'#130'p'#147't ni dans un journal.');
  End
  Else If (C = 'commit') Or (C = 'tag') Or (C = 'merge') Or (C = 'rebase') Or (C = 'notes') Then
  Begin
    OutLn('   '#144'diteur : GIT_EDITOR, core.editor, VISUAL, EDITOR, sinon C:\TEDIT.EXE.');
  End
  Else If C = 'gc' Then
  Begin
    OutLn('   Les objets accessibles sont r'#130'unis dans un seul pack (sans deltas) ; les ');
    OutLn('   r'#130'f'#130'rences sont empaquet'#130'es dans packed-refs.');
  End
  Else If C = 'archive' Then
    OutLn('   Formats : tar, tgz (tar.gz) et zip, comme git.');
End;

Procedure HlpCmd(Const C : String);
Var K, I : LongInt; L : TFlat; Al : String;
Begin
  K := HlpFind(C);
  If K < 0 Then
  Begin
    Al := CfgS('alias.' + C, '');
    If Al <> '' Then
    Begin
      OutLn('''' + C + ''' is aliased to ''' + Al + ''''); Exit;
    End;
    ErrLn('Aucune aide pour ''' + C + ''' : ce n''est pas une commande git. Voir ''git help -a''.');
    Quit(1);
  End;
  FlatInit(L);
  HlpSynLines(K, L);
  OutLn(Clr(CBold, 'NOM'));
  OutLn('   git-' + C + ' - ' + HlpDesc[K]);
  OutLn('');
  OutLn(Clr(CBold, 'SYNOPSIS'));
  For I := 0 To L.N - 1 Do OutLn('   ' + L.E^[I].Path);
  OutLn('');
  OutLn(Clr(CBold, 'DESCRIPTION'));
  OutLn('   ' + HlpDesc[K] + '.');
  HlpNotes(C);
  OutLn('');
  OutLn(Clr(CBold, 'ZERO GIT'));
  OutLn('   Commande compatible avec ''git ' + C + ''' (m'#136'mes options et m'#136'mes sorties) ;');
  OutLn('   ''git ' + C + ' -h'' affiche le r'#130'sum'#130' des options.');
  FlatFree(L);
End;

Procedure CmdHelp;
Var I : LongInt; A, C : String; All : Boolean;
Begin
  C := ''; All := False;
  For I := 1 To NArg - 1 Do
  Begin
    A := Arg[I];
    If (A = '-a') Or (A = '--all') Then All := True
    Else If (A = '-g') Or (A = '--guides') Or (A = '-m') Or (A = '-w') Or (A = '-i') Or (A = '--man') Or (A = '--web') Or (A = '--info') Then
    Else If C = '' Then C := A;
  End;
  If StartsWith(C, 'git-') Then C := Copy(C, 5, 255);
  If C <> '' Then HlpCmd(C)
  Else If All Then HlpAll
  Else HlpMain;
End;

{ ==================================================================== }
{ Programme principal : options globales et repartition                 }
{ ==================================================================== }

Function KrnTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetPID(P : LongInt) : LongInt; External 'DOSCALLS';

{ Sous OS2-Zero, CMD.EXE redirige la sortie standard (> fichier, tube)
  dans le noyau (SetStdHandle) : DosQueryHType(1) repond toujours
  "peripherique". On regarde donc si le processus parent (CMD) tient un
  fichier ouvert en ecriture (KrnTaskCtl 118 : fichiers ouverts, acces et
  PID du proprietaire) : c'est alors la cible de la redirection. }
Function ParentWriting : Boolean;
Var PidI : Array[0..3] Of Word; N, K, R, PPid : LongInt; Nm : Array[0..259] Of Char;
Begin
  ParentWriting := False;
  FillChar(PidI, SizeOf(PidI), 0);
  If DosGetPID(LongInt(@PidI)) <> 0 Then Exit;
  PPid := PidI[2];
  If PPid = 0 Then Exit;
  N := KrnTaskCtl(118, -1, 0, 0);
  If (N <= 0) Or (N > 4096) Then Exit;
  For K := 0 To N - 1 Do
  Begin
    R := KrnTaskCtl(118, K, LongInt(@Nm), 250);
    If R < 0 Then Continue;
    If ((R Shr 8) And $FFFF) <> PPid Then Continue;
    If (R And 3) <> 0 Then
    Begin
      ParentWriting := True; Exit;
    End;
  End;
End;

Function IsConsole(H : LongInt) : Boolean;
Var T, A : LongInt;
Begin
  T := 0; A := 0;
  If DosQueryHType(H, LongInt(@T), LongInt(@A)) <> 0 Then IsConsole := False
  Else IsConsole := (T And 255) = 1;
  If (H = 1) And ((T And 255) = 1) And ParentWriting Then IsConsole := False;
End;

Procedure SetupColor;
Var S : String;
Begin
  If ColorMode = 1 Then UseColor := True
  Else If ColorMode = 0 Then UseColor := False
  Else
  Begin
    S := LowStr(CfgS('color.ui', 'auto'));
    If (S = 'always') Then UseColor := True
    Else If (S = 'never') Or (S = 'false') Or (S = 'no') Or (S = '0') Then UseColor := False
    Else UseColor := OutTty;
    If GetEnvS('NO_COLOR') <> '' Then If S <> 'always' Then UseColor := False;
  End;
End;

Procedure VersionOut;
Begin
  OutLn('git version ' + ZgVersion + ' (Zero Git, OS2-Zero)');
End;

Procedure UnknownCmd(Const C : String);
Begin
  ErrLn('git: ''' + C + ''' is not a git command. See ''git --help''.');
  Quit(1);
End;

{ options courtes groupees (-am msg, -fdx) : Flags sans valeur, Vals avec valeur }
Procedure ExpandShort(Const Flags, Vals : String);
Var I, J, K, N : LongInt; A : String; Out1 : Array[0..MaxArg] Of String; Stop : Boolean;
Begin
  N := 0; Stop := False;
  For I := 0 To NArg - 1 Do
  Begin
    A := Arg[I];
    If A = '--' Then Stop := True;
    If Stop Or (I = 0) Or (Length(A) < 3) Or (A[1] <> '-') Or (A[2] = '-') Or (Pos(A[2], Flags) = 0) Then
    Begin
      If N <= MaxArg Then
      Begin
        Out1[N] := A; Inc(N);
      End;
      Continue;
    End;
    { -abc : chaque lettre ; une lettre a valeur prend le reste }
    J := 2;
    While J <= Length(A) Do
    Begin
      If Pos(A[J], Vals) > 0 Then
      Begin
        If N <= MaxArg Then
        Begin
          Out1[N] := '-' + A[J]; Inc(N);
        End;
        If (J < Length(A)) And (N <= MaxArg) Then
        Begin
          Out1[N] := Copy(A, J + 1, 255); Inc(N);
        End;
        Break;
      End;
      If Pos(A[J], Flags) = 0 Then
      Begin
        { lettre inconnue : laisse tel quel }
        If N <= MaxArg Then
        Begin
          Out1[N] := '-' + Copy(A, J, 255); Inc(N);
        End;
        Break;
      End;
      If N <= MaxArg Then
      Begin
        Out1[N] := '-' + A[J]; Inc(N);
      End;
      Inc(J);
    End;
  End;
  K := N;
  If K > MaxArg Then K := MaxArg;
  For I := 0 To K - 1 Do Arg[I] := Out1[I];
  NArg := K;
End;

Procedure Dispatch;
Var C : String;
Begin
  C := CmdName;
  If C = 'commit' Then ExpandShort('aqvsneiozp', 'mFCct')
  Else If C = 'add' Then ExpandShort('AunvfN', '')
  Else If C = 'rm' Then ExpandShort('fnqr', '')
  Else If C = 'clean' Then ExpandShort('dfnxXqie', '')
  Else If C = 'stash' Then ExpandShort('ukaqp', 'm')
  Else If C = 'branch' Then ExpandShort('dDmMcCfralqt', 'u')
  Else If C = 'grep' Then ExpandShort('inwvlLcIhHEFPqoz', 'efABC')
  Else If C = 'cherry-pick' Then ExpandShort('nxes', 'm')
  Else If C = 'revert' Then ExpandShort('nes', 'm')
  Else If C = 'mv' Then ExpandShort('fknv', '')
  Else If C = 'ls-files' Then ExpandShort('csdmoiktvuz', 'x')
  Else If C = 'tag' Then ExpandShort('adfsv', 'mF')
  Else If C = 'merge' Then ExpandShort('qvn', 'msX')
  Else If C = 'shortlog' Then ExpandShort('snec', '')
  Else If C = 'archive' Then ExpandShort('v', 'o')
  Else If C = 'notes' Then ExpandShort('f', 'mFCc')
  Else If C = 'am' Then ExpandShort('3qs', '')
  Else If C = 'worktree' Then ExpandShort('fqd', 'bB')
  Else If C = 'checkout' Then ExpandShort('qfmtdlp', 'bB')
  Else If C = 'switch' Then ExpandShort('qfmtd', 'cCb')
  Else If C = 'reset' Then ExpandShort('qpN', '')
  Else If C = 'restore' Then ExpandShort('qpSWm', 's')
  Else If C = 'init' Then ExpandShort('q', '')
  Else If C = 'rebase' Then ExpandShort('iqvnfk', 'xsX')
  Else If C = 'clone' Then ExpandShort('qnls', 'obc')
  Else If C = 'fetch' Then ExpandShort('qvpfta', '')
  Else If C = 'push' Then ExpandShort('qvfnu', 'o')
  Else If C = 'pull' Then ExpandShort('qvfr', '')
  Else If C = 'format-patch' Then ExpandShort('qnNks', 'o')
  Else If C = 'log' Then ExpandShort('pq', 'n')
  Else If C = 'show' Then ExpandShort('pqs', '')
  Else If C = 'status' Then ExpandShort('sbvz', '');
  If C = 'init' Then CmdInit
  Else If C = 'add' Then CmdAdd
  Else If C = 'status' Then CmdStatus
  Else If C = 'commit' Then CmdCommit
  Else If C = 'log' Then CmdLog(False, False)
  Else If C = 'whatchanged' Then CmdLog(False, True)
  Else If C = 'show' Then CmdLog(True, False)
  Else If C = 'diff' Then CmdDiff
  Else If C = 'shortlog' Then CmdShortlog
  Else If C = 'rm' Then CmdRm
  Else If C = 'mv' Then CmdMv
  Else If C = 'branch' Then CmdBranch
  Else If C = 'tag' Then CmdTag
  Else If C = 'checkout' Then CmdCheckout(False)
  Else If C = 'switch' Then CmdCheckout(True)
  Else If C = 'restore' Then CmdRestore
  Else If C = 'reset' Then CmdReset
  Else If C = 'config' Then CmdConfig
  Else If C = 'merge' Then CmdMerge
  Else If C = 'cherry-pick' Then CmdPick('cherry-pick')
  Else If C = 'revert' Then CmdPick('revert')
  Else If C = 'rebase' Then CmdRebase
  Else If C = 'stash' Then CmdStash
  Else If C = 'grep' Then CmdGrep
  Else If C = 'clean' Then CmdClean
  Else If C = 'describe' Then CmdDescribe
  Else If C = 'notes' Then CmdNotes
  Else If C = 'bisect' Then CmdBisect
  Else If C = 'worktree' Then CmdWorktree
  Else If C = 'archive' Then CmdArchive
  Else If C = 'bundle' Then CmdBundle
  Else If C = 'apply' Then CmdApply
  Else If C = 'format-patch' Then CmdFormatPatch
  Else If C = 'am' Then CmdAm
  Else If C = 'rev-parse' Then CmdRevParse
  Else If C = 'rev-list' Then CmdRevList
  Else If C = 'cat-file' Then CmdCatFile
  Else If C = 'hash-object' Then CmdHashObject
  Else If C = 'ls-files' Then CmdLsFiles
  Else If C = 'ls-tree' Then CmdLsTree
  Else If C = 'update-ref' Then CmdUpdateRef
  Else If C = 'symbolic-ref' Then CmdSymbolicRef
  Else If C = 'show-ref' Then CmdShowRef
  Else If C = 'for-each-ref' Then CmdForEachRef
  Else If C = 'write-tree' Then CmdWriteTree
  Else If C = 'read-tree' Then CmdReadTree
  Else If C = 'commit-tree' Then CmdCommitTree
  Else If C = 'merge-base' Then CmdMergeBase
  Else If C = 'name-rev' Then CmdNameRev
  Else If C = 'check-ignore' Then CmdCheckIgnore
  Else If C = 'update-index' Then CmdUpdateIndex
  Else If C = 'var' Then CmdVar
  Else If C = 'stripspace' Then CmdStripspace
  Else If C = 'cherry' Then CmdCherry
  Else If C = 'reflog' Then CmdReflog
  Else If C = 'fetch' Then CmdFetch
  Else If C = 'pull' Then CmdPull
  Else If C = 'push' Then CmdPush
  Else If C = 'clone' Then CmdClone
  Else If C = 'ls-remote' Then CmdLsRemote
  Else If C = 'remote' Then CmdRemote
  Else If C = 'gc' Then CmdGc
  Else If C = 'repack' Then CmdRepack
  Else If C = 'pack-refs' Then CmdPackRefs
  Else If C = 'prune' Then CmdPrune
  Else If C = 'count-objects' Then CmdCountObjects
  Else If C = 'fsck' Then CmdFsck
  Else If C = 'blame' Then CmdBlame
  Else If C = 'annotate' Then CmdBlame
  Else If C = 'range-diff' Then CmdRangeDiff
  Else If C = 'submodule' Then CmdSubmodule
  Else If (C = 'citool') Or (C = 'gui') Then CmdGui
  Else If C = 'help' Then CmdHelp
  Else If C = 'version' Then VersionOut
  Else UnknownCmd(C);
End;

Var
  GI : LongInt;
  GA, GV : String;

Begin
  FsAnsi := True;
  DfCtxN := 3;
  AbbrevLen := 7;
  DiffSrcP := 'a/'; DiffDstP := 'b/';
  MergeOurName := 'HEAD';
  ColorMode := -1;
  ErrToOut := False;
  OutTty := IsConsole(1);
  ErrTty := IsConsole(2);
  InTty := IsConsole(0);
  BufInit(CapBuf);
  ParseCmdLine;
  CwdAbs := GetCwd;
  { options globales }
  GI := 0;
  While GI < NArg Do
  Begin
    GA := Arg[GI];
    If (GA = '--version') Or (GA = '-v') Then
    Begin
      VersionOut; Quit(0);
    End
    { /? : aide, comme les autres commandes d'OS2-Zero (git /? = git help) }
    Else If (GA = '--help') Or (GA = '-h') Or (GA = '/?') Then
    Begin
      ArgDel(GI);
      CmdName := 'help';
      Break;
    End
    Else If (GA = '-C') And (GI + 1 < NArg) Then
    Begin
      If Not ChDirTo(Arg[GI + 1]) Then Die('cannot change to ''' + Arg[GI + 1] + ''': No such file or directory');
      CwdAbs := GetCwd;
      ArgDel(GI); ArgDel(GI);
    End
    Else If (GA = '-c') And (GI + 1 < NArg) Then
    Begin
      GV := Arg[GI + 1];
      CfgCmdAdd(GV);
      ArgDel(GI); ArgDel(GI);
    End
    Else If StartsWith(GA, '--git-dir=') Then
    Begin
      SetEnvS('GIT_DIR', Copy(GA, 11, 255)); ArgDel(GI);
    End
    { Zero Git : erreurs dans la sortie standard, pas de question a la
      console (Zero Lazygit capture la sortie de git dans un fichier) }
    Else If GA = '--stderr-to-stdout' Then
    Begin
      ErrToOut := True; ErrTty := False; InTty := False;
      SetEnvS('GIT_TERMINAL_PROMPT', '0');
      ArgDel(GI);
    End
    Else If StartsWith(GA, '--work-tree=') Then
    Begin
      SetEnvS('GIT_WORK_TREE', Copy(GA, 13, 255)); ArgDel(GI);
    End
    Else If (GA = '--no-pager') Or (GA = '-P') Or (GA = '-p') Or (GA = '--paginate') Or
            (GA = '--no-replace-objects') Or (GA = '--literal-pathspecs') Or (GA = '--no-optional-locks') Or
            StartsWith(GA, '--exec-path') Or StartsWith(GA, '--namespace=') Or (GA = '--bare') Then
    Begin
      If GA = '--bare' Then SetEnvS('GIT_DIR', '.');
      ArgDel(GI);
    End
    Else If (GA <> '') And (GA[1] = '-') Then
    Begin
      ErrLn('unknown option: ' + GA);
      ErrLn('usage: git [-v | --version] [-h | --help] [-C <path>] [-c <name>=<value>]');
      ErrLn('           [--exec-path[=<path>]] [--html-path] [--man-path] [--info-path]');
      ErrLn('           [-p | --paginate | -P | --no-pager] [--no-replace-objects] [--no-lazy-fetch]');
      ErrLn('           [--git-dir=<path>] [--work-tree=<path>] [--namespace=<name>]');
      ErrLn('           <command> [<args>]');
      Quit(129);
    End
    Else Break;
  End;
  If CmdName = '' Then
  Begin
    If NArg = 0 Then
    Begin
      CmdName := 'help';
    End
    Else CmdName := Arg[0];
  End
  Else
  Begin
    { --help commande -> help commande }
    Inc(NArg);
    For GI := NArg - 1 DownTo 1 Do Arg[GI] := Arg[GI - 1];
    Arg[0] := 'help';
  End;
  If NArg = 0 Then
  Begin
    NArg := 1; Arg[0] := 'help';
  End;
  { alias }
  If (CmdName <> 'help') And (CmdName <> 'init') And (CmdName <> 'clone') Then ;
  If DiscoverRepo Then ;
  CfgReload;
  { proxy HTTP(S) : http.proxy, sinon les variables habituelles de git }
  ProxyStr := CfgS('http.proxy', '');
  EnvProxy := GetEnvS('https_proxy');
  If EnvProxy = '' Then EnvProxy := GetEnvS('HTTPS_PROXY');
  If EnvProxy = '' Then EnvProxy := GetEnvS('http_proxy');
  If EnvProxy = '' Then EnvProxy := GetEnvS('HTTP_PROXY');
  If EnvProxy = '' Then EnvProxy := GetEnvS('all_proxy');
  If EnvProxy = '' Then EnvProxy := GetEnvS('ALL_PROXY');
  ExpandAlias;
  SetupColor;
  { -h apres la commande : aide courte }
  If (NArg = 2) And (Arg[1] = '-h') Then
  Begin
    ShortUsage(CmdName); Quit(129);
  End;
  { git <commande> /? = git help <commande> (comme --help) }
  If (NArg >= 2) And ((Arg[1] = '--help') Or (Arg[1] = '/?')) Then
  Begin
    Arg[1] := CmdName; Arg[0] := 'help'; CmdName := 'help'; NArg := 2;
  End;
  If StrBool(CfgS('core.quotepath', 'true'), True) Then ;
  Dispatch;
  Quit(ExitCode);
End.

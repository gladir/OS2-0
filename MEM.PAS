{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: MEM - afficher la memoire utilisee et libre d'OS2-Zero
  (memoire physique, processus, DLL, session DOS).
}

{ MEM [/CLASSIFY | /DEBUG | /FREE | /MODULE programme] [/PAGE]

  D'apres MEM.PAS de MSDOS-0 (qui lit la memoire conventionnelle par
  l'INT 12h et la memoire etendue par le pilote XMS). Sous OS2-Zero, la
  memoire est celle du noyau 32 bits : MEM la lit par KrnTaskCtl.

    (sans option)  le resume : memoire physique totale, zone du noyau
                   (0 a 16 Mo), memoire des processus utilisee et libre,
                   tas du noyau, nombre de processus, de fils et de DLL,
                   MEMMAN et MAXWAIT de CONFIG.SYS ; si une session DOS
                   est ouverte, sa memoire conventionnelle (640 Ko).
    /CLASSIFY (/C) les programmes en memoire et la memoire de chacun
                   (fenetre de 4 Mo, tas, grands blocs de DosAllocMem),
                   puis les DLL chargees (base et taille de l'image).
    /DEBUG (/D)    chaque bloc de memoire physique au-dela de 16 Mo : base,
                   taille, genre (programme, DosAllocMem, pile de fil,
                   noyau, machine DOS, DLL) et proprietaire ; puis les
                   blocs (MCB) de la session DOS s'il y en a une.
    /FREE (/F)     les zones libres de la memoire des processus (trous
                   entre les blocs et le haut libre), et les blocs libres
                   de la session DOS.
    /MODULE nom (/M) la memoire d'un programme ou d'une DLL : ses blocs de
                   memoire physique (ou l'image de la DLL), et dans la
                   session DOS les blocs qui portent ce nom.
    /PAGE (/P)     s'arreter a chaque ecran plein (une touche continue,
                   Echap arrete).

  Operations du noyau (KrnTaskCtl) : 34 etat du systeme, 35 processus,
  100 MAXWAIT, 101 MEMMAN, 102 modules (DLL), 103 blocs de memoire
  physique, 104 blocs (MCB) de la session DOS.

  OS2-Zero n'a pas de fichier d'echange (SWAPPER.DAT) : toute la memoire
  est physique ; MEMMAN= de CONFIG.SYS est lu et affiche, sans effet sur
  la pagination.

  Dans une session DOS, MEM est la commande interne de l'interpreteur
  (memes options : /C /D /F /M nom, /P accepte). }

Program MemInfo;

{$R-,S-,I-}

Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KbdCharIn(PKey, Wait, H : LongInt) : LongInt; External 'KBDCALLS';

Const
  MaxBlk = 1024;

Var
  Sys : Array[0..15] Of LongInt;
  Sum : Array[0..7] Of LongInt;
  Rec : Array[0..63] Of LongInt;
  Blk : Array[0..15] Of LongInt;
  BBase, BSize : Array[0..MaxBlk - 1] Of LongInt;
  NBlk : LongInt;
  Opt : LongInt;          { 1 /C, 2 /D, 4 /F, 8 /M }
  PageOn : Boolean;
  Lines : LongInt;
  Modu : String;
  I, K : LongInt;
  A, U : String;
  Quit : Boolean;

Function StrToUpper(S : String) : String;
Var J : Integer;
Begin
  For J := 1 To Length(S) Do S[J] := UpCase(S[J]);
  StrToUpper := S;
End;

Function IntStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IntStr := S;
End;

{ nombre avec espace des milliers }
Function Num(V : LongInt) : String;
Var S, R : String; J : Integer;
Begin
  S := IntStr(V);
  R := '';
  For J := Length(S) DownTo 1 Do
  Begin
    R := S[J] + R;
    If ((Length(S) - J) Mod 3 = 2) And (J > 1) And (S[J - 1] <> '-') Then R := ' ' + R;
  End;
  Num := R;
End;

Function PadL(S : String; N : Integer) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  PadL := S;
End;

Function PadR(S : String; N : Integer) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function Hex(V : LongInt; D : Integer) : String;
Const H : Array[0..15] Of Char = '0123456789ABCDEF';
Var S : String; J : Integer;
Begin
  S := '';
  For J := 1 To D Do
  Begin
    S := H[V And 15] + S;
    V := V Shr 4;
  End;
  Hex := S;
End;

Function Kb(V : LongInt) : String;
Begin
  Kb := PadL(Num(V), 11) + ' Ko';
End;

{ chaine ASCIIZ a l'adresse P }
Function AZ(Var Src; Off, Max : LongInt) : String;
Var B : Array[0..255] Of Byte; S : String; J : LongInt;
Begin
  Move(Src, B, Off + Max);
  S := '';
  J := 0;
  While (J < Max) And (B[Off + J] <> 0) Do
  Begin
    S := S + Chr(B[Off + J]);
    Inc(J);
  End;
  AZ := S;
End;

{ une ligne ; /PAGE : pause a chaque ecran }
Procedure Line(S : String);
Var Key : Array[0..9] Of Byte;
Begin
  If Quit Then Exit;
  WriteLn(S);
  Inc(Lines);
  If PageOn And (Lines >= 23) Then
  Begin
    Write('Appuyez sur une touche pour continuer (', #144, 'chap = fin)...');
    FillChar(Key, 10, 0);
    KbdCharIn(LongInt(@Key), 0, 0);
    WriteLn;
    If Key[0] = 27 Then Quit := True;
    Lines := 0;
  End;
End;

Procedure Help;
Begin
  WriteLn('MEM : Cette commande permet d''afficher la m'#130'moire utilis'#130'e et libre.');
  WriteLn;
  WriteLn('Syntaxe : MEM [/CLASSIFY | /DEBUG | /FREE | /MODULE programme] [/PAGE]');
  WriteLn;
  WriteLn('  /CLASSIFY (/C)   les programmes et les DLL en m'#130'moire, avec leur taille');
  WriteLn('  /DEBUG (/D)      chaque bloc de m'#130'moire physique et son propri'#130'taire');
  WriteLn('  /FREE (/F)       les zones de m'#130'moire libres');
  WriteLn('  /MODULE nom (/M) la m'#130'moire d''un programme ou d''une DLL');
  WriteLn('  /PAGE (/P)       s''arr'#136'ter '#133' chaque '#130'cran plein');
  WriteLn;
  WriteLn('Dans une session DOS, MEM est la commande interne (m'#136'mes options).');
End;

Function KindName(K : LongInt) : String;
Begin
  Case K Of
    1 : KindName := 'programme';
    2 : KindName := 'DosAllocMem';
    3 : KindName := 'pile de fil';
    4 : KindName := 'noyau';
    5 : KindName := 'machine DOS';
    6 : KindName := 'DLL';
  Else
    KindName := 'syst'#138'me';
  End;
End;

{ blocs de memoire physique tries par adresse }
Procedure LoadBlocks;
Var J, T, X : LongInt;
Begin
  NBlk := 0;
  J := 0;
  While (NBlk < MaxBlk) And (KTaskCtl(103, J, LongInt(@Blk), 0) = 1) Do
  Begin
    BBase[NBlk] := Blk[0]; BSize[NBlk] := Blk[1];
    Inc(NBlk); Inc(J);
  End;
  For J := 1 To NBlk - 1 Do
  Begin
    T := J;
    While (T > 0) And (BBase[T - 1] > BBase[T]) Do
    Begin
      X := BBase[T]; BBase[T] := BBase[T - 1]; BBase[T - 1] := X;
      X := BSize[T]; BSize[T] := BSize[T - 1]; BSize[T - 1] := X;
      Dec(T);
    End;
  End;
End;

Procedure MemManLine;
Var F, Nb : LongInt; S : String;
Begin
  F := KTaskCtl(101, 0, 0, 0);
  If (F And 1) <> 0 Then S := 'SWAP' Else S := 'NOSWAP';
  If (F And 2) <> 0 Then S := S + ',MOVE' Else S := S + ',NOMOVE';
  If (F And 4) <> 0 Then S := S + ',COMMIT';
  If (F And 8) <> 0 Then S := S + ',PROTECT';
  If (F And $100) = 0 Then S := S + '  (valeur par d'#130'faut)';
  Line('MEMMAN = ' + S);
  Line('         (pas de fichier d'''#130'change : toute la m'#130'moire est physique)');
  Nb := 0;
  F := KTaskCtl(100, 0, LongInt(@Nb), 0);
  Line('MAXWAIT = ' + IntStr(F) + ' s  (' + Num(Nb) + ' t'#131'che(s) relanc'#130'e(s) depuis le d'#130'marrage)');
End;

{ session DOS : blocs (MCB) ; Mode 0 resume, 1 /DEBUG, 2 /FREE, 3 /MODULE }
Procedure DosBlocks(Mode : LongInt);
Var J, Fr, Mx, N : LongInt; Nm, Own : String;
Begin
  If KTaskCtl(104, 0, LongInt(@Blk), 0) <> 1 Then
  Begin
    If Mode <> 0 Then
    Begin
      Line('');
      Line('(pas de session DOS ouverte)');
    End;
    Exit;
  End;
  Line('');
  Line('Session DOS : m'#130'moire conventionnelle');
  If Mode = 1 Then
  Begin
    Line('  Segment  Taille (octets)  Propri'#130'taire  Nom');
    Line('  -------  ---------------  ------------  --------');
  End;
  J := 0; Fr := 0; Mx := 0; N := 0;
  While KTaskCtl(104, J, LongInt(@Blk), 0) = 1 Do
  Begin
    Nm := AZ(Blk, 16, 8);
    If Blk[1] = 0 Then Own := 'libre'
    Else If Blk[1] = 8 Then Own := 'DOS'
    Else Own := Hex(Blk[1], 4) + 'h';
    If Blk[1] = 0 Then
    Begin
      Fr := Fr + Blk[2] * 16;
      If Blk[2] * 16 > Mx Then Mx := Blk[2] * 16;
    End;
    Case Mode Of
      1 : Line('  ' + Hex(Blk[0] + 1, 4) + 'h    ' + PadL(Num(Blk[2] * 16), 15) + '  ' +
               PadR(Own, 12) + '  ' + Nm);
      2 : If Blk[1] = 0 Then
          Begin
            Line('  ' + Hex(Blk[0] + 1, 4) + 'h    ' + PadL(Num(Blk[2] * 16), 15));
            Inc(N);
          End;
      3 : If (Nm <> '') And ((StrToUpper(Nm) = Modu) Or (StrToUpper(Nm) + '.EXE' = Modu) Or
             (StrToUpper(Nm) + '.COM' = Modu)) Then
          Begin
            Line('  ' + Hex(Blk[0] + 1, 4) + 'h    ' + PadL(Num(Blk[2] * 16), 15) + '  (session DOS)');
            Inc(N);
          End;
    End;
    Inc(J);
  End;
  Line(PadL(Num(655360), 11) + ' octets de m'#130'moire conventionnelle');
  Line(PadL(Num(Fr), 11) + ' octets libres (' + Num(Mx) + ' pour le plus grand programme)');
  If (Mode = 2) And (N = 0) Then Line('  (aucun bloc libre)');
End;

Procedure Summary;
Var J, NDll, DllSz : LongInt; Thr : Array[0..4] Of LongInt;
Begin
  KTaskCtl(34, LongInt(@Sys), 0, 0);
  KTaskCtl(103, -1, LongInt(@Sum), 0);
  NDll := 0; DllSz := 0; J := 0;
  While KTaskCtl(102, J, LongInt(@Rec), 0) >= 0 Do
  Begin
    If KTaskCtl(102, J, LongInt(@Rec), 0) = 1 Then
    Begin
      Inc(NDll); DllSz := DllSz + Rec[1];
    End;
    Inc(J);
  End;
  Line('');
  Line('M'#130'moire physique totale ...............' + Kb(Sys[3]));
  Line('  noyau, DLL du syst'#138'me, VGA (0-16 Mo) ' + Kb(Sum[0] Div 1024));
  Line('  zone des processus ..................' + Kb(Sys[5]));
  Line('    utilis'#130'e (' + PadL(Num(Sum[2]), 4) + ' blocs) .............' + Kb(Sys[5] - Sys[4]));
  Line('    libre ..............................' + Kb(Sys[4]));
  Line('Tas du noyau ...........................' + Kb(Sys[6] Div 1024));
  Line('  utilis'#130' ..............................' + Kb(Sys[7] Div 1024));
  Line('  dont processus .......................' + Kb(Sys[8] Div 1024));
  If Sys[12] > 0 Then
    Line('Disque virtuel en m'#130'moire ..............' + Kb(Sys[12] Div 1024));
  Line('Images des DLL (' + PadL(Num(NDll), 3) + ') ...................' + Kb(DllSz Div 1024));
  Line('');
  Line('Processus : ' + Num(Sys[10]) + '   Fils : ' + Num(Sys[9]) + '   Handles : ' + Num(Sys[11]));
  { THREADS= et TIMESLICE= de CONFIG.SYS (KrnTaskCtl 112) }
  KTaskCtl(112, LongInt(@Thr), 0, 0);
  Line('THREADS=' + Num(Thr[0]) + ' (' + Num(Thr[3]) + ' fils actifs, ' + Num(Thr[4]) +
       ' au plus dans le noyau)   TIMESLICE=' + Num(Thr[1]) + ',' + Num(Thr[2]) + ' ms');
  MemManLine;
  DosBlocks(0);
End;

Procedure Classify;
Var J, N, Tot : LongInt; S : String;
Begin
  Line('');
  Line('Programme        PID  Fils   M'#130'moire (octets)  Image (octets)');
  Line('---------------  ----  ----  -----------------  --------------');
  N := 0; Tot := 0;
  For J := 0 To 63 Do
    If KTaskCtl(35, J, LongInt(@Rec), 0) = 1 Then
    Begin
      S := AZ(Rec, 32, 63);
      If (Rec[6] And 4) <> 0 Then S := S + ' (DOS)';
      Line(PadR(Copy(S, 1, 15), 15) + '  ' + PadL(IntStr(Rec[0]), 4) + '  ' +
           PadL(IntStr(Rec[2]), 4) + '  ' + PadL(Num(Rec[4]), 17) + '  ' + PadL(Num(Rec[7]), 14));
      Inc(N); Tot := Tot + Rec[4];
    End;
  Line('Total : ' + Num(Tot) + ' octets pour ' + Num(N) + ' programme(s)');
  Line('');
  Line('DLL              Base       Taille (octets)  Chemin');
  Line('---------------  ---------  ---------------  ----------------------');
  J := 0; N := 0; Tot := 0;
  While KTaskCtl(102, J, LongInt(@Rec), 0) >= 0 Do
  Begin
    If KTaskCtl(102, J, LongInt(@Rec), 0) = 1 Then
    Begin
      Line(PadR(Copy(AZ(Rec, 8, 64), 1, 15), 15) + '  ' + Hex(Rec[0], 8) + 'h  ' +
           PadL(Num(Rec[1]), 15) + '  ' + Copy(AZ(Rec, 72, 128), 1, 30));
      Inc(N); Tot := Tot + Rec[1];
    End;
    Inc(J);
  End;
  Line('Total : ' + Num(Tot) + ' octets pour ' + Num(N) + ' DLL');
  DosBlocks(0);
End;

Procedure Debug;
Var J, Tot : LongInt; S : String;
Begin
  KTaskCtl(103, -1, LongInt(@Sum), 0);
  Line('');
  Line('Zone des processus : ' + Hex(Sum[0], 8) + 'h '#133' ' + Hex(Sum[1], 8) + 'h');
  Line('');
  Line('Base       Taille (octets)  Genre         PID   Propri'#130'taire');
  Line('---------  ---------------  ------------  ----  ----------------');
  J := 0; Tot := 0;
  While KTaskCtl(103, J, LongInt(@Blk), 0) = 1 Do
  Begin
    If Blk[3] >= 0 Then S := IntStr(Blk[3]) Else S := '-';
    Line(Hex(Blk[0], 8) + 'h  ' + PadL(Num(Blk[1]), 15) + '  ' + PadR(KindName(Blk[2]), 12) + '  ' +
         PadL(S, 4) + '  ' + AZ(Blk, 16, 48));
    Tot := Tot + Blk[1];
    Inc(J);
  End;
  Line('Total : ' + Num(Tot) + ' octets dans ' + Num(J) + ' bloc(s)');
  Line('');
  MemManLine;
  DosBlocks(1);
End;

Procedure Free;
Var J, P, Tot, N : LongInt;
Begin
  KTaskCtl(103, -1, LongInt(@Sum), 0);
  LoadBlocks;
  Line('');
  Line('Zones libres de la m'#130'moire des processus :');
  Line('  Base       Taille (octets)');
  Line('  ---------  ---------------');
  P := Sum[0]; Tot := 0; N := 0;
  For J := 0 To NBlk - 1 Do
  Begin
    If (BBase[J] > P) And (BBase[J] <= Sum[1]) Then
    Begin
      Line('  ' + Hex(P, 8) + 'h  ' + PadL(Num(BBase[J] - P), 15));
      Tot := Tot + BBase[J] - P; Inc(N);
    End;
    If BBase[J] + BSize[J] > P Then P := BBase[J] + BSize[J];
  End;
  If P < Sum[1] Then
  Begin
    Line('  ' + Hex(P, 8) + 'h  ' + PadL(Num(Sum[1] - P), 15));
    Tot := Tot + Sum[1] - P; Inc(N);
  End;
  Line('Total libre : ' + Num(Tot) + ' octets dans ' + Num(N) + ' zone(s)');
  DosBlocks(2);
End;

Procedure Module;
Var J, N, Tot : LongInt; S : String;
Begin
  Line('');
  Line('Module ' + Modu + ' :');
  N := 0; Tot := 0;
  { DLL }
  J := 0;
  While KTaskCtl(102, J, LongInt(@Rec), 0) >= 0 Do
  Begin
    If KTaskCtl(102, J, LongInt(@Rec), 0) = 1 Then
    Begin
      S := StrToUpper(AZ(Rec, 8, 64));
      If (S = Modu) Or (S = Modu + '.DLL') Then
      Begin
        Line('  ' + Hex(Rec[0], 8) + 'h  ' + PadL(Num(Rec[1]), 15) + '  image de la DLL (' +
             AZ(Rec, 72, 128) + ')');
        Inc(N); Tot := Tot + Rec[1];
      End;
    End;
    Inc(J);
  End;
  { programmes }
  For J := 0 To 63 Do
    If KTaskCtl(35, J, LongInt(@Rec), 0) = 1 Then
    Begin
      S := StrToUpper(AZ(Rec, 32, 63));
      If (S = Modu) Or (S = Modu + '.EXE') Then
        Line('  processus ' + IntStr(Rec[0]) + ' : ' + Num(Rec[4]) + ' octets en tout, ' +
             IntStr(Rec[2]) + ' fil(s)');
    End;
  J := 0;
  While KTaskCtl(103, J, LongInt(@Blk), 0) = 1 Do
  Begin
    S := StrToUpper(AZ(Blk, 16, 48));
    If (Blk[2] In [1, 2, 3]) And ((S = Modu) Or (S = Modu + '.EXE')) Then
    Begin
      Line('  ' + Hex(Blk[0], 8) + 'h  ' + PadL(Num(Blk[1]), 15) + '  ' + KindName(Blk[2]));
      Inc(N); Tot := Tot + Blk[1];
    End;
    Inc(J);
  End;
  If N = 0 Then Line('  (aucun bloc de m'#130'moire physique : module absent ou dans le tas du noyau)')
  Else Line('Total : ' + Num(Tot) + ' octets dans ' + Num(N) + ' bloc(s)');
  DosBlocks(3);
End;

Begin
  Opt := 0; PageOn := False; Modu := ''; Lines := 0; Quit := False;
  I := 1;
  While I <= ParamCount Do
  Begin
    A := ParamStr(I);
    U := StrToUpper(A);
    K := Pos(':', U);
    If (K > 0) And (Copy(U, 1, 1) = '/') Then
    Begin
      Modu := Copy(U, K + 1, 255);
      U := Copy(U, 1, K - 1);
    End;
    If (U = '/?') Or (U = '-?') Or (U = '/H') Or (U = '/HELP') Then
    Begin
      Help;
      Halt(0);
    End
    Else If (U = '/C') Or (U = '/CLASSIFY') Then Opt := Opt Or 1
    Else If (U = '/D') Or (U = '/DEBUG') Then Opt := Opt Or 2
    Else If (U = '/F') Or (U = '/FREE') Then Opt := Opt Or 4
    Else If (U = '/M') Or (U = '/MODULE') Then
    Begin
      Opt := Opt Or 8;
      If (Modu = '') And (I < ParamCount) Then
      Begin
        Inc(I);
        Modu := StrToUpper(ParamStr(I));
      End;
    End
    Else If (U = '/P') Or (U = '/PAGE') Then PageOn := True
    Else
    Begin
      WriteLn('SYS1003: La syntaxe de la commande est incorrecte : ', A);
      Halt(1);
    End;
    Inc(I);
  End;
  If ((Opt And 8) <> 0) And (Modu = '') Then
  Begin
    WriteLn('SYS1003: /MODULE demande un nom de programme.');
    Halt(1);
  End;
  { une seule option d'affichage a la fois (la premiere de la liste) }
  If (Opt And 1) <> 0 Then Classify
  Else If (Opt And 2) <> 0 Then Debug
  Else If (Opt And 4) <> 0 Then Free
  Else If (Opt And 8) <> 0 Then Module
  Else Summary;
End.

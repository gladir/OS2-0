{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CACHE - parametres de l'antememoire du systeme de fichiers
  HPFS (ecriture differee).
}

{ CACHE [/LAZY:etat] [/MAXAGE:temps] [/DISKIDLE:temps] [/BUFFERIDLE:temps]

  Comme la commande CACHE d'OS/2 Warp, ce programme regle l'antememoire
  de HPFS.IFS :

    /LAZY:ON|OFF      ecriture differee (lazy write) : une ecriture de
                      quelques secteurs ne va pas tout de suite au disque,
                      elle reste dans l'antememoire marquee « a ecrire » ;
                      OFF ecrit aussitot tout ce qui attend.
    /MAXAGE:temps     age maximal (millisecondes) d'un secteur a ecrire :
                      au-dela, il est ecrit meme si le disque travaille.
    /DISKIDLE:temps   duree (ms) sans activite du disque apres laquelle les
                      secteurs a ecrire partent.
    /BUFFERIDLE:temps duree (ms) sans nouvelle ecriture dans un tampon apres
                      laquelle il peut partir (500 ms par defaut).

  Sans parametre, CACHE affiche les valeurs en vigueur et l'etat de
  l'antememoire (secteurs, succes, echecs, secteurs en attente).

  Fonctionnement sous OS2-Zero
  ----------------------------
  - Les parametres passent par DosFSCtl, fonction 8003h, routee vers le
    systeme de fichiers de l'unite (DOSCALLS -> KrnDiskCtl 19 -> FS_FSCTL
    de HPFS.IFS). Le bloc de parametres est [hVPB, LAZY, MAXAGE, DISKIDLE,
    BUFFERIDLE] (-1 : valeur inchangee) ; HPFS.IFS rend 44 octets : lazy,
    maxage, diskidle, bufferidle, secteurs en attente, taille de
    l'antememoire, succes, echecs, PID du demon, demon vivant, ecritures
    differees depuis le demarrage.
  - Le code des DLL n'est pas preempte et un FSD n'a pas de fil a lui :
    pour que les secteurs en attente partent meme si plus personne
    n'ecrit, il faut un demon. Quand l'ecriture differee est active et
    qu'aucun demon n'est vivant, CACHE se relance lui-meme detache
    (DosExecPgm, EXEC_BACKGROUND) avec /DAEMON. Le demon appelle DosFSCtl
    8004h (« battement » : HPFS.IFS ecrit ce qui doit l'etre selon MAXAGE,
    DISKIDLE et BUFFERIDLE) puis dort (BUFFERIDLE / 2, 250 ms au plus). Il
    se termine quand l'ecriture differee est coupee et que plus rien
    n'attend.
  - Comme sous OS/2, on peut mettre la commande dans CONFIG.SYS :
    RUN=C:\CACHE.EXE /LAZY:ON
  - L'arret du systeme (FS_SHUTDOWN) ecrit tous les secteurs en attente.
  - Les parametres sont communs a tous les volumes HPFS : la premiere
    unite HPFS trouvee (C: d'abord) sert de route.
}

Program Cache;

{$R-,S-,I-}

Function DosFSCtl(PData, CbData, PcbData, PParm, CbParm, PcbParm, Func, PRoute, H, Method : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';

Const
  FSCTL_LAZY  = $8003;
  FSCTL_TICK  = $8004;
  SAME        = -1;

Var
  Route   : Array[0..3] Of Char;
  Parm    : Array[0..4] Of LongInt;
  Data    : Array[0..10] Of LongInt;
  Got     : LongInt;
  Lazy, MaxAge, DiskIdle, BufIdle : LongInt;
  I, R    : LongInt;
  S, U    : String;
  Daemon, Bad, Any : Boolean;

Function UpStr(S : String) : String;
Var I : Integer;
Begin
  For I := 1 To Length(S) Do
    If (S[I] >= 'a') And (S[I] <= 'z') Then S[I] := Chr(Ord(S[I]) - 32);
  UpStr := S;
End;

Function Num(L : LongInt) : String;
Var S : String;
Begin
  Str(L, S);
  Num := S;
End;

{ DosFSCtl 8003h sur l'unite de Route ; Lz : -1, 0 ou 1 }
Function Query(Lz, Ma, Di, Bi : LongInt) : LongInt;
Begin
  Parm[0] := 0; Parm[1] := Lz; Parm[2] := Ma; Parm[3] := Di; Parm[4] := Bi;
  Got := 0;
  Query := DosFSCtl(LongInt(@Data), SizeOf(Data), LongInt(@Got),
                    LongInt(@Parm), SizeOf(Parm), 0, FSCTL_LAZY,
                    LongInt(@Route), 0, 2);
End;

{ Trouver une unite HPFS (C: d'abord) }
Function FindHpfs : Boolean;
Var C : Char;
Begin
  FindHpfs := True;
  Route[1] := ':'; Route[2] := #0; Route[3] := #0;
  For C := 'C' To 'Z' Do
  Begin
    Route[0] := C;
    If Query(SAME, SAME, SAME, SAME) = 0 Then Exit;
  End;
  FindHpfs := False;
End;

{ temps en millisecondes ; -2 si invalide }
Function ParseTime(S : String) : LongInt;
Var V : LongInt; E : Integer;
Begin
  Val(S, V, E);
  If (E <> 0) Or (V < 1) Or (V > 3600000) Then ParseTime := -2
  Else ParseTime := V;
End;

Procedure Help;
Begin
  WriteLn('CACHE   Cette commande permet de r'#130'gler l''ant'#130'm'#130'moire du syst'#138'me de');
  WriteLn('        fichiers HPFS (OS2-Zero) : '#130'criture diff'#130'r'#130'e et d'#130'lais.');
  WriteLn;
  WriteLn('Syntaxe : CACHE [/LAZY:'#130'tat] [/MAXAGE:temps] [/DISKIDLE:temps]');
  WriteLn('                [/BUFFERIDLE:temps]');
  WriteLn;
  WriteLn('  /LAZY:ON|OFF       Active ou d'#130'sactive l'''#130'criture diff'#130'r'#130'e.');
  WriteLn('  /MAXAGE:temps      Temps (ms) apr'#138's lequel un tampon modifi'#130' est '#130'crit');
  WriteLn('                     sur le disque (5000 par d'#130'faut).');
  WriteLn('  /DISKIDLE:temps    Temps (ms) d''inactivit'#130' du disque avant l'''#130'criture');
  WriteLn('                     des tampons (1000 par d'#130'faut).');
  WriteLn('  /BUFFERIDLE:temps  Temps (ms) sans '#130'criture dans un tampon avant qu''il');
  WriteLn('                     puisse '#136'tre '#130'crit (500 par d'#130'faut).');
  WriteLn;
  WriteLn('Sans param'#138'tre, CACHE affiche les valeurs en vigueur.');
  WriteLn('Dans CONFIG.SYS : RUN=C:\CACHE.EXE /LAZY:ON');
End;

Function Pct(A, T : LongInt) : LongInt;
Begin
  If T > 1000000 Then Pct := A Div (T Div 100) Else Pct := A * 100 Div T;
End;

Procedure Show;
Var T : LongInt;
Begin
  WriteLn('Ant'#130'm'#130'moire HPFS (unit'#130' ', Route[0], ':)');
  If Data[0] <> 0 Then WriteLn('  Ecriture diff'#130'r'#130'e (LAZY)    : ACTIVE')
  Else WriteLn('  Ecriture diff'#130'r'#130'e (LAZY)    : INACTIVE');
  WriteLn('  Age maximal (MAXAGE)        : ', Data[1], ' ms');
  WriteLn('  Disque inactif (DISKIDLE)   : ', Data[2], ' ms');
  WriteLn('  Tampon inactif (BUFFERIDLE) : ', Data[3], ' ms');
  WriteLn('  Taille de l''ant'#130'm'#130'moire    : ', Data[5], ' secteurs (', Data[5] Div 2, ' Ko)');
  T := Data[6] + Data[7];
  If T > 0 Then
    WriteLn('  Lectures trouv'#130'es          : ', Data[6], ' sur ', T, ' (', Pct(Data[6], T), ' %)')
  Else
    WriteLn('  Lectures trouv'#130'es          : 0');
  WriteLn('  Secteurs '#133' '#130'crire          : ', Data[4]);
  WriteLn('  Ecritures diff'#130'r'#130'es         : ', Data[10]);
  If Data[9] <> 0 Then WriteLn('  D'#130'mon d'''#130'criture           : processus ', Data[8])
  Else WriteLn('  D'#130'mon d'''#130'criture           : aucun');
End;

{ Lancer le demon (copie detachee de ce programme) }
Procedure StartDaemon;
Var
  Obj : Array[0..63] Of Char;
  PName, PArg : Array[0..299] Of Char;
  Res : Array[0..1] Of LongInt;
  P : String;
  K : Integer;
Begin
  P := ParamStr(0);
  If P = '' Then P := 'C:\CACHE.EXE';
  For K := 1 To Length(P) Do PName[K - 1] := P[K];
  PName[Length(P)] := #0;
  For K := 1 To Length(P) Do PArg[K - 1] := P[K];
  PArg[Length(P)] := #0;
  S := '/DAEMON';
  For K := 1 To Length(S) Do PArg[Length(P) + K] := S[K];
  PArg[Length(P) + Length(S) + 1] := #0;
  PArg[Length(P) + Length(S) + 2] := #0;
  Res[0] := 0; Res[1] := 0;
  R := DosExecPgm(LongInt(@Obj), SizeOf(Obj), 4, LongInt(@PArg), 0,
                  LongInt(@Res), LongInt(@PName));
  If R <> 0 Then
    WriteLn('SYS', R, ': Impossible de lancer le d'#130'mon d'''#130'criture diff'#130'r'#130'e.')
  Else
    WriteLn('D'#130'mon d'''#130'criture diff'#130'r'#130'e lanc'#130' (processus ', Res[0], ').');
End;

{ Boucle du demon : battement 8004h, puis sommeil }
Procedure RunDaemon;
Var D : Array[0..3] Of LongInt; W : LongInt;
Begin
  Repeat
    Got := 0;
    D[0] := 0; D[1] := 0; D[2] := 0; D[3] := 500;
    R := DosFSCtl(LongInt(@D), SizeOf(D), LongInt(@Got), LongInt(@Parm),
                  SizeOf(Parm), 0, FSCTL_TICK, LongInt(@Route), 0, 2);
    If R <> 0 Then Exit;
    { ecriture differee coupee et plus rien en attente : fin }
    If (D[0] = 0) And (D[1] = 0) Then Exit;
    W := D[3] Div 2;
    If W > 250 Then W := 250;
    If W < 20 Then W := 20;
    DosSleep(W);
  Until False;
End;

BEGIN
  Lazy := SAME; MaxAge := SAME; DiskIdle := SAME; BufIdle := SAME;
  Daemon := False; Bad := False; Any := False;
  For I := 1 To ParamCount Do
  Begin
    S := ParamStr(I);
    U := UpStr(S);
    If (U = '/?') Or (U = '-H') Or (U = '--HELP') Then
    Begin
      Help;
      Halt(0);
    End
    Else If U = '/DAEMON' Then Daemon := True
    Else If (U = '/LAZY:ON') Or (U = '/LAZY') Then Begin Lazy := 1; Any := True; End
    Else If U = '/LAZY:OFF' Then Begin Lazy := 0; Any := True; End
    Else If Copy(U, 1, 8) = '/MAXAGE:' Then
    Begin
      MaxAge := ParseTime(Copy(U, 9, 20)); Any := True;
      If MaxAge = -2 Then Bad := True;
    End
    Else If Copy(U, 1, 10) = '/DISKIDLE:' Then
    Begin
      DiskIdle := ParseTime(Copy(U, 11, 20)); Any := True;
      If DiskIdle = -2 Then Bad := True;
    End
    Else If Copy(U, 1, 12) = '/BUFFERIDLE:' Then
    Begin
      BufIdle := ParseTime(Copy(U, 13, 20)); Any := True;
      If BufIdle = -2 Then Bad := True;
    End
    Else
    Begin
      WriteLn('SYS1003: Param'#138'tre incorrect : ', S);
      Bad := True;
    End;
    If Bad Then
    Begin
      If Copy(U, 1, 1) = '/' Then
        WriteLn('SYS1003: Valeur incorrecte (1 '#133' 3600000 ms ; ON ou OFF) : ', S);
      Halt(1);
    End;
  End;

  If Not FindHpfs Then
  Begin
    If Not Daemon Then
      WriteLn('SYS0124: Aucune unit'#130' HPFS : l''ant'#130'm'#130'moire HPFS n''est pas charg'#130'e (IFS=HPFS.IFS).');
    Halt(1);
  End;

  If Daemon Then
  Begin
    RunDaemon;
    Halt(0);
  End;

  If Any Then
  Begin
    R := Query(Lazy, MaxAge, DiskIdle, BufIdle);
    If R <> 0 Then
    Begin
      WriteLn('SYS', R, ': Impossible de modifier les param'#138'tres de l''ant'#130'm'#130'moire.');
      Halt(1);
    End;
    If Lazy = 0 Then WriteLn('Ecriture diff'#130'r'#130'e d'#130'sactiv'#130'e : les tampons en attente sont '#130'crits.');
    { demon necessaire ? }
    If (Data[0] <> 0) And (Data[9] = 0) Then StartDaemon;
  End;
  Show;
END.

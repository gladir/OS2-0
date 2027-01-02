{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SMPTEST - etat des processeurs d'OS2-Zero et essai de
                calcul en parallele (noyau multiprocesseur).
}

{ Demande 398 : le noyau d'OS2-Zero demarre les autres processeurs (AP)
  d'une machine multiprocesseur (ACPI MADT ou table MP d'Intel, INIT-SIPI-
  SIPI) et leur confie les programmes de calcul interrompus dans leur
  propre code (voir la partie 4b de KERNEL/OS2KRNL.PAS). SMPTEST montre ce
  que le noyau a trouve et mesure le gain :

    SMPTEST              processeurs detectes et en service, source
                         (ACPI ou table MP), mode (SMP ou PARK),
                         QSV_NUMPROCESSORS (DosQuerySysInfo 26), puis
                         une ligne par processeur : etat, APIC, occupation
                         mesuree pendant une seconde, programme en cours
                         (PID), taches recues et rendues ;
    SMPTEST /CALCUL[:n]  le meme calcul entier (n parts de 10 millions de
                         tours, 8 par defaut) fait d'abord par un seul fil,
                         puis reparti sur un fil par processeur en service
                         (DosCreateThread) : temps, gain, et comparaison des
                         resultats (ils doivent etre identiques) ;
    SMPTEST /CHARGE[:s]  occupe un processeur pendant environ s secondes
                         (30 par defaut) sans appeler le systeme : pour voir
                         les historiques du Gestionnaire des taches (lancer
                         par DETACH, une fois par processeur a occuper) ;
    SMPTEST /MODE:SMP    les programmes vont sur les AP (KrnTaskCtl 243) ;
    SMPTEST /MODE:PARK   les AP restent en attente, tout revient au
                         processeur 0 (pour comparer) ;
    SMPTEST /?           aide.

  Fonctions du noyau : KrnTaskCtl 240 (etat general, 16 LongInt), 241
  (un processeur), 243 (mode). Le programme est un programme texte (VIO)
  ordinaire : aucune instruction privilegiee, rien de particulier pour
  aller sur un AP ; c'est le noyau qui l'y envoie. }

Program SMPTEST;

{$R-,S-,I-}

Const
  MaxFils = 16;
  TOURS = 1000;                     { tours de la boucle interieure }

Function KrnTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, Fn, Arg, Fl, Stk : LongInt) : LongInt; External 'DOSCALLS';

Var
  G : Array[0..15] Of LongInt;               { KrnTaskCtl 240 }
  C0, C1 : Array[0..15, 0..15] Of LongInt;   { KrnTaskCtl 241, deux mesures }
  Ok0 : Array[0..15] Of Boolean;
  Raison : Array[0..127] Of Byte;
  Fait, Res1, ResN : Array[0..63] Of LongInt;
  NParts, Dummy : LongInt;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Pad(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  Pad := S;
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
  UpStr := S;
End;

Function Ms : LongInt;
Var V : LongInt;
Begin
  V := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@V), 4);     { QSV_MS_COUNT }
  Ms := V;
End;

{ une part du calcul : 10 millions de tours d'un generateur congruentiel
  (un dixieme de seconde a quelques dixiemes selon le processeur) }
Function Part(K : LongInt) : LongInt;
Var I, J, X : LongInt;
Begin
  X := K * 7919 + 1;
  For I := 1 To 10000 Do
    For J := 1 To TOURS Do
      X := X * 1103515245 + 12345 + (X Shr 7);
  Part := X;
End;

{ fil de calcul : les parts A, A + NF, A + 2 NF... (A = premier argument
  en bits 0-7, NF en bits 8-15) }
Function Fil(A : LongInt) : LongInt;
Var K, NF, P : LongInt;
Begin
  P := A And 255;
  NF := (A Shr 8) And 255;
  K := P;
  While K < NParts Do
  Begin
    ResN[K] := Part(K);
    K := K + NF;
  End;
  Fait[P] := 1;
  Fil := 0;
End;

Procedure Aide;
Begin
  WriteLn('SMPTEST - processeurs d''OS2-Zero et calcul en parall'#138'le');
  WriteLn;
  WriteLn('  SMPTEST              '#130'tat des processeurs (occupation sur 1 s)');
  WriteLn('  SMPTEST /CALCUL[:n]  n parts de calcul (8 par d'#130'faut) : 1 fil, puis');
  WriteLn('                       un fil par processeur en service');
  WriteLn('  SMPTEST /CHARGE[:s]  occupe un processeur environ s secondes (30 par d'#130'faut)');
  WriteLn('  SMPTEST /MODE:SMP    les programmes vont aussi sur les autres processeurs');
  WriteLn('  SMPTEST /MODE:PARK   les autres processeurs attendent (processeur 0 seul)');
  WriteLn;
  WriteLn('CONFIG.SYS : SMP=YES (d'#130'faut), SMP=PARK, SMP=NO ; CPUS=n (1 '#133' 16).');
End;

Procedure Etat;
Var N, K, I, B, R, Pct, QsvN : LongInt; S : String;
Begin
  For K := 0 To 15 Do G[K] := 0;
  For K := 0 To 127 Do Raison[K] := 0;
  N := KrnTaskCtl(240, LongInt(@G), LongInt(@Raison), 100);
  QsvN := 0;
  Dummy := DosQuerySysInfo(26, 26, LongInt(@QsvN), 4);
  Case G[3] Of
    1 : S := 'ACPI (table MADT)';
    2 : S := 'table MP d''Intel';
  Else
    S := 'aucune table (un seul processeur)';
  End;
  WriteLn('Processeurs d'#130'tect'#130's   : ', G[0], ' (', S, ', ', G[6], ' IOAPIC)');
  WriteLn('Processeurs en service : ', N, '   (QSV_NUMPROCESSORS = ', QsvN, ')');
  If N <= 1 Then S := 'un seul processeur'
  Else If G[7] <> 0 Then S := 'SMP : les programmes de calcul vont aussi sur les AP'
  Else S := 'SMP=PARK : les AP attendent, tout se fait sur le processeur 0';
  WriteLn('Mode                   : ', S);
  If G[8] > 0 Then WriteLn('CPUS= (CONFIG.SYS)     : ', G[8]);
  S := '';
  I := 0;
  While (I < 100) And (Raison[I] <> 0) Do
  Begin
    S := S + Chr(Raison[I]);
    Inc(I);
  End;
  If S <> '' Then WriteLn('Raison                 : ', S);
  WriteLn('T'#131'ches confi'#130'es aux AP : ', G[9], ', rendues : ', G[10]);
  { occupation : deux mesures a une seconde d'intervalle }
  For K := 0 To 15 Do
  Begin
    Ok0[K] := KrnTaskCtl(241, K, LongInt(@C0[K]), 0) = 1;
  End;
  Dummy := DosSleep(1000);
  For K := 0 To 15 Do
    If Ok0[K] Then Dummy := KrnTaskCtl(241, K, LongInt(@C1[K]), 0);
  WriteLn;
  WriteLn('UC  '#130'tat        APIC   occup'#130' programme  re'#135'ues  rendues');
  For K := 0 To 15 Do
    If Ok0[K] Then
    Begin
      B := C1[K, 2] - C0[K, 2];
      R := C1[K, 3] - C0[K, 3];
      If B + R > 0 Then Pct := (B * 100 + (B + R) Div 2) Div (B + R) Else Pct := 0;
      If Pct > 100 Then Pct := 100;
      If Pct < 0 Then Pct := 0;
      Case C1[K, 0] Of
        1 : S := 'en service';
        2 : S := 'arr'#136't'#130'   ';
      Else
        S := 'absent    ';
      End;
      Write(Pad(IStr(K), 2), '  ', S, Pad(IStr(C1[K, 1]), 6), Pad(IStr(Pct), 7), ' %');
      If K = 0 Then Write('     noyau')
      Else If C1[K, 4] <> 0 Then Write(Pad('PID ' + IStr(C1[K, 4]), 10))
      Else Write('         -');
      WriteLn(Pad(IStr(C1[K, 5]), 8), Pad(IStr(C1[K, 6]), 9));
    End;
End;

Procedure Calcul(N : LongInt);
Var K, NF, T0, T1, T2, Tid, R, Attente : LongInt; Pareil : Boolean;
Begin
  If N < 1 Then N := 1;
  If N > 64 Then N := 64;
  NParts := N;
  NF := KrnTaskCtl(240, 0, 0, 0);
  If NF < 1 Then NF := 1;
  If NF > MaxFils Then NF := MaxFils;
  If NF > N Then NF := N;
  WriteLn('Calcul : ', N, ' parts de 10 millions de tours ; ', KrnTaskCtl(240, 0, 0, 0), ' processeur(s) en service.');
  { 1 : un seul fil (le fil principal) }
  T0 := Ms;
  For K := 0 To N - 1 Do Res1[K] := Part(K);
  T1 := Ms;
  WriteLn('  1 fil     : ', Pad(IStr(T1 - T0), 7), ' ms');
  { 2 : NF fils (un par processeur) }
  For K := 0 To 63 Do
  Begin
    Fait[K] := 0;
    ResN[K] := 0;
  End;
  T1 := Ms;
  For K := 0 To NF - 1 Do
  Begin
    R := DosCreateThread(LongInt(@Tid), LongInt(@Fil), K Or (NF Shl 8), 0, 65536);
    If R <> 0 Then
    Begin
      WriteLn('  DosCreateThread : erreur ', R, ' (le fil ', K, ' est fait ici)');
      Dummy := Fil(K Or (NF Shl 8));
    End;
  End;
  Attente := 0;
  K := 0;
  While K < NF Do
  Begin
    If Fait[K] <> 0 Then Inc(K)
    Else
    Begin
      Dummy := DosSleep(5);
      Inc(Attente);
      If Attente > 120000 Then Break;
    End;
  End;
  T2 := Ms;
  WriteLn('  ', Pad(IStr(NF), 2), ' fil(s) : ', Pad(IStr(T2 - T1), 7), ' ms');
  If (T2 - T1 > 0) And (NF > 1) Then
    WriteLn('  gain      : ', (T1 - T0) Div (T2 - T1), ',', ((T1 - T0) * 10 Div (T2 - T1)) Mod 10, ' fois plus vite');
  Pareil := True;
  For K := 0 To N - 1 Do
    If Res1[K] <> ResN[K] Then Pareil := False;
  If Pareil Then WriteLn('  r'#130'sultats : identiques (', N, ' parts)')
  Else WriteLn('  r'#130'sultats : DIFF'#144'RENTS (erreur de calcul)');
End;

{ charge : une part mesuree, puis autant de parts qu'il en faut pour S
  secondes, sans aucun appel du systeme entre elles (le programme reste
  sur l'AP qui l'a recu) }
Procedure Charge(Sec : LongInt);
Var T0, T1, D, N, K, X : LongInt;
Begin
  If Sec < 1 Then Sec := 1;
  If Sec > 3600 Then Sec := 3600;
  T0 := Ms;
  X := Part(0);
  T1 := Ms;
  D := T1 - T0;
  If D < 1 Then D := 1;
  N := (Sec * 1000) Div D;
  If N < 1 Then N := 1;
  WriteLn('Charge : ', N, ' parts de calcul (environ ', Sec, ' s)...');
  For K := 1 To N Do X := X Xor Part(K);
  WriteLn('Charge termin'#130'e en ', Ms - T0, ' ms (', X, ').');
End;

Var
  S : String;
  V, E, M : LongInt;

Begin
  S := UpStr(ParamStr(1));
  If (S = '/?') Or (S = '-?') Or (S = '/AIDE') Or (S = '/H') Then Aide
  Else If Copy(S, 1, 7) = '/CALCUL' Then
  Begin
    V := 8;
    If (Length(S) > 8) And (S[8] = ':') Then
    Begin
      Val(Copy(S, 9, 10), V, E);
      If E <> 0 Then V := 8;
    End;
    Calcul(V);
  End
  Else If Copy(S, 1, 7) = '/CHARGE' Then
  Begin
    V := 30;
    If (Length(S) > 8) And (S[8] = ':') Then
    Begin
      Val(Copy(S, 9, 10), V, E);
      If E <> 0 Then V := 30;
    End;
    Charge(V);
  End
  Else If Copy(S, 1, 6) = '/MODE:' Then
  Begin
    S := Copy(S, 7, 10);
    If (S = 'SMP') Or (S = 'YES') Or (S = 'OUI') Then M := 2
    Else If (S = 'PARK') Or (S = 'ATTENTE') Then M := 1
    Else M := 0;
    If M = 0 Then WriteLn('SMPTEST : mode inconnu (SMP ou PARK)')
    Else
    Begin
      V := KrnTaskCtl(243, M, 0, 0);
      If V = 2 Then WriteLn('Mode SMP : les programmes vont aussi sur les autres processeurs.')
      Else If V = 1 Then WriteLn('Mode PARK : les autres processeurs attendent.')
      Else WriteLn('Un seul processeur en service : rien '#133' changer.');
    End;
  End
  Else If S = '' Then Etat
  Else
  Begin
    WriteLn('SMPTEST : option inconnue ', ParamStr(1));
    Aide;
  End;
End.

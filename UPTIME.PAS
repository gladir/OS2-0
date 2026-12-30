{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: UPTIME - temps ecoule depuis le dernier demarrage du
  systeme (clone de la commande uptime d'Unix et de Linux, demande 388).
}

{ UPTIME [-p | --pretty] [-s | --since] [-h | --help] [-V | --version]

  Comme la commande uptime de GNU/Linux (procps), UPTIME affiche sur une
  ligne l'heure courante, le temps ecoule depuis le demarrage du systeme
  et le nombre d'utilisateurs :

     14:32:05 up 2 days,  3:17,  1 user

  (moins d'une heure : "up 17 min" ; moins d'un jour : "up  3:17"). La
  ligne garde la forme anglaise d'Unix, que des scripts lisent ; les
  messages et l'aide sont en francais.

  Options (aussi avec / a la facon d'OS/2 : /P, /S, /V, /H, /?) :
    -p, --pretty    temps ecoule en clair : "up 2 days, 3 hours,
                    17 minutes" (annees de 365 jours, semaines, jours,
                    heures, minutes ; "up 0 minutes" juste apres le
                    demarrage)
    -s, --since     date et heure du demarrage, aaaa-mm-jj hh:mm:ss
    -h, --help      aide
    -V, --version   version
  Code de sortie : 0, ou 1 pour une option inconnue ou un parametre en
  trop (comme GNU uptime).

  D'ou viennent les valeurs :
   - l'heure : DosGetDateTime (horloge du systeme, celle de TIME et DATE) ;
   - le temps ecoule : le compteur Ticks du noyau, augmente a chaque
     interruption de la minuterie (PIT a 100 Hz) depuis le demarrage du
     noyau, lu par KrnTaskCtl 34 (premier LongInt du bloc d'etat du
     systeme, comme le Gestionnaire des taches et HTOP). Il est lu comme
     un nombre de 32 bits sans signe : il ne reboucle qu'apres 2^32
     centiemes de seconde, soit environ 497 jours (le compteur en
     millisecondes, GetTickCount ou QSV_MS_COUNT, reboucle apres 49,7
     jours). Les secondes passees dans le BIOS, l'amorce et le chargeur,
     avant que le noyau ne programme la minuterie, ne sont pas comptees ;
   - la date du demarrage (-s) : l'heure courante moins le temps ecoule,
     au centieme de seconde, avec les jours du calendrier gregorien ;
   - les utilisateurs : OS2-Zero n'a pas d'ouverture de session ; UPTIME
     compte l'utilisateur de la console (toujours la) plus une session
     par connexion SSH ouverte (sessions du noyau dont le titre commence
     par "SSH ", celles que cree SSHSRV, lues par KrnSesCtl 7, comme les
     utilisateurs de HTOP).
  La charge moyenne ("load average" sur 1, 5 et 15 minutes) n'est pas
  affichee : le noyau d'OS2-Zero ne la calcule pas (il compte seulement
  les tics d'inactivite et de noyau), et une commande qui ne vit qu'un
  instant ne peut pas la mesurer ; plutot que d'ecrire des nombres
  inventes, la ligne s'arrete apres les utilisateurs (HTOP mesure une
  charge pendant qu'il tourne). }

Program UPTIME;

{$R-,S-,I-}

Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function KTask(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';

Const
  Version = '1.0';
  MaxSess = 16;          { sessions du noyau (0 a 15) }

Var
  Dt : Array[0..15] Of Byte;            { DATETIME d'OS/2 }
  SysI : Array[0..15] Of LongInt;       { KrnTaskCtl 34 }
  SesInfo : Array[0..63] Of Byte;       { KrnSesCtl 7 }
  UpS, UpC : LongInt;                   { temps ecoule : secondes, centiemes }
  Mode : Char;                          { ' ' ligne, 'P' en clair, 'S' depuis }
  I : Integer;
  A, U : String;
  Bad : Boolean;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function Z2(N : LongInt) : String;
Begin
  If N < 10 Then Z2 := '0' + IStr(N) Else Z2 := IStr(N);
End;

{ nombre a droite sur 2 colonnes (%2d de C) }
Function P2(N : LongInt) : String;
Begin
  If N < 10 Then P2 := ' ' + IStr(N) Else P2 := IStr(N);
End;

Function UpStr(S : String) : String;
Var K : Integer;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

{ "1 day" / "2 days" }
Function Plural(N : LongInt; W : String) : String;
Begin
  If N = 1 Then Plural := IStr(N) + ' ' + W Else Plural := IStr(N) + ' ' + W + 's';
End;

{ Ticks du noyau (100 Hz) en secondes et centiemes, sans signe }
Procedure ReadUptime;
Var T, V : LongInt;
Begin
  FillChar(SysI, SizeOf(SysI), 0);
  KTask(34, LongInt(@SysI), 0, 0);
  T := SysI[0];
  If T >= 0 Then
  Begin
    UpS := T Div 100;
    UpC := T Mod 100;
  End
  Else
  Begin
    { 2^31 + (T et 7FFFFFFFh) ; 2^31 = 21474836 s et 48 centiemes }
    V := T And $7FFFFFFF;
    UpS := V Div 100 + 21474836;
    UpC := V Mod 100 + 48;
    If UpC >= 100 Then
    Begin
      Dec(UpC, 100);
      Inc(UpS);
    End;
  End;
End;

{ utilisateurs : la console, plus une connexion par session SSH }
Function UserCount : LongInt;
Var K, N, J : LongInt; T : String;
Begin
  N := 1;
  For K := 0 To MaxSess - 1 Do
  Begin
    FillChar(SesInfo, SizeOf(SesInfo), 0);
    If KSes(7, K, LongInt(@SesInfo)) = 1 Then
    Begin
      T := '';
      J := 16;
      While (J < 64) And (SesInfo[J] <> 0) And (Length(T) < 8) Do
      Begin
        T := T + Chr(SesInfo[J]);
        Inc(J);
      End;
      If Copy(T, 1, 4) = 'SSH ' Then Inc(N);
    End;
  End;
  UserCount := N;
End;

{ jours depuis le 1er mars de l'an 0 (calendrier gregorien proleptique) }
Function DaysOf(Y, M, D : LongInt) : LongInt;
Begin
  If M <= 2 Then
  Begin
    Dec(Y);
    Inc(M, 12);
  End;
  DaysOf := 365 * Y + Y Div 4 - Y Div 100 + Y Div 400 + (153 * (M - 3) + 2) Div 5 + D - 1;
End;

{ inverse de DaysOf }
Procedure DateOf(N : LongInt; Var Y, M, D : LongInt);
Var Era, Doe, Yoe, Doy, Mp : LongInt;
Begin
  Era := N Div 146097;
  Doe := N - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  Y := Yoe + Era * 400;
  If M <= 2 Then Inc(Y);
End;

{ ligne a la facon de GNU uptime }
Procedure ShowLine;
Var S : String; Days, Hrs, Mins, N : LongInt;
Begin
  Days := UpS Div 86400;
  Hrs := (UpS Mod 86400) Div 3600;
  Mins := (UpS Mod 3600) Div 60;
  S := ' ' + Z2(Dt[0]) + ':' + Z2(Dt[1]) + ':' + Z2(Dt[2]) + ' up ';
  If Days > 0 Then S := S + Plural(Days, 'day') + ', ';
  If Hrs > 0 Then S := S + P2(Hrs) + ':' + Z2(Mins) + ', '
             Else S := S + IStr(Mins) + ' min, ';
  N := UserCount;
  S := S + P2(N) + ' user';
  If N <> 1 Then S := S + 's';
  WriteLn(S);
End;

{ -p : "up 2 days, 3 hours, 17 minutes" }
Procedure ShowPretty;
Var S : String; T, Yr, Wk, Days, Hrs, Mins : LongInt;

  Procedure Part(N : LongInt; W : String);
  Begin
    If N = 0 Then Exit;
    If S <> 'up ' Then S := S + ', ';
    S := S + Plural(N, W);
  End;

Begin
  T := UpS;
  Yr := T Div (365 * 86400);
  T := T Mod (365 * 86400);
  Wk := T Div (7 * 86400);
  T := T Mod (7 * 86400);
  Days := T Div 86400;
  T := T Mod 86400;
  Hrs := T Div 3600;
  Mins := (T Mod 3600) Div 60;
  S := 'up ';
  Part(Yr, 'year');
  Part(Wk, 'week');
  Part(Days, 'day');
  Part(Hrs, 'hour');
  Part(Mins, 'minute');
  If S = 'up ' Then S := 'up 0 minutes';
  WriteLn(S);
End;

{ -s : date et heure du demarrage (aaaa-mm-jj hh:mm:ss) }
Procedure ShowSince;
Var Day, Cs, UpDays, UpCs, Y, M, D, Sec : LongInt;
Begin
  Day := DaysOf(Dt[6] + Dt[7] * 256, Dt[5], Dt[4]);
  Cs := ((LongInt(Dt[0]) * 60 + Dt[1]) * 60 + Dt[2]) * 100 + Dt[3];
  UpDays := UpS Div 86400;
  UpCs := (UpS Mod 86400) * 100 + UpC;
  Day := Day - UpDays;
  Cs := Cs - UpCs;
  If Cs < 0 Then
  Begin
    Inc(Cs, 8640000);
    Dec(Day);
  End;
  DateOf(Day, Y, M, D);
  Sec := Cs Div 100;
  WriteLn(IStr(Y), '-', Z2(M), '-', Z2(D), ' ', Z2(Sec Div 3600), ':',
          Z2((Sec Div 60) Mod 60), ':', Z2(Sec Mod 60));
End;

Procedure ShowHelp;
Begin
  WriteLn('UPTIME : Cette commande permet de conna'#140'tre le temps '#130'coul'#130' depuis le dernier');
  WriteLn('         d'#130'marrage du syst'#138'me.');
  WriteLn;
  WriteLn('Syntaxe : UPTIME [option]');
  WriteLn;
  WriteLn('  -p, --pretty    Afficher le temps '#130'coul'#130' en clair (up 2 days, 3 hours, ...).');
  WriteLn('  -s, --since     Afficher la date et l''heure du d'#130'marrage (aaaa-mm-jj hh:mm:ss).');
  WriteLn('  -h, --help      Afficher cette aide (aussi /?).');
  WriteLn('  -V, --version   Afficher la version.');
  WriteLn;
  WriteLn('Sans option : l''heure, le temps '#130'coul'#130' et le nombre d''utilisateurs (la');
  WriteLn('console et les connexions SSH), comme uptime d''Unix :');
  WriteLn('   14:32:05 up 2 days,  3:17,  1 user');
  WriteLn('Le temps vient du compteur de la minuterie du noyau (100 Hz, KrnTaskCtl 34),');
  WriteLn('qui ne reboucle qu''apr'#138's 497 jours. La charge moyenne (load average) n''est');
  WriteLn('pas affich'#130'e : le noyau d''OS2-Zero ne la calcule pas (voir HTOP).');
End;

Begin
  Mode := ' ';
  Bad := False;
  For I := 1 To ParamCount Do
  Begin
    A := ParamStr(I);
    U := UpStr(A);
    If (A = '-h') Or (U = '--HELP') Or (A = '/?') Or (U = '/H') Or (A = '-?') Then
    Begin
      ShowHelp;
      Halt(0);
    End
    Else If (A = '-V') Or (U = '--VERSION') Or (U = '/V') Then
    Begin
      WriteLn('uptime d''OS2-Zero, version ', Version, ' (clone de uptime de procps)');
      Halt(0);
    End
    Else If (A = '-p') Or (U = '--PRETTY') Or (U = '/P') Then Mode := 'P'
    Else If (A = '-s') Or (U = '--SINCE') Or (U = '/S') Then Mode := 'S'
    Else
    Begin
      If (A <> '') And ((A[1] = '-') Or (A[1] = '/')) Then
        WriteLn('UPTIME : option inconnue : ', A)
      Else
        WriteLn('UPTIME : param'#138'tre en trop : ', A);
      Bad := True;
    End;
  End;
  If Bad Then
  Begin
    WriteLn('Tapez UPTIME --help (ou UPTIME /?) pour l''aide.');
    Halt(1);
  End;
  FillChar(Dt, SizeOf(Dt), 0);
  DosGetDateTime(LongInt(@Dt));
  ReadUptime;
  Case Mode Of
    'P' : ShowPretty;
    'S' : ShowSince;
  Else
    ShowLine;
  End;
End.

{ Appeler l'API d'OS/2 : DosBeep, DosGetDateTime, DosQuerySysInfo

  Exemple 48 de Pascal Developer (C:\PASCAL).

  Les fonctions du noyau d'OS/2 sont dans DOSCALLS.DLL. On les declare
  External 'DOSCALLS' avec des parametres LongInt ; une structure se
  passe par son adresse (LongInt(@Var)). Chaque fonction rend 0 si
  tout va bien, sinon un code d'erreur.
    DosBeep(Frequence, Duree) : un son sur le haut-parleur ;
    DosGetDateTime : la structure DATETIME (heure, date, jour) ;
    DosQuerySysInfo(Premier, Dernier, Tampon, Taille) : les valeurs du
      systeme (version, memoire, compteur en millisecondes...) ;
    DosSleep(Ms) : attendre. }

Program AppelsDos;

Type
  TDateTime = Record              { DATETIME d'OS/2 }
    Heures, Minutes, Secondes, Centiemes : Byte;
    Jour, Mois : Byte;
    Annee : Word;
    Fuseau : SmallInt;
    JourSemaine : Byte;
  End;

Function DosBeep(Freq, Duree : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(Premier, Dernier, P, Cb : LongInt) : LongInt; External 'DOSCALLS';

Const
  QSV_MAX_PATH_LENGTH = 1;
  QSV_VERSION_MAJOR = 11;
  QSV_VERSION_MINOR = 12;
  QSV_MS_COUNT = 14;
  QSV_TOTPHYSMEM = 17;
  QSV_TOTAVAILMEM = 19;
  Jours : Array[0..6] Of String[8] =
    ('dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi');
  Notes : Array[1..8] Of Integer = (262, 294, 330, 349, 392, 440, 494, 523);

Function Deux(N : Integer) : String;
Var S : String;
Begin
  Str(N, S);
  If Length(S) < 2 Then S := '0' + S;
  Deux := S;
End;

Var
  DT : TDateTime;
  Info : Array[1..26] Of LongInt;
  Rc, I, T0 : LongInt;

Begin
  Rc := DosGetDateTime(LongInt(@DT));
  WriteLn('DosGetDateTime (code ', Rc, ') : ', Jours[DT.JourSemaine], ' ', DT.Jour, '/', DT.Mois, '/', DT.Annee,
          ' ', Deux(DT.Heures), ':', Deux(DT.Minutes), ':', Deux(DT.Secondes));
  WriteLn('  fuseau : ', DT.Fuseau, ' minutes par rapport au temps universel');
  Rc := DosQuerySysInfo(1, 26, LongInt(@Info), SizeOf(Info));
  WriteLn('DosQuerySysInfo (code ', Rc, ') :');
  WriteLn('  version d''OS/2          : ', Info[QSV_VERSION_MAJOR] Div 10, '.', Info[QSV_VERSION_MINOR]);
  WriteLn('  longueur maximale chemin : ', Info[QSV_MAX_PATH_LENGTH]);
  WriteLn('  m'#130'moire physique         : ', Info[QSV_TOTPHYSMEM] Div 1024, ' Ko');
  WriteLn('  m'#130'moire disponible       : ', Info[QSV_TOTAVAILMEM] Div 1024, ' Ko');
  WriteLn('  compteur (ms)            : ', Info[QSV_MS_COUNT]);
  WriteLn;
  Write('DosBeep : la gamme de do majeur... ');
  For I := 1 To 8 Do Rc := DosBeep(Notes[I], 150);
  WriteLn('termin'#130'.');
  Rc := DosBeep(10, 100);
  WriteLn('DosBeep(10 Hz) : code ', Rc, ' (395 : fr'#130'quence invalide)');
  Rc := DosQuerySysInfo(QSV_MS_COUNT, QSV_MS_COUNT, LongInt(@T0), 4);
  Rc := DosSleep(500);
  Rc := DosQuerySysInfo(QSV_MS_COUNT, QSV_MS_COUNT, LongInt(@I), 4);
  WriteLn('DosSleep(500) a dur'#130' ', I - T0, ' ms.');
End.

{ Presentation Manager : boites de message (WinMessageBox)

  Exemple 51 de Pascal Developer (C:\PASCAL).

  Le plus petit programme PM : sans fenetre principale, il pose des
  questions par WinMessageBox, la boite de message d'OS/2. Ses styles
  choisissent les boutons (MB_OK, MB_YESNO, MB_OKCANCEL...) et l'icone
  (MB_INFORMATION, MB_QUERY, MB_WARNING, MB_ERROR) ; elle rend le
  bouton choisi (MBID_YES, MBID_NO...). WinInitialize et
  WinCreateMsgQueue suffisent pour l'afficher. }

Program BoitesMessage;

Const
  HWND_DESKTOP = 1;
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNO = 4;
  MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
  MBID_OK = 1; MBID_CANCEL = 2; MBID_YES = 6; MBID_NO = 7;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinTerminate(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyMsgQueue(Hmq : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';

Var
  Hab, Hmq, R, Bas, Haut, Prop, Essais : LongInt;
  T1, T2 : Array[0..255] Of Char;
  S, Nb : String;

Function Boite(Texte, Titre : String; Style : LongInt) : LongInt;
Var K : Integer;
Begin
  For K := 1 To Length(Texte) Do T1[K - 1] := Texte[K];
  T1[Length(Texte)] := #0;
  For K := 1 To Length(Titre) Do T2[K - 1] := Titre[K];
  T2[Length(Titre)] := #0;
  Boite := WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, LongInt(@T1), LongInt(@T2), 0, Style Or MB_MOVEABLE);
End;

Begin
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  R := Boite('Pensez '#133' un nombre entre 1 et 100 : je vais le deviner en 7 questions au plus.',
             'Devinette (exemple 51)', MB_OKCANCEL Or MB_INFORMATION);
  If R = MBID_OK Then
  Begin
    Bas := 1; Haut := 100; Essais := 0;
    While Bas < Haut Do
    Begin
      Prop := (Bas + Haut) Div 2;
      Inc(Essais);
      Str(Prop, S);
      R := Boite('Votre nombre est-il plus grand que ' + S + ' ?', 'Question', MB_YESNO Or MB_QUERY);
      If R = MBID_YES Then Bas := Prop + 1 Else Haut := Prop;
    End;
    Str(Bas, S);
    Str(Essais, Nb);
    R := Boite('Votre nombre est ' + S + ' (trouv'#130' en ' + Nb + ' questions) !', 'Trouv'#130,
               MB_OK Or MB_INFORMATION);
  End
  Else
    R := Boite('Dommage. Au revoir !', 'Devinette', MB_OK Or MB_WARNING);
  R := WinDestroyMsgQueue(Hmq);
  R := WinTerminate(Hab);
End.

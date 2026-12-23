{ Lister un repertoire avec l'unite Dos : FindFirst, FindNext, DiskFree

  Exemple 34 de Pascal Developer (C:\PASCAL).

  FindFirst cherche le premier fichier qui correspond a un masque
  (*.PAS) et a des attributs (AnyFile, Directory...) ; FindNext donne
  les suivants ; DosError vaut 0 tant qu'il y en a. Le SearchRec
  contient le nom, la taille, les attributs et la date (UnpackTime la
  decompose). DiskFree et DiskSize donnent l'espace d'un disque (0 :
  disque courant). }

Program Repertoire;

Uses Dos;

Function Deux(N : Word) : String;
Var S : String;
Begin
  Str(N, S);
  If Length(S) < 2 Then S := '0' + S;
  Deux := S;
End;

Procedure Lister(Masque : String);
Var SR : SearchRec; DT : DateTime; N : Integer; Total : LongInt;
Begin
  WriteLn('Contenu de ', Masque, ' :');
  N := 0; Total := 0;
  FindFirst(Masque, AnyFile, SR);
  While (DosError = 0) And (N < 20) Do
  Begin
    If (SR.Attr And Directory) <> 0 Then
      WriteLn('  ', SR.Name, '':14 - Length(SR.Name), '<R'#144'P>')
    Else
    Begin
      UnpackTime(SR.Time, DT);
      WriteLn('  ', SR.Name, '':14 - Length(SR.Name), SR.Size:9, '  ',
              Deux(DT.Day), '/', Deux(DT.Month), '/', DT.Year, ' ', Deux(DT.Hour), ':', Deux(DT.Min));
      Total := Total + SR.Size;
    End;
    Inc(N);
    FindNext(SR);
  End;
  WriteLn('  ', N, ' '#130'l'#130'ments (20 au plus), ', Total, ' octets');
End;

Var
  Dir : String;
  Libre : LongInt;

Begin
  GetDir(0, Dir);
  WriteLn('R'#130'pertoire courant : ', Dir);
  If Dir[Length(Dir)] <> '\' Then Dir := Dir + '\';
  Lister(Dir + '*.*');
  WriteLn;
  Lister('C:\PASCAL\*.PAS');
  WriteLn;
  Libre := DiskFree(0);
  If Libre >= 0 Then
    WriteLn('Disque courant : ', Libre Div 1024, ' Ko libres sur ', DiskSize(0) Div 1024, ' Ko')
  Else
    WriteLn('Disque courant : espace libre inconnu');
End.

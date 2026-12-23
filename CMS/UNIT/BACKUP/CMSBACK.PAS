{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - sauvegarde de la base Btrieve (Outils >
                Sauvegarder) et liste des sauvegardes.
}

Unit CmsBack;

{ BackupNow copie tous les fichiers du dossier DB (tables .DAT et
  dictionnaire .DDF) dans BACKUP\AAAAMMJJ-HHMM et l'ajoute a la liste
  BACKUP\SAUVEG.TXT (une ligne par sauvegarde : dossier, date, nombre de
  fichiers, octets, auteur). CMS Administration fait la meme copie (menu
  Base -> Sauvegarder) et sait aussi restaurer une sauvegarde : la
  restauration remplace les fichiers de la base et demande l'arret du
  serveur, elle ne se fait donc pas depuis le site lui-meme. }

Interface

Uses CmsCore, CmsDb;

Function BackupDir : String;
Function BackupNow(Who : String; Var Info, Err : String) : Boolean;
{ lignes de SAUVEG.TXT, la plus recente d'abord }
Function BackupList : String;

Implementation

Function BackupDir : String;
Begin
  BackupDir := CmsRoot + 'BACKUP';
End;

Function Stamp : String;
Var S : String;
Begin
  S := NowIso;
  Stamp := Copy(S, 1, 4) + Copy(S, 6, 2) + Copy(S, 9, 2) + '-' + Copy(S, 12, 2) + Copy(S, 15, 2);
End;

Function BackupNow(Who : String; Var Info, Err : String) : Boolean;
Var L, F, Dest, Old : String; K, N, Bytes : Integer;
Begin
  BackupNow := False;
  Err := ''; Info := '';
  L := ListFiles(DbFolder);
  If Field(L, '|', 2) = '' Then
  Begin
    Err := 'La base est vide : rien à sauvegarder.';
    Exit;
  End;
  If MakeDir(BackupDir) Then ;
  Dest := BackupDir + '\' + Stamp;
  If FileExists(Dest + '\OPTIONS.DAT') Then Dest := Dest + 'B';
  If MakeDir(Dest) Then ;
  N := 0; Bytes := 0;
  K := 2;
  F := Field(L, '|', K);
  While F <> '' Do
  Begin
    If Not CopyFile(DbFolder + '\' + F, Dest + '\' + F) Then
    Begin
      Err := 'Copie impossible : ' + F + ' vers ' + Dest;
      Exit;
    End;
    N := N + 1;
    Bytes := Bytes + FileSize(DbFolder + '\' + F);
    K := K + 1;
    F := Field(L, '|', K);
  End;
  Info := Dest + ' : ' + IntToStr(N) + ' fichiers, ' + FormatNumber(Bytes, 0) + ' octets';
  Old := '';
  If FileExists(BackupDir + '\SAUVEG.TXT') Then Old := ReadTextFile(BackupDir + '\SAUVEG.TXT');
  If WriteTextFile(BackupDir + '\SAUVEG.TXT', Old + Copy(Dest, Length(BackupDir) + 2, 20) + '|' + NowIso + '|' +
                   IntToStr(N) + '|' + IntToStr(Bytes) + '|' + Who + #13#10) Then ;
  LogAct('Sauvegarde', Info);
  BackupNow := True;
End;

Function BackupList : String;
Var T, R, L : String; P : Integer;
Begin
  R := '';
  If FileExists(BackupDir + '\SAUVEG.TXT') Then
  Begin
    T := StrReplace(ReadTextFile(BackupDir + '\SAUVEG.TXT'), #13, '');
    While T <> '' Do
    Begin
      P := Pos(#10, T);
      If P = 0 Then P := Length(T) + 1;
      L := Copy(T, 1, P - 1);
      T := Copy(T, P + 1, Length(T));
      If L <> '' Then R := L + #10 + R;
    End;
  End;
  BackupList := R;
End;

End.

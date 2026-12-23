{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - bibliotheque de medias : televersement
                (multipart/form-data), verification, fichiers du dossier
                WEB\UPLOADS, titre, texte de remplacement, legende.
}

Unit CmsMedia;

{ Un fichier envoye par Medias > Ajouter (formulaire multipart/form-data
  du navigateur, lu par UploadName / UploadSize / UploadSave du Serveur
  Web) est verifie puis range dans WEB\UPLOADS sous un nom 8.3 tire de
  son numero (M0000012.PNG) : le nom d'origine, le titre, le texte de
  remplacement (alt) et la legende sont dans la table CmsMedia
  (MEDIA.DAT). L'adresse publique est /UPLOADS/M0000012.PNG.
  Types acceptes : images (.png .gif .jpg .jpeg .bmp), documents (.pdf
  .txt), sons (.mp3 .wav .ogg), archives (.zip). Le contenu d'une image
  est controle par sa signature (un fichier renomme est refuse) ; pas de
  .svg ni de .htm (scripts). Taille au plus : reglage upload_max_kb
  (1024 Ko par defaut ; le Serveur Web accepte 4 Mo par requete). }

Interface

Uses CmsCore, CmsDb;

Function MediaDir : String;
Function MediaExt(Name : String) : String;
Function MediaIsImage(Ext : String) : Boolean;
Function MediaUpload(Field_, Title, Alt : String; Var Id : Integer; Var Err : String) : Boolean;
Function MediaSave(Id : Integer; Title, Alt, Caption : String; Var Err : String) : Boolean;
Function MediaDelete(Id : Integer; Var Err : String) : Boolean;
Function MediaUrl(Id : Integer) : String;
{ <img ...> de l'image Id ('' si ce n'est pas une image) }
Function MediaImg(Id : Integer; Cls : String) : String;
Function MediaMaxKb : Integer;

Implementation

Function MediaDir : String;
Begin
  MediaDir := CmsRoot + 'WEB\UPLOADS\';
End;

Function MediaExt(Name : String) : String;
Var K : Integer;
Begin
  MediaExt := '';
  K := Length(Name);
  While (K > 0) And (Copy(Name, K, 1) <> '.') Do K := K - 1;
  If K > 0 Then MediaExt := UpperCase(Copy(Name, K + 1, 10));
End;

Function MediaIsImage(Ext : String) : Boolean;
Begin
  MediaIsImage := (Ext = 'PNG') Or (Ext = 'GIF') Or (Ext = 'JPG') Or (Ext = 'JPEG') Or (Ext = 'BMP');
End;

Function MimeOf(Ext : String) : String;
Begin
  If Ext = 'PNG' Then MimeOf := 'image/png'
  Else If Ext = 'GIF' Then MimeOf := 'image/gif'
  Else If (Ext = 'JPG') Or (Ext = 'JPEG') Then MimeOf := 'image/jpeg'
  Else If Ext = 'BMP' Then MimeOf := 'image/bmp'
  Else If Ext = 'PDF' Then MimeOf := 'application/pdf'
  Else If Ext = 'TXT' Then MimeOf := 'text/plain'
  Else If Ext = 'MP3' Then MimeOf := 'audio/mpeg'
  Else If Ext = 'WAV' Then MimeOf := 'audio/wav'
  Else If Ext = 'OGG' Then MimeOf := 'audio/ogg'
  Else If Ext = 'ZIP' Then MimeOf := 'application/zip'
  Else MimeOf := '';
End;

Function MediaMaxKb : Integer;
Begin
  MediaMaxKb := OptInt('upload_max_kb', 1024);
End;

{ signature du contenu (les premiers octets) }
Function SigOk(Ext, S : String) : Boolean;
Begin
  If Ext = 'PNG' Then SigOk := Copy(S, 2, 3) = 'PNG'
  Else If Ext = 'GIF' Then SigOk := Copy(S, 1, 4) = 'GIF8'
  Else If (Ext = 'JPG') Or (Ext = 'JPEG') Then SigOk := Copy(S, 1, 2) = Chr($FF) + Chr($D8)
  Else If Ext = 'BMP' Then SigOk := Copy(S, 1, 2) = 'BM'
  Else If Ext = 'PDF' Then SigOk := Copy(S, 1, 5) = '%PDF-'
  Else If Ext = 'ZIP' Then SigOk := Copy(S, 1, 2) = 'PK'
  Else If Ext = 'TXT' Then SigOk := Pos('<', S) = 0
  Else SigOk := True;
End;

Function DiskName(Id : Integer; Ext : String) : String;
Begin
  If Ext = 'JPEG' Then Ext := 'JPG';
  DiskName := 'M' + Pad(Id, 7) + '.' + Ext;
End;

Function MediaUpload(Field_, Title, Alt : String; Var Id : Integer; Var Err : String) : Boolean;
Var Up, Ext, Tmp, Head, Fn : String; Sz : Integer;
Begin
  MediaUpload := False;
  Err := ''; Id := 0;
  Up := UploadName(Field_);
  If Up = '' Then
  Begin
    Err := 'Choisissez un fichier à envoyer.';
    Exit;
  End;
  Ext := MediaExt(Up);
  If MimeOf(Ext) = '' Then
  Begin
    Err := 'Type de fichier refusé (.' + LowerCase(Ext) + ') : images PNG, GIF, JPEG, BMP, documents PDF et TXT, sons MP3, WAV, OGG, archives ZIP.';
    Exit;
  End;
  Sz := UploadSize(Field_);
  If Sz <= 0 Then Err := 'Le fichier est vide.'
  Else If Sz > MediaMaxKb * 1024 Then
    Err := 'Fichier trop gros : ' + IntToStr((Sz + 1023) Div 1024) + ' Ko (' + IntToStr(MediaMaxKb) + ' Ko au plus).';
  If Err <> '' Then Exit;
  If MakeDir(MediaDir) Then ;
  Tmp := MediaDir + '~ENVOI.TMP';
  If Not UploadSave(Field_, Tmp) Then
  Begin
    Err := 'Le fichier n''a pas pu être enregistré dans ' + MediaDir + '.';
    Exit;
  End;
  Head := Copy(ReadTextFile(Tmp), 1, 512);
  If Not SigOk(Ext, Head) Then
  Begin
    If DeleteFile(Tmp) Then ;
    Err := 'Le contenu du fichier ne correspond pas à son type (.' + LowerCase(Ext) + ').';
    Exit;
  End;
  If Title = '' Then Title := Up;
  Db.Execute('INSERT INTO CmsMedia (FileName, OrigName, Title, Mime, Size, AltText, Caption, AuthorId, Uploaded) VALUES ' +
             '('''', ' + SqlS(Clip(Up, 60)) + ', ' + SqlS(Clip(Title, 120)) + ', ' + SqlS(MimeOf(Ext)) + ', ' + IntToStr(Sz) +
             ', ' + SqlS(Clip(Alt, 120)) + ', '''', ' + IntToStr(DbUserId) + ', ' + SqlS(NowIso) + ')');
  Id := DbLastId;
  Fn := DiskName(Id, Ext);
  If Not CopyFile(Tmp, MediaDir + Fn) Then
  Begin
    If DeleteFile(Tmp) Then ;
    Db.Execute('DELETE FROM CmsMedia WHERE Id = ' + IntToStr(Id));
    Err := 'Le fichier n''a pas pu être mis en place.';
    Exit;
  End;
  If DeleteFile(Tmp) Then ;
  Db.Execute('UPDATE CmsMedia SET FileName = ' + SqlS(Fn) + ' WHERE Id = ' + IntToStr(Id));
  LogAct('Média envoyé', Fn + ' (' + Up + ', ' + IntToStr(Sz) + ' octets)');
  MediaUpload := True;
End;

Function MediaSave(Id : Integer; Title, Alt, Caption : String; Var Err : String) : Boolean;
Begin
  MediaSave := False;
  Err := '';
  If DbCount('CmsMedia', 'Id = ' + IntToStr(Id)) = 0 Then
  Begin
    Err := 'Média introuvable.';
    Exit;
  End;
  Db.Execute('UPDATE CmsMedia SET Title = ' + SqlS(Clip(Title, 120)) + ', AltText = ' + SqlS(Clip(Alt, 120)) +
             ', Caption = ' + SqlS(Clip(Caption, 250)) + ' WHERE Id = ' + IntToStr(Id));
  MediaSave := True;
End;

Function MediaDelete(Id : Integer; Var Err : String) : Boolean;
Var Fn : String;
Begin
  MediaDelete := False;
  Err := '';
  Fn := DbScalar('SELECT FileName FROM CmsMedia WHERE Id = ' + IntToStr(Id));
  If Fn = '' Then
  Begin
    Err := 'Média introuvable.';
    Exit;
  End;
  If FileExists(MediaDir + Fn) Then
    If Not DeleteFile(MediaDir + Fn) Then
    Begin
      Err := 'Le fichier ' + Fn + ' n''a pas pu être supprimé.';
      Exit;
    End;
  Db.Execute('DELETE FROM CmsMedia WHERE Id = ' + IntToStr(Id));
  { image a la une des articles qui l'utilisaient }
  Db.Execute('UPDATE CmsPost SET ThumbId = 0 WHERE ThumbId = ' + IntToStr(Id));
  LogAct('Média supprimé', Fn);
  MediaDelete := True;
End;

Function MediaUrl(Id : Integer) : String;
Var Fn : String;
Begin
  Fn := DbScalar('SELECT FileName FROM CmsMedia WHERE Id = ' + IntToStr(Id));
  If Fn = '' Then MediaUrl := '' Else MediaUrl := '/UPLOADS/' + Fn;
End;

Function MediaImg(Id : Integer; Cls : String) : String;
Var Rs : RecordSet;
Begin
  MediaImg := '';
  If Id <= 0 Then Exit;
  Rs := Db.Query('SELECT FileName, AltText, Title FROM CmsMedia WHERE Id = ' + IntToStr(Id));
  If Not Rs.Eof Then
    If MediaIsImage(MediaExt(Rs['FileName'])) Then
      MediaImg := '<img class="' + Cls + '" src="/UPLOADS/' + Rs['FileName'] + '" alt="' +
                  H(IfS(Rs['AltText'] <> '', Rs['AltText'], Rs['Title'])) + '">';
  Rs.Close;
End;

End.

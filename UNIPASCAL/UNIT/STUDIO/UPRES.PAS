{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal Studio - ressources Web : feuilles de style,
                scripts, images et pages HTML envoyees ou ecrites dans le
                Studio, servies par le site sous /RES/ (dossier WEB\RES ; /RES/<NOM>/ pour
                un autre environnement que le principal)
                et utilisables par le theme, les formulaires (script du
                formulaire) et le tableau de bord. Le type est verifie
                d'apres l'extension et le contenu (signature des images,
                texte sans octet nul) ; la taille est limitee.
}

Unit UpRes;

Interface

Uses UpCore, UpDb;

Const
  ResExts = 'css|js|htm|html|txt|png|gif|jpg|jpeg|bmp|svg|ico';
  ResKinds = 'Feuille de style|Script|Page HTML|Texte|Image';

{ type d'une ressource d'apres son nom ('' : extension refusee) }
Function ResKindOf(Name : String) : String;
Function ResIsText(Name : String) : Boolean;
{ taille maximale d'une ressource (Ko, parametre res.maxkb) }
Function ResMaxKb : Integer;
{ adresse publique : /RES/nom }
Function ResUrl(Name : String) : String;
Function ResExists(Name : String) : Boolean;
Function ResValidName(Name : String; Var Err : String) : Boolean;
{ envoi d'un fichier (champ Field du formulaire multipart) ; Name : nom de
  la ressource ('' : nom du fichier envoye) ; remplace la ressource du meme
  nom }
Function ResUpload(Field, Name, Desc : String; Var Err : String) : Boolean;
{ ressource texte (CSS, JS, HTML, texte) ecrite dans le Studio }
Function ResSaveText(Var Id : Integer; Name, Text, Desc : String; Var Err : String) : Boolean;
Function ResText(Name : String) : String;
{ refuse si la ressource sert au theme, a un formulaire ou au tableau de bord }
Function ResDelete(Id : Integer; Var Err : String) : Boolean;
Function ResUsedBy(Name : String) : String;
{ options d'une liste deroulante : ressources des types Kinds ('Image|...') }
Function ResOptions(Kinds : String) : String;
{ balises d'une ressource pour une page : feuille de style, script, image
  ou contenu HTML }
Function ResTag(Name : String) : String;

Implementation

Function ExtOf(Name : String) : String;
Var K : Integer;
Begin
  ExtOf := '';
  For K := Length(Name) DownTo 1 Do
    If Copy(Name, K, 1) = '.' Then
    Begin
      ExtOf := LowerCase(Copy(Name, K + 1, 10));
      Exit;
    End;
End;

Function ResKindOf(Name : String) : String;
Var E : String;
Begin
  E := ExtOf(Name);
  If E = 'css' Then ResKindOf := 'Feuille de style'
  Else If E = 'js' Then ResKindOf := 'Script'
  Else If (E = 'htm') Or (E = 'html') Then ResKindOf := 'Page HTML'
  Else If E = 'txt' Then ResKindOf := 'Texte'
  Else If (E = 'png') Or (E = 'gif') Or (E = 'jpg') Or (E = 'jpeg') Or (E = 'bmp') Or (E = 'svg') Or (E = 'ico') Then
    ResKindOf := 'Image'
  Else ResKindOf := '';
End;

Function ResIsText(Name : String) : Boolean;
Var K : String;
Begin
  K := ResKindOf(Name);
  ResIsText := (K = 'Feuille de style') Or (K = 'Script') Or (K = 'Page HTML') Or (K = 'Texte') Or (ExtOf(Name) = 'svg');
End;

Function ResMaxKb : Integer;
Begin
  ResMaxKb := StrToIntDef(Setting('res.maxkb', '512'), 512);
End;

Function ResUrl(Name : String) : String;
Begin
  ResUrl := EnvResDir(CurEnv) + Name;
End;

Function ResExists(Name : String) : Boolean;
Begin
  ResExists := (Name <> '') And (DbCount('StdResource', 'Name = ' + SqlS(Name)) > 0);
End;

Function ResValidName(Name : String; Var Err : String) : Boolean;
Var K, Dots : Integer; C : String;
Begin
  Err := '';
  Dots := 0;
  If (Length(Name) < 3) Or (Length(Name) > 30) Then Err := 'Nom de la ressource : 3 à 30 caractères (exemple : logo.png).'
  Else
    For K := 1 To Length(Name) Do
    Begin
      C := Copy(Name, K, 1);
      If C = '.' Then Dots := Dots + 1
      Else If Not (((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or ((C >= '0') And (C <= '9')) Or (C = '-') Or
                   (C = '_')) Then
        Err := 'Nom de la ressource : lettres, chiffres, - et _ seulement, et une extension.';
    End;
  If (Err = '') And ((Dots <> 1) Or (Copy(Name, 1, 1) = '.')) Then Err := 'Le nom de la ressource doit avoir une extension (exemple : style.css).';
  If (Err = '') And (ResKindOf(Name) = '') Then Err := 'Extension refusée : ' + StrReplace(ResExts, '|', ', ') + ' seulement.';
  ResValidName := Err = '';
End;

{ le contenu correspond-il a l'extension ? }
Function ContentOk(Name, S : String; Var Err : String) : Boolean;
Var E : String;
Begin
  Err := '';
  E := ExtOf(Name);
  If Length(S) = 0 Then Err := 'Le fichier est vide.'
  Else If (E = 'png') And (Copy(S, 2, 3) <> 'PNG') Then Err := 'Ce fichier n''est pas une image PNG.'
  Else If (E = 'gif') And (Copy(S, 1, 4) <> 'GIF8') Then Err := 'Ce fichier n''est pas une image GIF.'
  Else If ((E = 'jpg') Or (E = 'jpeg')) And ((Copy(S, 1, 1) <> Chr(255)) Or (Copy(S, 2, 1) <> Chr(216))) Then
    Err := 'Ce fichier n''est pas une image JPEG.'
  Else If (E = 'bmp') And (Copy(S, 1, 2) <> 'BM') Then Err := 'Ce fichier n''est pas une image BMP.'
  Else If (E = 'ico') And ((Copy(S, 1, 1) <> Chr(0)) Or (Copy(S, 3, 1) <> Chr(1))) Then Err := 'Ce fichier n''est pas une icône.'
  Else If (E = 'svg') And (Pos('<svg', LowerCase(Copy(S, 1, 2000))) = 0) Then Err := 'Ce fichier n''est pas une image SVG.'
  Else If ResIsText(Name) And (Pos(Chr(0), S) > 0) Then Err := 'Ce fichier contient des données binaires : ce n''est pas du texte.'
  Else If (E = 'svg') And (Pos('<script', LowerCase(S)) > 0) Then Err := 'Une image SVG ne doit pas contenir de script.';
  ContentOk := Err = '';
End;

Procedure Record_(Name, Desc : String; Size : Integer);
Begin
  If ResExists(Name) Then
    Db.Execute('UPDATE StdResource SET Kind = ' + SqlS(ResKindOf(Name)) + ', Size = ' + IntToStr(Size) + ', Description = ' +
               SqlS(Desc) + ', Updated = ' + SqlS(NowIso) + ' WHERE Name = ' + SqlS(Name))
  Else
    Db.Execute('INSERT INTO StdResource (Name, Kind, Size, Description, Updated) VALUES (' + SqlS(Name) + ', ' +
               SqlS(ResKindOf(Name)) + ', ' + IntToStr(Size) + ', ' + SqlS(Desc) + ', ' + SqlS(NowIso) + ')');
End;

Function ResUpload(Field, Name, Desc : String; Var Err : String) : Boolean;
Var Up, Tmp, S : String; Sz : Integer;
Begin
  ResUpload := False;
  Err := '';
  Up := UploadName(Field);
  If Up = '' Then
  Begin
    Err := 'Choisissez un fichier à envoyer.';
    Exit;
  End;
  If Name = '' Then Name := Up;
  If Not ResValidName(Name, Err) Then Exit;
  If ResKindOf(Name) <> ResKindOf(Up) Then
  Begin
    Err := 'Le fichier envoyé (' + Up + ') n''est pas du même type que la ressource ' + Name + '.';
    Exit;
  End;
  Sz := UploadSize(Field);
  If Sz <= 0 Then Err := 'Le fichier est vide.'
  Else If Sz > ResMaxKb * 1024 Then Err := 'Fichier trop gros : ' + IntToStr((Sz + 1023) Div 1024) + ' Ko (' +
                                           IntToStr(ResMaxKb) + ' Ko au plus).';
  If Err <> '' Then Exit;
  If Desc = '' Then Desc := Up;
  If MakeDir('/RES') Then ;
  If (CurEnv <> '') And MakeDir('/RES/' + CurEnv) Then ;
  { recu dans un fichier provisoire, verifie, puis mis en place }
  Tmp := EnvResDir(CurEnv) + '~ENVOI.TMP';
  If Not UploadSave(Field, Tmp) Then
  Begin
    Err := 'Le fichier n''a pas pu être enregistré.';
    Exit;
  End;
  S := ReadTextFile(Tmp);
  If DeleteFile(Tmp) Then ;
  If Not ContentOk(Name, S, Err) Then Exit;
  If Not WriteTextFile(EnvResDir(CurEnv) + Name, S) Then
  Begin
    Err := 'La ressource n''a pas pu être écrite dans WEB\RES.';
    Exit;
  End;
  Record_(Name, Desc, Length(S));
  Audit('StdResource', 0, 'Envoi', Name + ' (' + IntToStr(Length(S)) + ' octets)');
  ResUpload := True;
End;

Function ResSaveText(Var Id : Integer; Name, Text, Desc : String; Var Err : String) : Boolean;
Var Old : String;
Begin
  ResSaveText := False;
  Err := '';
  If Id > 0 Then
  Begin
    Old := DbScalar('SELECT Name FROM StdResource WHERE Id = ' + IntToStr(Id));
    If Old = '' Then
    Begin
      Err := 'Ressource introuvable.';
      Exit;
    End;
    { le nom d'une ressource existante ne change pas : d'autres pages s'y referent }
    Name := Old;
  End;
  If Not ResValidName(Name, Err) Then Exit;
  If Not ResIsText(Name) Then Err := 'Seules les ressources texte (CSS, JS, HTML, TXT, SVG) s''écrivent ici ; envoyez les images.'
  Else If (Id = 0) And ResExists(Name) Then Err := 'Une ressource porte déjà ce nom.'
  Else If Length(Text) > ResMaxKb * 1024 Then Err := 'Contenu trop long (' + IntToStr(ResMaxKb) + ' Ko au plus).'
  Else If Not ContentOk(Name, Text, Err) Then ;
  If Err <> '' Then Exit;
  If MakeDir('/RES') Then ;
  If (CurEnv <> '') And MakeDir('/RES/' + CurEnv) Then ;
  If Not WriteTextFile(EnvResDir(CurEnv) + Name, Text) Then
  Begin
    Err := 'La ressource n''a pas pu être écrite dans WEB\RES.';
    Exit;
  End;
  Record_(Name, Desc, Length(Text));
  Id := StrToIntDef(DbScalar('SELECT Id FROM StdResource WHERE Name = ' + SqlS(Name)), 0);
  Audit('StdResource', Id, 'Enregistrement', Name);
  ResSaveText := True;
End;

Function ResText(Name : String) : String;
Begin
  If ResExists(Name) Then ResText := ReadTextFile(EnvResDir(CurEnv) + Name) Else ResText := '';
End;

Function ResUsedBy(Name : String) : String;
Var U : String;
Begin
  U := '';
  If (Setting('theme.logo', '') = Name) Or (Setting('theme.css', '') = Name) Then U := 'le thème du site'
  Else If DbCount('StdFormDef', 'ScriptRes = ' + SqlS(Name)) > 0 Then
    U := 'le formulaire « ' + DbScalar('SELECT Name FROM StdFormDef WHERE ScriptRes = ' + SqlS(Name)) + ' »'
  Else If DbCount('StdComponent', 'Kind = ''Ressource'' AND EntityName = ' + SqlS(Name)) > 0 Then
    U := 'le composant « ' + DbScalar('SELECT Name FROM StdComponent WHERE Kind = ''Ressource'' AND EntityName = ' + SqlS(Name)) +
         ' » du tableau de bord';
  ResUsedBy := U;
End;

Function ResDelete(Id : Integer; Var Err : String) : Boolean;
Var Nm, U : String;
Begin
  ResDelete := False;
  Err := '';
  Nm := DbScalar('SELECT Name FROM StdResource WHERE Id = ' + IntToStr(Id));
  If Nm = '' Then
  Begin
    Err := 'Ressource introuvable.';
    Exit;
  End;
  U := ResUsedBy(Nm);
  If U <> '' Then
  Begin
    Err := 'La ressource ' + Nm + ' sert à ' + U + ' : retirez-la d''abord.';
    Exit;
  End;
  If DeleteFile(EnvResDir(CurEnv) + Nm) Then ;
  Db.Execute('DELETE FROM StdResource WHERE Id = ' + IntToStr(Id));
  Audit('StdResource', Id, 'Suppression', Nm);
  ResDelete := True;
End;

Function ResOptions(Kinds : String) : String;
Var Rs : RecordSet; S : String;
Begin
  S := '=(aucune)';
  Rs := Db.Query('SELECT Name, Kind FROM StdResource ORDER BY Name');
  While Not Rs.Eof Do
  Begin
    If Pos('|' + Rs['Kind'] + '|', '|' + Kinds + '|') > 0 Then S := S + '|' + Rs['Name'] + '=' + Rs['Name'];
    Rs.Next;
  End;
  Rs.Close;
  ResOptions := S;
End;

Function ResTag(Name : String) : String;
Var K : String;
Begin
  K := ResKindOf(Name);
  If Not ResExists(Name) Then ResTag := ''
  Else If K = 'Feuille de style' Then ResTag := '<link rel="stylesheet" href="' + ResUrl(Name) + '">'
  Else If K = 'Script' Then ResTag := '<script src="' + ResUrl(Name) + '"></script>'
  Else If K = 'Image' Then ResTag := '<img src="' + ResUrl(Name) + '" alt="">'
  Else If K = 'Page HTML' Then ResTag := ResText(Name)
  Else ResTag := '<pre>' + H(ResText(Name)) + '</pre>';
End;

End.

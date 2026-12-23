{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - themes et gabarits du site public : cadre
                des pages (en-tete, menu, barre laterale, pied), articles,
                commentaires, pagination, codes courts.
}

Unit CmsTheme;

{ Un theme est un fichier WEB\THEMES\<NOM>.INI :
    Nom=Aurore
    Description=...
    Version=1.0
    Auteur=...
    Barre=droite            (barre laterale : droite, gauche ou aucune)
    Couleurs=#ffffff,#1f3a68,#222222,#2a6db0   (apercu : fond, en-tete,
                             texte, accent)
  et un dossier WEB\THEMES\<NOM>\ avec STYLE.CSS (et ses images). Le
  balisage est le meme pour tous les themes (ci-dessous) : un theme le
  met en forme par sa feuille de style. Livres : AURORE (blogue clair),
  OCEAN (bandeau sarcelle, barre a gauche) et WARP (apparence d'OS/2
  Warp : fond gris, barres de titre bleues, cadres en relief).
  Le theme actif est l'option "theme" (Apparence > Themes).

  Cadre : PageOpen(titre, description, adresse canonique) ecrit l'en-tete
  HTML, le titre du site, son slogan et le menu principal ; PageClose la
  barre laterale (widgets), le pied (widgets du pied, menu du pied) et
  les points d'accroche des extensions.
  Codes courts dans le contenu : [annee] (annee courante), [galerie]
  (images de la mediatheque), [articles] (5 derniers articles). }

Interface

Uses CmsCore, CmsDb, CmsText, CmsSec, CmsFmt, CmsSeo, CmsTaxo, CmsPost, CmsMedia, CmsPlug, CmsMenu, CmsWidg;

Function ThemeDir : String;
Function ThemeList : String;
Function ThemeActive : String;
Function ThemeInfo(Name, Key : String) : String;
Function ThemeSwitch(Name : String; Var Err : String) : Boolean;
Procedure PageOpen(Title, Desc, Canon : String);
Procedure PageClose;
Function ExpandShort(S : String) : String;
{ Full : article entier (page de l'article) ; sinon jusqu'a <!--suite--> }
Procedure PostArticle(Id : Integer; Full : Boolean);
Procedure CommentsBlock(PostId : Integer);
Procedure PagerNav(Base : String; Page, Pages : Integer);
Procedure NotFound;

Implementation

Var
  CurTitle : String;

Function ThemeDir : String;
Begin
  ThemeDir := CmsRoot + 'WEB\THEMES\';
End;

Function ThemeList : String;
Var L, F, R : String; K : Integer;
Begin
  R := '|';
  L := ListFiles(ThemeDir);
  K := 2;
  While Field(L, '|', K) <> '' Do
  Begin
    F := UpperCase(Field(L, '|', K));
    If Copy(F, Length(F) - 3, 4) = '.INI' Then R := R + Copy(F, 1, Length(F) - 4) + '|';
    K := K + 1;
  End;
  ThemeList := R;
End;

Function ThemeInfo(Name, Key : String) : String;
Var T, L, Rest : String; P : Integer;
Begin
  ThemeInfo := '';
  T := ReadTextFile(ThemeDir + Name + '.INI');
  Rest := StrReplace(T, #13, '') + #10;
  While Rest <> '' Do
  Begin
    P := Pos(#10, Rest);
    L := Copy(Rest, 1, P - 1);
    Rest := Copy(Rest, P + 1, Length(Rest));
    If UpperCase(Copy(L, 1, Length(Key) + 1)) = UpperCase(Key) + '=' Then
    Begin
      ThemeInfo := Trim(Copy(L, Length(Key) + 2, 250));
      Exit;
    End;
  End;
End;

Function ThemeActive : String;
Var T : String;
Begin
  T := UpperCase(Opt('theme', 'AURORE'));
  If Not FileExists(ThemeDir + T + '.INI') Then T := 'AURORE';
  ThemeActive := T;
End;

Function ThemeSwitch(Name : String; Var Err : String) : Boolean;
Begin
  ThemeSwitch := False;
  Err := '';
  Name := UpperCase(Name);
  If (Name = '') Or (Pos('|' + Name + '|', ThemeList) = 0) Then
  Begin
    Err := 'Thème introuvable : ' + Name;
    Exit;
  End;
  SetOpt('theme', Name);
  LogAct('Thème activé', ThemeInfo(Name, 'Nom'));
  ThemeSwitch := True;
End;

Procedure PageOpen(Title, Desc, Canon : String);
Var Blog, Tag, Th, Full : String;
Begin
  Blog := Opt('blogname', CmsName);
  Tag := Opt('blogdescription', '');
  Th := ThemeActive;
  CurTitle := Title;
  If Title = '' Then Full := Blog + IfS(Tag <> '', ' - ' + Tag, '') Else Full := Title + ' - ' + Blog;
  WriteLn('<!DOCTYPE html>');
  WriteLn('<html lang="fr"><head><meta charset="utf-8"><title>' + H(Full) + '</title>');
  Write(MetaTags(Desc, Canon));
  WriteLn('<link rel="stylesheet" href="/THEMES/' + Th + '/STYLE.CSS">');
  Write(HookHead);
  WriteLn('</head><body class="theme-' + LowerCase(Th) + '">');
  Write(HookTop);
  WriteLn('<div id="page">');
  WriteLn('<div id="header"><div class="site-title"><a href="/">' + H(Blog) + '</a></div>');
  If Tag <> '' Then WriteLn('<div class="tagline">' + H(Tag) + '</div>');
  WriteLn('</div>');
  WriteLn('<div id="nav">' + MenuRender('primary', 'menu') + '</div>');
  WriteLn('<table id="body" cellspacing="0" cellpadding="0"><tr>');
  If ThemeInfo(Th, 'Barre') = 'gauche' Then
    WriteLn('<td id="sidebar" valign="top" class="left">' + WidgetsRender('sidebar') + '</td>');
  WriteLn('<td id="content" valign="top">');
End;

Procedure PageClose;
Var Th, Fw, Fm : String;
Begin
  Th := ThemeActive;
  WriteLn('</td>');
  If (ThemeInfo(Th, 'Barre') <> 'gauche') And (ThemeInfo(Th, 'Barre') <> 'aucune') Then
    WriteLn('<td id="sidebar" valign="top">' + WidgetsRender('sidebar') + '</td>');
  WriteLn('</tr></table>');
  WriteLn('<div id="footer">');
  Fw := WidgetsRender('footer');
  If Fw <> '' Then WriteLn('<div class="footer-widgets">' + Fw + '</div>');
  Fm := MenuRender('footer', 'menu footer-menu');
  If Fm <> '' Then WriteLn(Fm);
  WriteLn('<p class="credits">' + H(Opt('blogname', CmsName)) + ' &middot; propulsé par ' + CmsName +
          ' (Pascal Server Pages, base Btrieve) &middot; <a href="' + FeedLink + '">Flux RSS</a></p>');
  WriteLn('</div></div>');
  Write(HookFoot);
  WriteLn('</body></html>');
End;

Function Gallery : String;
Var Rs : RecordSet; R : String;
Begin
  R := '<div class="gallery">';
  Rs := Db.Query('SELECT Id, FileName, Title, AltText FROM CmsMedia ORDER BY Id DESC LIMIT 12');
  While Not Rs.Eof Do
  Begin
    If MediaIsImage(MediaExt(Rs['FileName'])) Then
      R := R + '<a href="/UPLOADS/' + Rs['FileName'] + '"><img src="/UPLOADS/' + Rs['FileName'] + '" alt="' +
           H(IfS(Rs['AltText'] <> '', Rs['AltText'], Rs['Title'])) + '" width="120"></a> ';
    Rs.Next;
  End;
  Rs.Close;
  Gallery := R + '</div>';
End;

Function RecentList : String;
Var Rs : RecordSet; R : String;
Begin
  R := '<ul class="recent">';
  Rs := Db.Query('SELECT Id, Title, Slug, PostDate FROM CmsPost WHERE PType = ''post'' AND Status = ''publish'' ' +
                 'ORDER BY PostDate DESC LIMIT 5');
  While Not Rs.Eof Do
  Begin
    R := R + '<li><a href="' + PostLink(Rs['Id'], 'post', Rs['Slug'], Rs['PostDate'], 0) + '">' + H(Rs['Title']) + '</a></li>';
    Rs.Next;
  End;
  Rs.Close;
  RecentList := R + '</ul>';
End;

Function ExpandShort(S : String) : String;
Begin
  If Pos('[annee]', S) > 0 Then S := StrReplace(S, '[annee]', Copy(TodayIso, 1, 4));
  If Pos('[galerie]', S) > 0 Then S := StrReplace(S, '[galerie]', Gallery);
  If Pos('[articles]', S) > 0 Then S := StrReplace(S, '[articles]', RecentList);
  ExpandShort := S;
End;

Procedure PostArticle(Id : Integer; Full : Boolean);
Var Rs : RecordSet; Url, Ty, Title, Body, Cats, Tags, DFmt, Img : String; Nc, Au, Th : Integer; More : Boolean;
Begin
  Rs := Db.Query('SELECT PType, Title, Slug, PostDate, AuthorId, ParentId, ThumbId, CmtCount, CmtOpen, Sticky, Status ' +
                 'FROM CmsPost WHERE Id = ' + IntToStr(Id));
  If Rs.Eof Then
  Begin
    Rs.Close;
    Exit;
  End;
  Ty := Rs['PType']; Title := Rs['Title'];
  Url := PostLink(Id, Ty, Rs['Slug'], Rs['PostDate'], Rs['ParentId']);
  Nc := Rs['CmtCount']; Au := Rs['AuthorId']; Th := Rs['ThumbId'];
  DFmt := Opt('date_format', 'long');
  WriteLn('<div class="post' + IfS(Ty = 'page', ' page', '') + IfS((Rs['Sticky'] = 1) And Not Full, ' sticky', '') +
          '" id="post-' + IntToStr(Id) + '">');
  If Full Then WriteLn('<h1 class="entry-title">' + H(Title) + '</h1>')
  Else WriteLn('<h2 class="entry-title"><a href="' + Url + '">' + H(Title) + '</a></h2>');
  If Ty = 'post' Then
    WriteLn('<div class="entry-meta">Publié le <a href="' + Url + '">' + DateFmt(Rs['PostDate'], DFmt) + '</a> par <a href="' +
            AuthorLink(DbScalar('SELECT Login FROM CmsUser WHERE Id = ' + IntToStr(Au))) + '">' + H(AuthorName(Au)) + '</a>' +
            IfS(Rs['Status'] <> 'publish', ' <span class="draft">(' + StatusLabel(Rs['Status']) + ')</span>', '') + '</div>');
  Rs.Close;
  Img := MediaImg(Th, 'thumb');
  If Img <> '' Then
  Begin
    If Full Then WriteLn('<div class="featured">' + Img + '</div>')
    Else WriteLn('<div class="featured"><a href="' + Url + '">' + Img + '</a></div>');
  End;
  Body := TextGet('P', Id);
  More := False;
  If Not Full Then
  Begin
    More := HasMore(Body);
    Body := BeforeMore(Body);
  End
  Else Body := StrReplace(Body, MoreTag, '<span id="suite"></span>');
  Body := Autop(ExpandShort(Body));
  If Full Then Body := HookContent(Body, Id);
  WriteLn('<div class="entry-content">');
  Write(Body);
  If More Then WriteLn('<p class="more"><a href="' + Url + '#suite">Lire la suite &raquo;</a></p>');
  WriteLn('</div>');
  If Ty = 'post' Then
  Begin
    Cats := PostTermLinks(Id, 'category');
    Tags := PostTermLinks(Id, 'tag');
    Write('<div class="entry-footer">');
    If Cats <> '' Then Write('<span class="cats">Catégories : ' + Cats + '</span> ');
    If Tags <> '' Then Write('<span class="tags">Étiquettes : ' + Tags + '</span> ');
    If Not Full Then
      Write('<span class="cmts"><a href="' + Url + '#commentaires">' +
            IfS(Nc = 0, 'Laisser un commentaire', IfS(Nc = 1, '1 commentaire', IntToStr(Nc) + ' commentaires')) + '</a></span>');
    WriteLn('</div>');
  End;
  If Full Then Write(HookAfter(Id, Title, SiteUrl + Url));
  If Full And Can('edit_posts') And PostCanEdit(Id) Then
    WriteLn('<p class="edit-link"><a href="/ADMIN/POST.PSP?id=' + IntToStr(Id) + '">Modifier</a></p>');
  WriteLn('</div>');
End;

Procedure OneComment(Rs : RecordSet; DFmt : String; Depth, PostId : Integer; Open : Boolean);
Var Au, Ur : String; Id : Integer;
Begin
  Id := Rs['Id'];
  Au := H(Rs['Author']);
  Ur := Rs['Url'];
  If Ur <> '' Then Au := '<a href="' + H(Ur) + '" rel="nofollow">' + Au + '</a>';
  WriteLn('<li class="comment' + IfS(Depth > 0, ' reply', '') + '" id="c' + IntToStr(Id) + '">');
  WriteLn('<div class="comment-meta"><b>' + Au + '</b> &middot; ' + DateFmt(Rs['CDate'], DFmt) + ', ' + TimeFmt(Rs['CDate']) +
          '</div>');
  WriteLn('<div class="comment-body">' + CommentHtml(TextGet('C', Id)) + '</div>');
  If Open And (Depth = 0) Then
    WriteLn('<div class="reply-link"><a href="?replytocom=' + IntToStr(Id) + '#repondre">Répondre</a></div>');
  WriteLn('</li>');
End;

Procedure CommentsBlock(PostId : Integer);
Var Rs, Rr : RecordSet; N, Rp : Integer; DFmt, Msg : String; Open : Boolean;
Begin
  DFmt := Opt('date_format', 'long');
  Open := DbScalar('SELECT CmtOpen FROM CmsPost WHERE Id = ' + IntToStr(PostId)) = '1';
  N := DbCount('CmsComment', 'PostId = ' + IntToStr(PostId) + ' AND Status = ''approved''');
  WriteLn('<div id="commentaires" class="comments">');
  If N > 0 Then
  Begin
    WriteLn('<h2>' + IfS(N = 1, '1 commentaire', IntToStr(N) + ' commentaires') + ' sur « ' + H(CurTitle) + ' »</h2>');
    WriteLn('<ol class="comment-list">');
    Rs := Db.Query('SELECT Id, Author, Url, CDate FROM CmsComment WHERE PostId = ' + IntToStr(PostId) +
                   ' AND Status = ''approved'' AND ParentId = 0 ORDER BY CDate');
    While Not Rs.Eof Do
    Begin
      OneComment(Rs, DFmt, 0, PostId, Open);
      Rr := Db.Query('SELECT Id, Author, Url, CDate FROM CmsComment WHERE ParentId = ' + IntToStr(Rs['Id']) +
                     ' AND Status = ''approved'' ORDER BY CDate');
      If Not Rr.Eof Then
      Begin
        WriteLn('<ol class="children">');
        While Not Rr.Eof Do
        Begin
          OneComment(Rr, DFmt, 1, PostId, Open);
          Rr.Next;
        End;
        WriteLn('</ol>');
      End;
      Rr.Close;
      Rs.Next;
    End;
    Rs.Close;
    WriteLn('</ol>');
  End;
  Msg := Session('cmsmsg');
  If Msg <> '' Then
  Begin
    WriteLn('<div class="notice">' + H(Msg) + '</div>');
    Session('cmsmsg') := '';
  End;
  If Open Then
  Begin
    Rp := ParamInt('replytocom', 0);
    WriteLn('<div id="repondre" class="comment-form"><h2>' + IfS(Rp > 0, 'Répondre à ' +
            H(DbScalar('SELECT Author FROM CmsComment WHERE Id = ' + IntToStr(Rp))), 'Laisser un commentaire') + '</h2>');
    WriteLn('<form method="post" action="/COMMENT.PSP">' + CsrfField);
    WriteLn('<input type="hidden" name="post" value="' + IntToStr(PostId) + '"><input type="hidden" name="parent" value="' +
            IntToStr(Rp) + '">');
    If LoggedIn Then WriteLn('<p>Connecté en tant que <b>' + H(UserName) + '</b>.</p>')
    Else
    Begin
      WriteLn('<p class="hint">Votre adresse électronique ne sera pas publiée.' +
              IfS(Opt('require_name_email', '1') = '1', ' Le nom et l''adresse sont obligatoires.', '') + '</p>');
      WriteLn('<p><label>Nom<br><input type="text" name="author" size="30" maxlength="60" value="' + H(Session('cmsauthor')) + '"></label></p>');
      WriteLn('<p><label>Adresse électronique<br><input type="text" name="email" size="30" maxlength="80" value="' +
              H(Session('cmsemail')) + '"></label></p>');
      WriteLn('<p><label>Site Web<br><input type="text" name="url" size="30" maxlength="120"></label></p>');
      { champ piege : invisible pour les personnes, rempli par les robots }
      WriteLn('<p class="trap" style="display:none"><label>Ne pas remplir<input type="text" name="site2" value=""></label></p>');
    End;
    WriteLn('<p><label>Commentaire<br><textarea name="comment" rows="6" cols="60"></textarea></label></p>');
    WriteLn('<p><button type="submit">Publier le commentaire</button></p></form></div>');
  End
  Else WriteLn('<p class="closed">Les commentaires sont fermés.</p>');
  WriteLn('</div>');
End;

Procedure PagerNav(Base : String; Page, Pages : Integer);
Var K : Integer;
Begin
  If Pages <= 1 Then Exit;
  Write('<div class="pagination">');
  If Page > 1 Then Write('<a class="prev" href="' + PagedLink(Base, Page - 1) + '">&laquo; Articles plus récents</a> ');
  For K := 1 To Pages Do
    If K = Page Then Write('<span class="current">' + IntToStr(K) + '</span> ')
    Else Write('<a href="' + PagedLink(Base, K) + '">' + IntToStr(K) + '</a> ');
  If Page < Pages Then Write('<a class="next" href="' + PagedLink(Base, Page + 1) + '">Articles plus anciens &raquo;</a>');
  WriteLn('</div>');
End;

Procedure NotFound;
Begin
  Response.Status := '404 Not Found';
  PageOpen('Page introuvable', '', '');
  WriteLn('<div class="post"><h1 class="entry-title">Page introuvable</h1>');
  WriteLn('<div class="entry-content"><p>Cette adresse ne correspond à aucun article ni à aucune page. Essayez une recherche :</p>');
  WriteLn('<form method="get" action="/INDEX.PSP"><input type="text" name="s" size="30"> <button type="submit">Rechercher</button></form>');
  WriteLn('</div></div>');
  PageClose;
End;

End.

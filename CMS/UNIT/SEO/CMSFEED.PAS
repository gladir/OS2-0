{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - flux RSS 2.0 des articles (tous, ou d'une
                categorie / etiquette) et plan du site XML.
}

Unit CmsFeed;

{ FeedRss(Where, Titre) ecrit un flux RSS 2.0 des derniers articles
  publies (reglage rss_count, 10 par defaut) : titre, lien, date au
  format RFC 822, auteur, categories, resume (ou article entier si le
  reglage rss_full vaut 1). Adresse : /flux/ (adresses lisibles) ou
  /FEED.PSP ; /categorie/x/flux/ n'est pas prevu : /FEED.PSP?cat=x.
  SitemapXml ecrit le plan du site (protocole sitemaps.org) des articles
  et des pages publies : /SITEMAP.PSP. }

Interface

Uses CmsCore, CmsDb, CmsText, CmsFmt, CmsSeo, CmsTaxo, CmsPost;

Function Rfc822(Iso : String) : String;
Procedure FeedRss(Where, Title : String);
Procedure SitemapXml;

Implementation

Function X(S : String) : String;
Begin
  X := H(S);
End;

Function Rfc822(Iso : String) : String;
Const
  Mo = 'JanFebMarAprMayJunJulAugSepOctNovDec';
  Dy = 'SunMonTueWedThuFriSat';
Var Y, M, D, W : Integer;
Begin
  Y := StrToIntDef(Copy(Iso, 1, 4), 2026);
  M := StrToIntDef(Copy(Iso, 6, 2), 1);
  D := StrToIntDef(Copy(Iso, 9, 2), 1);
  If (M < 1) Or (M > 12) Then M := 1;
  W := DayOfWeek(EncodeDate(Y, M, D));
  If (W < 1) Or (W > 7) Then W := 1;
  Rfc822 := Copy(Dy, (W - 1) * 3 + 1, 3) + ', ' + Pad(D, 2) + ' ' + Copy(Mo, (M - 1) * 3 + 1, 3) + ' ' + IntToStr(Y) + ' ' +
            Copy(Iso, 12, 8) + ' +0000';
End;

Procedure FeedRss(Where, Title : String);
Var Rs : RecordSet; Base, Blog, Url, Body, Cats, C : String; N, K, Id : Integer;
Begin
  Base := SiteUrl;
  Blog := Opt('blogname', CmsName);
  N := OptInt('rss_count', 10);
  If (N < 1) Or (N > 50) Then N := 10;
  Response.ContentType := 'application/rss+xml; charset=utf-8';
  WriteLn('<?xml version="1.0" encoding="utf-8"?>');
  WriteLn('<rss version="2.0"><channel>');
  WriteLn('<title>' + X(Blog + IfS(Title <> '', ' - ' + Title, '')) + '</title>');
  WriteLn('<link>' + X(Base + '/') + '</link>');
  WriteLn('<description>' + X(Opt('blogdescription', '')) + '</description>');
  WriteLn('<language>fr</language>');
  WriteLn('<generator>' + CmsName + ' ' + CmsVersion + '</generator>');
  WriteLn('<lastBuildDate>' + Rfc822(NowIso) + '</lastBuildDate>');
  Rs := Db.Query('SELECT Id, Title, Slug, PostDate, AuthorId, Excerpt FROM CmsPost WHERE PType = ''post'' AND ' +
                 'Status = ''publish''' + Where + ' ORDER BY PostDate DESC LIMIT ' + IntToStr(N));
  While Not Rs.Eof Do
  Begin
    Id := Rs['Id'];
    Url := Base + PostLink(Id, 'post', Rs['Slug'], Rs['PostDate'], 0);
    Body := TextGet('P', Id);
    WriteLn('<item>');
    WriteLn('<title>' + X(Rs['Title']) + '</title>');
    WriteLn('<link>' + X(Url) + '</link>');
    WriteLn('<guid isPermaLink="false">' + X(Base + '/INDEX.PSP?p=' + IntToStr(Id)) + '</guid>');
    WriteLn('<pubDate>' + Rfc822(Rs['PostDate']) + '</pubDate>');
    WriteLn('<author>' + X(AuthorName(Rs['AuthorId'])) + '</author>');
    Cats := PostTermNames(Id, 'category');
    K := 1;
    C := Field(Cats, ',', K);
    While C <> '' Do
    Begin
      WriteLn('<category>' + X(Trim(C)) + '</category>');
      K := K + 1;
      C := Field(Cats, ',', K);
    End;
    If Opt('rss_full', '0') = '1' Then
      WriteLn('<description>' + X(Autop(Body)) + '</description>')
    Else If Rs['Excerpt'] <> '' Then
      WriteLn('<description>' + X(Rs['Excerpt']) + '</description>')
    Else
      WriteLn('<description>' + X(Words(StripTags(BeforeMore(Body)), 55)) + '</description>');
    WriteLn('<comments>' + X(Url + '#commentaires') + '</comments>');
    WriteLn('</item>');
    Rs.Next;
  End;
  Rs.Close;
  WriteLn('</channel></rss>');
End;

Procedure SitemapXml;
Var Rs : RecordSet; Base : String;
Begin
  Base := SiteUrl;
  Response.ContentType := 'application/xml; charset=utf-8';
  WriteLn('<?xml version="1.0" encoding="utf-8"?>');
  WriteLn('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">');
  WriteLn('<url><loc>' + X(Base + '/') + '</loc><changefreq>daily</changefreq></url>');
  Rs := Db.Query('SELECT Id, PType, Slug, PostDate, ParentId, Modified FROM CmsPost WHERE Status = ''publish'' ' +
                 'ORDER BY PostDate DESC');
  While Not Rs.Eof Do
  Begin
    WriteLn('<url><loc>' + X(Base + PostLink(Rs['Id'], Rs['PType'], Rs['Slug'], Rs['PostDate'], Rs['ParentId'])) +
            '</loc><lastmod>' + Copy(Rs['Modified'], 1, 10) + '</lastmod></url>');
    Rs.Next;
  End;
  Rs.Close;
  WriteLn('</urlset>');
End;

End.

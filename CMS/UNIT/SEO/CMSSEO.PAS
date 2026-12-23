{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - adresses lisibles (permaliens), analyse
                de l'adresse demandee (routage), balises meta.
}

Unit CmsSeo;

{ Trois structures d'adresse (Reglages > Permaliens, option permalink) :
    simple  /INDEX.PSP?p=12, ?page_id=3, ?cat=nouvelles, ?tag=os2,
            ?author=admin, ?m=202612, ?s=mot, &paged=2
    date    /2026/12/bonjour/ (articles), /a-propos/ (pages)
    nom     /bonjour/ (articles et pages)
  Avec "date" et "nom", les archives sont /categorie/<nom>/,
  /etiquette/<nom>/, /auteur/<identifiant>/, /2026/12/, /2026/,
  /recherche/<mot>/, le flux /flux/, et la page N d'une liste
  .../page/N/.

  Ces adresses n'existent pas sur le disque : le Serveur Web execute pour
  elles la page d'erreur 404 du site, qui est WEB\INDEX.PSP (Erreur=404,
  /INDEX.PSP, ajoute par CMS Administration), avec l'adresse demandee
  dans Request.ServerVariables('URL'). RouteParse la decoupe :
    RtKind  home, single (article ou page par son nom), post (par numero),
            page, cat, tag, author, date, search, feed, notfound
    RtSlug, RtY, RtM, RtPaged, RtId. }

Interface

Uses CmsCore, CmsDb;

Var
  RtKind, RtSlug, RtPath : String;
  RtY, RtM, RtPaged, RtId : Integer;

Function PermaMode : String;
Function SiteUrl : String;
Function HomeLink : String;
Function PostLink(Id : Integer; PType, Slug, PostDate : String; ParentId : Integer) : String;
Function PostLinkId(Id : Integer) : String;
Function TermLink(Tax, Slug : String) : String;
Function AuthorLink(Login : String) : String;
Function MonthLink(Y, M : Integer) : String;
Function SearchLink(Q : String) : String;
Function FeedLink : String;
{ page N d'une liste dont l'adresse de la premiere page est Base }
Function PagedLink(Base : String; N : Integer) : String;
Procedure RouteParse;
Function MetaTags(Desc, Canon : String) : String;

Implementation

Function PermaMode : String;
Var M : String;
Begin
  M := Opt('permalink', 'date');
  If (M <> 'simple') And (M <> 'nom') Then M := 'date';
  PermaMode := M;
End;

Function SiteUrl : String;
Var Hs : String;
Begin
  Hs := Request.ServerVariables('HTTP_HOST');
  If Hs = '' Then Hs := 'localhost';
  SiteUrl := 'http://' + Hs;
End;

Function HomeLink : String;
Begin
  HomeLink := '/';
End;

Function PagePath(Id : Integer) : String;
Var Rs : RecordSet; P, Guard : Integer; S : String;
Begin
  { /parent/enfant/ : on remonte les pages parentes (10 niveaux au plus) }
  S := ''; P := Id; Guard := 0;
  While (P > 0) And (Guard < 10) Do
  Begin
    Rs := Db.Query('SELECT Slug, ParentId FROM CmsPost WHERE Id = ' + IntToStr(P));
    If Rs.Eof Then P := 0
    Else
    Begin
      S := Rs['Slug'] + '/' + S;
      P := Rs['ParentId'];
    End;
    Rs.Close;
    Guard := Guard + 1;
  End;
  PagePath := '/' + S;
End;

Function PostLink(Id : Integer; PType, Slug, PostDate : String; ParentId : Integer) : String;
Var M : String;
Begin
  M := PermaMode;
  If (M = 'simple') Or (Slug = '') Then
  Begin
    If PType = 'page' Then PostLink := '/INDEX.PSP?page_id=' + IntToStr(Id) Else PostLink := '/INDEX.PSP?p=' + IntToStr(Id);
  End
  Else If PType = 'page' Then
  Begin
    If ParentId > 0 Then PostLink := PagePath(ParentId) + Slug + '/' Else PostLink := '/' + Slug + '/';
  End
  Else If M = 'nom' Then PostLink := '/' + Slug + '/'
  Else PostLink := '/' + Copy(PostDate, 1, 4) + '/' + Copy(PostDate, 6, 2) + '/' + Slug + '/';
End;

Function PostLinkId(Id : Integer) : String;
Var Rs : RecordSet;
Begin
  PostLinkId := '/';
  Rs := Db.Query('SELECT PType, Slug, PostDate, ParentId FROM CmsPost WHERE Id = ' + IntToStr(Id));
  If Not Rs.Eof Then PostLinkId := PostLink(Id, Rs['PType'], Rs['Slug'], Rs['PostDate'], Rs['ParentId']);
  Rs.Close;
End;

Function TermLink(Tax, Slug : String) : String;
Begin
  If PermaMode = 'simple' Then
  Begin
    If Tax = 'tag' Then TermLink := '/INDEX.PSP?tag=' + UrlE(Slug) Else TermLink := '/INDEX.PSP?cat=' + UrlE(Slug);
  End
  Else If Tax = 'tag' Then TermLink := '/etiquette/' + Slug + '/'
  Else TermLink := '/categorie/' + Slug + '/';
End;

Function AuthorLink(Login : String) : String;
Begin
  If PermaMode = 'simple' Then AuthorLink := '/INDEX.PSP?author=' + UrlE(Login)
  Else AuthorLink := '/auteur/' + LowerCase(Login) + '/';
End;

Function MonthLink(Y, M : Integer) : String;
Begin
  If PermaMode = 'simple' Then
  Begin
    If M > 0 Then MonthLink := '/INDEX.PSP?m=' + IntToStr(Y) + Pad(M, 2) Else MonthLink := '/INDEX.PSP?m=' + IntToStr(Y);
  End
  Else If M > 0 Then MonthLink := '/' + IntToStr(Y) + '/' + Pad(M, 2) + '/'
  Else MonthLink := '/' + IntToStr(Y) + '/';
End;

Function SearchLink(Q : String) : String;
Begin
  SearchLink := '/INDEX.PSP?s=' + UrlE(Q);
End;

Function FeedLink : String;
Begin
  If PermaMode = 'simple' Then FeedLink := '/FEED.PSP' Else FeedLink := '/flux/';
End;

Function PagedLink(Base : String; N : Integer) : String;
Begin
  If N <= 1 Then PagedLink := Base
  Else If Pos('?', Base) > 0 Then PagedLink := Base + '&paged=' + IntToStr(N)
  Else If (PermaMode = 'simple') Or (Copy(Base, Length(Base), 1) <> '/') Then PagedLink := Base + '?paged=' + IntToStr(N)
  Else PagedLink := Base + 'page/' + IntToStr(N) + '/';
End;

Function AllDigits(S : String) : Boolean;
Var K : Integer;
Begin
  AllDigits := S <> '';
  For K := 1 To Length(S) Do
    If (S[K] < '0') Or (S[K] > '9') Then AllDigits := False;
End;

Procedure RouteParse;
Var U, Seg, Rest : String; N, P, K : Integer; Segs : Array[1..8] Of String;
Begin
  RtKind := 'home'; RtSlug := ''; RtY := 0; RtM := 0; RtId := 0;
  RtPaged := ParamInt('paged', 1);
  If RtPaged < 1 Then RtPaged := 1;
  { --- adresses simples (parametres) --- }
  If ParamInt('p', 0) > 0 Then
  Begin
    RtKind := 'post'; RtId := ParamInt('p', 0);
  End
  Else If ParamInt('page_id', 0) > 0 Then
  Begin
    RtKind := 'page'; RtId := ParamInt('page_id', 0);
  End
  Else If Param('cat') <> '' Then
  Begin
    RtKind := 'cat'; RtSlug := LowerCase(Param('cat'));
  End
  Else If Param('tag') <> '' Then
  Begin
    RtKind := 'tag'; RtSlug := LowerCase(Param('tag'));
  End
  Else If Param('author') <> '' Then
  Begin
    RtKind := 'author'; RtSlug := Param('author');
  End
  Else If Param('m') <> '' Then
  Begin
    RtKind := 'date'; RtY := StrToIntDef(Copy(Param('m'), 1, 4), 0); RtM := StrToIntDef(Copy(Param('m'), 5, 2), 0);
  End
  Else If Request.QueryString('s') <> '' Then
  Begin
    RtKind := 'search'; RtSlug := Param('s');
  End
  Else If Param('feed') <> '' Then RtKind := 'feed';
  If RtKind <> 'home' Then Exit;
  { --- adresses lisibles : /a/b/c/ --- }
  U := Request.ServerVariables('URL');
  RtPath := U;
  If UpperCase(Copy(U, Length(U) - 8, 9)) = 'INDEX.PSP' Then U := Copy(U, 1, Length(U) - 9);
  N := 0;
  Rest := U + '/';
  While (Rest <> '') And (N < 8) Do
  Begin
    P := Pos('/', Rest);
    Seg := Copy(Rest, 1, P - 1);
    Rest := Copy(Rest, P + 1, Length(Rest));
    If Seg <> '' Then
    Begin
      N := N + 1;
      Segs[N] := LowerCase(Seg);
    End;
  End;
  If Rest <> '' Then
  Begin
    RtKind := 'notfound';
    Exit;
  End;
  { .../page/N/ }
  If (N >= 2) And (Segs[N - 1] = 'page') And AllDigits(Segs[N]) Then
  Begin
    RtPaged := StrToIntDef(Segs[N], 1);
    N := N - 2;
  End;
  If N = 0 Then Exit;
  If (N = 1) And (Segs[1] = 'flux') Then RtKind := 'feed'
  Else If (N = 2) And (Segs[1] = 'categorie') Then
  Begin
    RtKind := 'cat'; RtSlug := Segs[2];
  End
  Else If (N = 2) And (Segs[1] = 'etiquette') Then
  Begin
    RtKind := 'tag'; RtSlug := Segs[2];
  End
  Else If (N = 2) And (Segs[1] = 'auteur') Then
  Begin
    RtKind := 'author'; RtSlug := Segs[2];
  End
  Else If (N = 2) And (Segs[1] = 'recherche') Then
  Begin
    RtKind := 'search'; RtSlug := Segs[2];
  End
  Else If AllDigits(Segs[1]) And (Length(Segs[1]) = 4) Then
  Begin
    RtY := StrToIntDef(Segs[1], 0);
    If N = 1 Then RtKind := 'date'
    Else If (N = 2) And AllDigits(Segs[2]) Then
    Begin
      RtKind := 'date'; RtM := StrToIntDef(Segs[2], 0);
    End
    Else If (N = 3) And AllDigits(Segs[2]) Then
    Begin
      RtKind := 'single'; RtM := StrToIntDef(Segs[2], 0); RtSlug := Segs[3];
    End
    Else RtKind := 'notfound';
  End
  Else
  Begin
    { /nom/ ou /parent/enfant/ : le dernier segment est le nom }
    RtKind := 'single';
    RtSlug := Segs[N];
    For K := 1 To N Do
      If Slugify(Segs[K]) <> Segs[K] Then RtKind := 'notfound';
  End;
End;

Function MetaTags(Desc, Canon : String) : String;
Var S : String;
Begin
  S := '';
  If Desc <> '' Then S := S + '<meta name="description" content="' + H(Clip(Desc, 160)) + '">' + #10;
  If Canon <> '' Then S := S + '<link rel="canonical" href="' + H(SiteUrl + Canon) + '">' + #10;
  S := S + '<link rel="alternate" type="application/rss+xml" title="' + H(Opt('blogname', CmsName)) + ' - flux" href="' +
       FeedLink + '">' + #10;
  S := S + '<meta name="generator" content="' + CmsName + ' ' + CmsVersion + '">' + #10;
  MetaTags := S;
End;

End.

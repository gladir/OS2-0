{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - widgets de la barre laterale et du pied de
                page : recherche, articles recents, commentaires recents,
                archives, categories, nuage d'etiquettes, pages, texte,
                meta, les plus lus.
}

Unit CmsWidg;

{ CmsWidget (WIDGETS.DAT) : Area ('sidebar' barre laterale, 'footer' pied
  de page), Kind, Title, Setting (nombre d'elements), Position, Active.
  Le texte d'un widget Texte (HTML permis, nettoye par Sanitize) est dans
  CmsText (Kind 'W'). WidgetsRender(Area) ecrit les widgets actifs dans
  l'ordre de Position ; Apparence > Widgets les ajoute, les modifie, les
  deplace et les retire. }

Interface

Uses CmsCore, CmsDb, CmsText, CmsSeo, CmsFmt, CmsPlug;

Function WidgetKinds : String;
Function WidgetKindLabel(Kind : String) : String;
Function WidgetsRender(Area : String) : String;
Function WidgetAdd(Area, Kind : String; Var Err : String) : Boolean;
Function WidgetSave(Id : Integer; Title, Setting, Text : String; Var Err : String) : Boolean;
Procedure WidgetDelete(Id : Integer);
Procedure WidgetMove(Id, Dir : Integer);

Implementation

Function WidgetKinds : String;
Begin
  WidgetKinds := 'search=Recherche|recent=Articles récents|comments=Commentaires récents|archives=Archives|' +
                 'categories=Catégories|tags=Nuage d''étiquettes|pages=Pages|text=Texte|meta=Méta|popular=Les plus lus';
End;

Function WidgetKindLabel(Kind : String) : String;
Var L, F : String; K : Integer;
Begin
  WidgetKindLabel := Kind;
  L := WidgetKinds;
  K := 1;
  F := Field(L, '|', K);
  While F <> '' Do
  Begin
    If Field(F, '=', 1) = Kind Then WidgetKindLabel := Field(F, '=', 2);
    K := K + 1;
    F := Field(L, '|', K);
  End;
End;

Function WRecent(N : Integer) : String;
Var Rs : RecordSet; R : String;
Begin
  R := '<ul>';
  Rs := Db.Query('SELECT Id, Title, Slug, PostDate FROM CmsPost WHERE PType = ''post'' AND Status = ''publish'' ' +
                 'ORDER BY PostDate DESC LIMIT ' + IntToStr(N));
  While Not Rs.Eof Do
  Begin
    R := R + '<li><a href="' + PostLink(Rs['Id'], 'post', Rs['Slug'], Rs['PostDate'], 0) + '">' + H(Rs['Title']) + '</a></li>';
    Rs.Next;
  End;
  Rs.Close;
  WRecent := R + '</ul>';
End;

Function WPopular(N : Integer) : String;
Var Rs : RecordSet; R : String;
Begin
  R := '<ul>';
  Rs := Db.Query('SELECT Id, Title, Slug, PostDate, Views FROM CmsPost WHERE PType = ''post'' AND Status = ''publish'' ' +
                 'ORDER BY Views DESC LIMIT ' + IntToStr(N));
  While Not Rs.Eof Do
  Begin
    R := R + '<li><a href="' + PostLink(Rs['Id'], 'post', Rs['Slug'], Rs['PostDate'], 0) + '">' + H(Rs['Title']) +
         '</a> <span class="count">(' + IntToStr(Rs['Views']) + ')</span></li>';
    Rs.Next;
  End;
  Rs.Close;
  WPopular := R + '</ul>';
End;

Function WComments(N : Integer) : String;
Var Rs : RecordSet; R : String;
Begin
  R := '<ul>';
  Rs := Db.Query('SELECT Id, PostId, Author FROM CmsComment WHERE Status = ''approved'' ORDER BY CDate DESC LIMIT ' + IntToStr(N));
  While Not Rs.Eof Do
  Begin
    R := R + '<li>' + H(Rs['Author']) + ' dans <a href="' + PostLinkId(Rs['PostId']) + '#c' + IntToStr(Rs['Id']) + '">' +
         H(DbScalar('SELECT Title FROM CmsPost WHERE Id = ' + IntToStr(Rs['PostId']))) + '</a></li>';
    Rs.Next;
  End;
  Rs.Close;
  WComments := R + '</ul>';
End;

Function WArchives : String;
Var Rs : RecordSet; R, Cur, M : String; N : Integer;
Begin
  R := '<ul>'; Cur := ''; N := 0;
  Rs := Db.Query('SELECT PostDate FROM CmsPost WHERE PType = ''post'' AND Status = ''publish'' ORDER BY PostDate DESC');
  While Not Rs.Eof Do
  Begin
    M := Copy(Rs['PostDate'], 1, 7);
    If M <> Cur Then
    Begin
      If Cur <> '' Then
        R := R + '<li><a href="' + MonthLink(StrToIntDef(Copy(Cur, 1, 4), 0), StrToIntDef(Copy(Cur, 6, 2), 0)) + '">' +
             MonthName(StrToIntDef(Copy(Cur, 6, 2), 0)) + ' ' + Copy(Cur, 1, 4) + '</a> <span class="count">(' +
             IntToStr(N) + ')</span></li>';
      Cur := M; N := 0;
    End;
    N := N + 1;
    Rs.Next;
  End;
  Rs.Close;
  If Cur <> '' Then
    R := R + '<li><a href="' + MonthLink(StrToIntDef(Copy(Cur, 1, 4), 0), StrToIntDef(Copy(Cur, 6, 2), 0)) + '">' +
         MonthName(StrToIntDef(Copy(Cur, 6, 2), 0)) + ' ' + Copy(Cur, 1, 4) + '</a> <span class="count">(' +
         IntToStr(N) + ')</span></li>';
  WArchives := R + '</ul>';
End;

Function WCategories(Parent : Integer) : String;
Var Rs : RecordSet; R : String;
Begin
  R := '';
  Rs := Db.Query('SELECT Id, Name, Slug, PostCount FROM CmsTerm WHERE Taxonomy = ''category'' AND ParentId = ' +
                 IntToStr(Parent) + ' ORDER BY Name');
  While Not Rs.Eof Do
  Begin
    If (Rs['PostCount'] > 0) Or (DbCount('CmsTerm', 'ParentId = ' + IntToStr(Rs['Id'])) > 0) Then
      R := R + '<li><a href="' + TermLink('category', Rs['Slug']) + '">' + H(Rs['Name']) + '</a> <span class="count">(' +
           IntToStr(Rs['PostCount']) + ')</span>' + WCategories(Rs['Id']) + '</li>';
    Rs.Next;
  End;
  Rs.Close;
  If R <> '' Then R := '<ul>' + R + '</ul>';
  WCategories := R;
End;

Function WTags : String;
Var Rs : RecordSet; R : String; Mx, Sz : Integer;
Begin
  Mx := StrToIntDef(DbScalar('SELECT MAX(PostCount) FROM CmsTerm WHERE Taxonomy = ''tag'''), 1);
  If Mx < 1 Then Mx := 1;
  R := '<p class="tagcloud">';
  Rs := Db.Query('SELECT Name, Slug, PostCount FROM CmsTerm WHERE Taxonomy = ''tag'' AND PostCount > 0 ORDER BY Name');
  While Not Rs.Eof Do
  Begin
    Sz := 85 + (Rs['PostCount'] * 75) Div Mx;
    R := R + '<a href="' + TermLink('tag', Rs['Slug']) + '" style="font-size:' + IntToStr(Sz) + '%">' + H(Rs['Name']) + '</a> ';
    Rs.Next;
  End;
  Rs.Close;
  WTags := R + '</p>';
End;

Function WPages : String;
Var Rs : RecordSet; R : String;
Begin
  R := '<ul>';
  Rs := Db.Query('SELECT Id, Title, Slug, PostDate, ParentId FROM CmsPost WHERE PType = ''page'' AND Status = ''publish'' ' +
                 'ORDER BY MenuOrder, Title');
  While Not Rs.Eof Do
  Begin
    R := R + '<li><a href="' + PostLink(Rs['Id'], 'page', Rs['Slug'], Rs['PostDate'], Rs['ParentId']) + '">' +
         H(Rs['Title']) + '</a></li>';
    Rs.Next;
  End;
  Rs.Close;
  WPages := R + '</ul>';
End;

Function WMeta : String;
Begin
  WMeta := '<ul><li><a href="/ADMIN/INDEX.PSP">Administration</a></li><li><a href="/LOGIN.PSP">Connexion</a></li>' +
           '<li><a href="' + FeedLink + '">Flux des articles (RSS)</a></li></ul>';
End;

Function WSearch : String;
Begin
  WSearch := '<form class="searchform" method="get" action="/INDEX.PSP"><input type="text" name="s" size="16" ' +
             'value="' + H(Request.QueryString('s')) + '"> <button type="submit">Rechercher</button></form>';
End;

Function WidgetsRender(Area : String) : String;
Var Rs : RecordSet; R, K, Body : String; N : Integer;
Begin
  R := '';
  Rs := Db.Query('SELECT Id, Kind, Title, Setting FROM CmsWidget WHERE Area = ' + SqlS(Area) + ' AND Active = 1 ORDER BY Position');
  While Not Rs.Eof Do
  Begin
    K := Rs['Kind'];
    N := StrToIntDef(Rs['Setting'], 5);
    If (N < 1) Or (N > 20) Then N := 5;
    Body := '';
    If K = 'search' Then Body := WSearch
    Else If K = 'recent' Then Body := WRecent(N)
    Else If K = 'comments' Then Body := WComments(N)
    Else If K = 'archives' Then Body := WArchives
    Else If K = 'categories' Then Body := WCategories(0)
    Else If K = 'tags' Then Body := WTags
    Else If K = 'pages' Then Body := WPages
    Else If K = 'meta' Then Body := WMeta
    Else If K = 'text' Then Body := Autop(TextGet('W', Rs['Id']))
    Else If (K = 'popular') And PlugActive('compteur') Then Body := WPopular(N);
    If Body <> '' Then
    Begin
      R := R + '<div class="widget widget-' + K + '">';
      If Rs['Title'] <> '' Then R := R + '<h3>' + H(Rs['Title']) + '</h3>';
      R := R + Body + '</div>' + #10;
    End;
    Rs.Next;
  End;
  Rs.Close;
  WidgetsRender := R;
End;

Function WidgetAdd(Area, Kind : String; Var Err : String) : Boolean;
Var P : Integer;
Begin
  WidgetAdd := False;
  Err := '';
  If (Area <> 'sidebar') And (Area <> 'footer') Then Area := 'sidebar';
  If Pos('|' + Kind + '=', '|' + WidgetKinds) = 0 Then
  Begin
    Err := 'Sorte de widget inconnue.';
    Exit;
  End;
  P := StrToIntDef(DbScalar('SELECT MAX(Position) FROM CmsWidget WHERE Area = ' + SqlS(Area)), 0) + 1;
  Db.Execute('INSERT INTO CmsWidget (Area, Kind, Title, Setting, Position, Active) VALUES (' + SqlS(Area) + ', ' + SqlS(Kind) +
             ', ' + SqlS(WidgetKindLabel(Kind)) + ', ''5'', ' + IntToStr(P) + ', 1)');
  LogAct('Widget ajouté', WidgetKindLabel(Kind) + ' (' + Area + ')');
  WidgetAdd := True;
End;

Function WidgetSave(Id : Integer; Title, Setting, Text : String; Var Err : String) : Boolean;
Begin
  WidgetSave := False;
  Err := '';
  If DbCount('CmsWidget', 'Id = ' + IntToStr(Id)) = 0 Then
  Begin
    Err := 'Widget introuvable.';
    Exit;
  End;
  Db.Execute('UPDATE CmsWidget SET Title = ' + SqlS(Clip(Title, 80)) + ', Setting = ' + SqlS(IntToStr(StrToIntDef(Setting, 5))) +
             ' WHERE Id = ' + IntToStr(Id));
  If DbScalar('SELECT Kind FROM CmsWidget WHERE Id = ' + IntToStr(Id)) = 'text' Then TextSet('W', Id, Sanitize(Text));
  WidgetSave := True;
End;

Procedure WidgetDelete(Id : Integer);
Begin
  Db.Execute('DELETE FROM CmsWidget WHERE Id = ' + IntToStr(Id));
  TextDel('W', Id);
End;

Procedure WidgetMove(Id, Dir : Integer);
Var Rs : RecordSet; Area, Cmp, Ord_ : String; P, Q, Other : Integer;
Begin
  Rs := Db.Query('SELECT Area, Position FROM CmsWidget WHERE Id = ' + IntToStr(Id));
  If Rs.Eof Then
  Begin
    Rs.Close;
    Exit;
  End;
  Area := Rs['Area']; P := Rs['Position'];
  Rs.Close;
  If Dir < 0 Then
  Begin
    Cmp := '<'; Ord_ := 'DESC';
  End
  Else
  Begin
    Cmp := '>'; Ord_ := '';
  End;
  Rs := Db.Query('SELECT Id, Position FROM CmsWidget WHERE Area = ' + SqlS(Area) + ' AND Position ' + Cmp + ' ' + IntToStr(P) +
                 ' ORDER BY Position ' + Ord_ + ' LIMIT 1');
  If Not Rs.Eof Then
  Begin
    Other := Rs['Id']; Q := Rs['Position'];
    Db.Execute('UPDATE CmsWidget SET Position = ' + IntToStr(Q) + ' WHERE Id = ' + IntToStr(Id));
    Db.Execute('UPDATE CmsWidget SET Position = ' + IntToStr(P) + ' WHERE Id = ' + IntToStr(Other));
  End;
  Rs.Close;
End;

End.

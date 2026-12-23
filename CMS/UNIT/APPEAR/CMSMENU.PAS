{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - menus du site (emplacements principal et
                pied de page) : elements, ordre, sous-elements.
}

Unit CmsMenu;

{ CmsMenuItem (MENUITEM.DAT) : MenuLoc ('primary' en haut de chaque page,
  'footer' au pied), Label, Kind (home : accueil, page : une page,
  cat : une categorie, custom : une adresse), RefId (page ou categorie),
  Url (custom), ParentId (sous-element d'un autre, un niveau), Position.
  Sans element dans le menu principal, le theme montre "Accueil" et les
  pages publiees de premier niveau (MenuFallback). }

Interface

Uses CmsCore, CmsDb, CmsSeo;

Function MenuItemUrl(Kind : String; RefId : Integer; Url : String) : String;
Function MenuRender(Loc, Cls : String) : String;
Function MenuAdd(Loc, Kind : String; RefId : Integer; Lbl, Url : String; Var Err : String) : Boolean;
Procedure MenuDelete(Id : Integer);
Procedure MenuMove(Id, Dir : Integer);
Function MenuUpdate(Id : Integer; Lbl, Url : String; ParentId : Integer; Var Err : String) : Boolean;
Function MenuLocLabel(Loc : String) : String;

Implementation

Function MenuLocLabel(Loc : String) : String;
Begin
  If Loc = 'footer' Then MenuLocLabel := 'Menu du pied de page' Else MenuLocLabel := 'Menu principal';
End;

Function MenuItemUrl(Kind : String; RefId : Integer; Url : String) : String;
Var Rs : RecordSet;
Begin
  MenuItemUrl := '/';
  If Kind = 'custom' Then MenuItemUrl := Url
  Else If Kind = 'page' Then MenuItemUrl := PostLinkId(RefId)
  Else If Kind = 'cat' Then
  Begin
    Rs := Db.Query('SELECT Slug FROM CmsTerm WHERE Id = ' + IntToStr(RefId));
    If Not Rs.Eof Then MenuItemUrl := TermLink('category', Rs['Slug']);
    Rs.Close;
  End;
End;

Function Here(U : String) : Boolean;
Begin
  Here := U = Request.ServerVariables('URL');
End;

Function MenuFallback(Cls : String) : String;
Var Rs : RecordSet; R, U : String;
Begin
  R := '<ul class="' + Cls + '"><li' + IfS(Here('/'), ' class="on"', '') + '><a href="/">Accueil</a></li>';
  Rs := Db.Query('SELECT Id, Title, Slug, PostDate FROM CmsPost WHERE PType = ''page'' AND Status = ''publish'' AND ' +
                 'ParentId = 0 ORDER BY MenuOrder, Title');
  While Not Rs.Eof Do
  Begin
    U := PostLink(Rs['Id'], 'page', Rs['Slug'], Rs['PostDate'], 0);
    R := R + '<li' + IfS(Here(U), ' class="on"', '') + '><a href="' + U + '">' + H(Rs['Title']) + '</a></li>';
    Rs.Next;
  End;
  Rs.Close;
  MenuFallback := R + '</ul>';
End;

Function MenuRender(Loc, Cls : String) : String;
Var Rs, Rc : RecordSet; R, U : String;
Begin
  If DbCount('CmsMenuItem', 'MenuLoc = ' + SqlS(Loc)) = 0 Then
  Begin
    If Loc = 'primary' Then MenuRender := MenuFallback(Cls) Else MenuRender := '';
    Exit;
  End;
  R := '<ul class="' + Cls + '">';
  Rs := Db.Query('SELECT Id, Label, Kind, RefId, Url FROM CmsMenuItem WHERE MenuLoc = ' + SqlS(Loc) +
                 ' AND ParentId = 0 ORDER BY Position');
  While Not Rs.Eof Do
  Begin
    U := MenuItemUrl(Rs['Kind'], Rs['RefId'], Rs['Url']);
    R := R + '<li' + IfS(Here(U), ' class="on"', '') + '><a href="' + H(U) + '">' + H(Rs['Label']) + '</a>';
    Rc := Db.Query('SELECT Label, Kind, RefId, Url FROM CmsMenuItem WHERE ParentId = ' + IntToStr(Rs['Id']) + ' ORDER BY Position');
    If Not Rc.Eof Then
    Begin
      R := R + '<ul class="sub">';
      While Not Rc.Eof Do
      Begin
        R := R + '<li><a href="' + H(MenuItemUrl(Rc['Kind'], Rc['RefId'], Rc['Url'])) + '">' + H(Rc['Label']) + '</a></li>';
        Rc.Next;
      End;
      R := R + '</ul>';
    End;
    Rc.Close;
    R := R + '</li>';
    Rs.Next;
  End;
  Rs.Close;
  MenuRender := R + '</ul>';
End;

Function MenuAdd(Loc, Kind : String; RefId : Integer; Lbl, Url : String; Var Err : String) : Boolean;
Var P : Integer;
Begin
  MenuAdd := False;
  Err := '';
  If (Loc <> 'primary') And (Loc <> 'footer') Then Loc := 'primary';
  If Kind = 'page' Then
  Begin
    If Lbl = '' Then Lbl := DbScalar('SELECT Title FROM CmsPost WHERE Id = ' + IntToStr(RefId));
    If DbCount('CmsPost', 'Id = ' + IntToStr(RefId) + ' AND PType = ''page''') = 0 Then Err := 'Choisissez une page.';
  End
  Else If Kind = 'cat' Then
  Begin
    If Lbl = '' Then Lbl := DbScalar('SELECT Name FROM CmsTerm WHERE Id = ' + IntToStr(RefId));
    If DbCount('CmsTerm', 'Id = ' + IntToStr(RefId) + ' AND Taxonomy = ''category''') = 0 Then Err := 'Choisissez une catégorie.';
  End
  Else If Kind = 'home' Then
  Begin
    If Lbl = '' Then Lbl := 'Accueil';
    RefId := 0;
  End
  Else If Kind = 'custom' Then
  Begin
    RefId := 0;
    If (Copy(Url, 1, 1) <> '/') And Not ValidUrl(Url) Then Err := 'Adresse invalide (/chemin ou http://...).'
    Else If Lbl = '' Then Err := 'Donnez un libellé au lien.';
  End
  Else Err := 'Sorte d''élément inconnue.';
  If Err <> '' Then Exit;
  P := StrToIntDef(DbScalar('SELECT MAX(Position) FROM CmsMenuItem WHERE MenuLoc = ' + SqlS(Loc)), 0) + 1;
  Db.Execute('INSERT INTO CmsMenuItem (MenuLoc, Label, Kind, RefId, Url, ParentId, Position) VALUES (' + SqlS(Loc) + ', ' +
             SqlS(Clip(Lbl, 80)) + ', ' + SqlS(Kind) + ', ' + IntToStr(RefId) + ', ' + SqlS(Clip(Url, 200)) + ', 0, ' +
             IntToStr(P) + ')');
  LogAct('Menu', MenuLocLabel(Loc) + ' : ' + Lbl);
  MenuAdd := True;
End;

Procedure MenuDelete(Id : Integer);
Begin
  Db.Execute('UPDATE CmsMenuItem SET ParentId = 0 WHERE ParentId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM CmsMenuItem WHERE Id = ' + IntToStr(Id));
End;

Procedure MenuMove(Id, Dir : Integer);
Var Rs : RecordSet; Loc, Cmp, Ord_ : String; P, Q, Other : Integer;
Begin
  Rs := Db.Query('SELECT MenuLoc, Position, ParentId FROM CmsMenuItem WHERE Id = ' + IntToStr(Id));
  If Rs.Eof Then
  Begin
    Rs.Close;
    Exit;
  End;
  Loc := Rs['MenuLoc']; P := Rs['Position'];
  Rs.Close;
  If Dir < 0 Then
  Begin
    Cmp := '<'; Ord_ := 'DESC';
  End
  Else
  Begin
    Cmp := '>'; Ord_ := '';
  End;
  Rs := Db.Query('SELECT Id, Position FROM CmsMenuItem WHERE MenuLoc = ' + SqlS(Loc) + ' AND Position ' + Cmp + ' ' +
                 IntToStr(P) + ' ORDER BY Position ' + Ord_ + ' LIMIT 1');
  If Not Rs.Eof Then
  Begin
    Other := Rs['Id']; Q := Rs['Position'];
    Db.Execute('UPDATE CmsMenuItem SET Position = ' + IntToStr(Q) + ' WHERE Id = ' + IntToStr(Id));
    Db.Execute('UPDATE CmsMenuItem SET Position = ' + IntToStr(P) + ' WHERE Id = ' + IntToStr(Other));
  End;
  Rs.Close;
End;

Function MenuUpdate(Id : Integer; Lbl, Url : String; ParentId : Integer; Var Err : String) : Boolean;
Begin
  MenuUpdate := False;
  Err := '';
  If Lbl = '' Then Err := 'Le libellé est obligatoire.'
  Else If ParentId = Id Then Err := 'Un élément ne peut pas être son propre parent.'
  Else If (ParentId > 0) And (DbCount('CmsMenuItem', 'Id = ' + IntToStr(ParentId) + ' AND ParentId = 0') = 0) Then
    Err := 'Le parent doit être un élément de premier niveau.';
  If Err <> '' Then Exit;
  If DbScalar('SELECT Kind FROM CmsMenuItem WHERE Id = ' + IntToStr(Id)) = 'custom' Then
  Begin
    If (Copy(Url, 1, 1) <> '/') And Not ValidUrl(Url) Then
    Begin
      Err := 'Adresse invalide (/chemin ou http://...).';
      Exit;
    End;
    Db.Execute('UPDATE CmsMenuItem SET Url = ' + SqlS(Clip(Url, 200)) + ' WHERE Id = ' + IntToStr(Id));
  End;
  { un element qui a des enfants reste au premier niveau }
  If DbCount('CmsMenuItem', 'ParentId = ' + IntToStr(Id)) > 0 Then ParentId := 0;
  Db.Execute('UPDATE CmsMenuItem SET Label = ' + SqlS(Clip(Lbl, 80)) + ', ParentId = ' + IntToStr(ParentId) +
             ' WHERE Id = ' + IntToStr(Id));
  MenuUpdate := True;
End;

End.

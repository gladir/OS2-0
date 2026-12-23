{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - articles et pages : creation, modification,
                etats (brouillon, en attente, publie, planifie, corbeille),
                noms d'adresse uniques, droits de l'auteur.
}

Unit CmsPost;

{ CmsPost (POSTS.DAT) contient les articles (PType 'post') et les pages
  (PType 'page', hierarchiques par ParentId, ordonnees par MenuOrder).
  Le contenu est dans CmsText (Kind 'P'), le resume (extrait) dans
  Excerpt. Etats :
    draft    brouillon (visible seulement dans l'administration) ;
    pending  en attente de relecture (contributeur) ;
    publish  publie ;
    future   planifie : publie automatiquement quand sa date arrive
             (PublishDue, appele par chaque page publique) ;
    trash    a la corbeille (restaurable, ou supprime pour de bon).
  Regles (selon les capacites de CmsSec) :
    - publier demande publish_posts (pages : publish_pages) ; sinon
      l'etat devient "en attente" ;
    - modifier l'article d'un autre demande edit_others_posts ; les
      pages demandent edit_pages ;
    - sans unfiltered_html, le contenu passe par Sanitize.
  L'editeur remplit les variables Ed... puis appelle PostSave. }

Interface

Uses CmsCore, CmsDb, CmsText, CmsSec, CmsFmt, CmsTaxo;

Var
  EdId, EdAuthor, EdParent, EdOrder, EdThumb, EdCmtOpen, EdSticky : Integer;
  EdType, EdTitle, EdSlug, EdContent, EdExcerpt, EdStatus, EdDate, EdMeta, EdCats, EdTags : String;

Procedure PostNew(PType : String);
Function PostLoad(Id : Integer) : Boolean;
Function PostSave(Var Err : String) : Boolean;
Function PostCanEdit(Id : Integer) : Boolean;
Function PostTrash(Id : Integer; Var Err : String) : Boolean;
Function PostRestore(Id : Integer; Var Err : String) : Boolean;
Function PostDelete(Id : Integer; Var Err : String) : Boolean;
Procedure PublishDue;
Function StatusLabel(S : String) : String;
Function UniqueSlug(Slug : String; Id : Integer; PType : String) : String;
Function AuthorName(Id : Integer) : String;
Function CountPosts(PType, Status : String) : Integer;
Function QuickDraft(Title, Content : String; Var Err : String) : Boolean;

Implementation

Procedure PostNew(PType : String);
Begin
  EdId := 0; EdType := PType; EdTitle := ''; EdSlug := ''; EdContent := ''; EdExcerpt := '';
  EdStatus := 'draft'; EdDate := ''; EdAuthor := UserId; EdParent := 0; EdOrder := 0; EdThumb := 0;
  EdCmtOpen := StrToIntDef(Opt('comments_open', '1'), 1); EdSticky := 0; EdMeta := '';
  EdCats := IntToStr(StrToIntDef(Opt('default_category', '1'), 1)); EdTags := '';
  If PType = 'page' Then
  Begin
    EdCmtOpen := 0; EdCats := '';
  End;
End;

Function PostLoad(Id : Integer) : Boolean;
Var Rs : RecordSet;
Begin
  PostLoad := False;
  Rs := Db.Query('SELECT * FROM CmsPost WHERE Id = ' + IntToStr(Id));
  If Not Rs.Eof Then
  Begin
    EdId := Id; EdType := Rs['PType']; EdTitle := Rs['Title']; EdSlug := Rs['Slug']; EdExcerpt := Rs['Excerpt'];
    EdStatus := Rs['Status']; EdDate := Rs['PostDate']; EdAuthor := Rs['AuthorId']; EdParent := Rs['ParentId'];
    EdOrder := Rs['MenuOrder']; EdThumb := Rs['ThumbId']; EdCmtOpen := Rs['CmtOpen']; EdSticky := Rs['Sticky'];
    EdMeta := Rs['MetaDesc'];
    PostLoad := True;
  End;
  Rs.Close;
  If EdId = Id Then
  Begin
    EdContent := TextGet('P', Id);
    EdCats := PostTermIds(Id, 'category');
    EdTags := PostTermNames(Id, 'tag');
  End;
End;

Function PostCanEdit(Id : Integer) : Boolean;
Var Rs : RecordSet;
Begin
  PostCanEdit := False;
  If Not LoggedIn Then Exit;
  Rs := Db.Query('SELECT PType, AuthorId, Status FROM CmsPost WHERE Id = ' + IntToStr(Id));
  If Not Rs.Eof Then
  Begin
    If Rs['PType'] = 'page' Then PostCanEdit := Can('edit_pages')
    Else If Rs['AuthorId'] = UserId Then
      { un contributeur ne modifie plus un article publie }
      PostCanEdit := Can('edit_posts') And ((Rs['Status'] <> 'publish') Or Can('publish_posts'))
    Else PostCanEdit := Can('edit_others_posts');
  End;
  Rs.Close;
End;

Function UniqueSlug(Slug : String; Id : Integer; PType : String) : String;
Var S : String; N : Integer;
Begin
  If Slug = '' Then Slug := 'sans-titre';
  { mots reserves des adresses lisibles }
  If (Slug = 'categorie') Or (Slug = 'etiquette') Or (Slug = 'auteur') Or (Slug = 'recherche') Or (Slug = 'flux') Or
     (Slug = 'page') Or (Slug = 'admin') Or (Slug = 'uploads') Or (Slug = 'themes') Or (Slug = 'plugins') Or
     (Slug = 'shared') Then Slug := Slug + '-2';
  S := Slug; N := 1;
  While DbCount('CmsPost', 'Slug = ' + SqlS(S) + ' AND Id <> ' + IntToStr(Id) + ' AND Status <> ''trash''') > 0 Do
  Begin
    N := N + 1;
    S := Slug + '-' + IntToStr(N);
  End;
  UniqueSlug := S;
End;

Function PostSave(Var Err : String) : Boolean;
Var IsNew : Boolean; K, T : Integer; Tg, TagIds, OldStatus : String;
Begin
  PostSave := False;
  Err := '';
  IsNew := EdId = 0;
  If (EdType <> 'post') And (EdType <> 'page') Then EdType := 'post';
  If (EdType = 'page') And Not Can('edit_pages') Then Err := 'Votre rôle ne permet pas de modifier les pages.'
  Else If Not Can('edit_posts') Then Err := 'Votre rôle ne permet pas d''écrire des articles.'
  Else If (Not IsNew) And Not PostCanEdit(EdId) Then Err := 'Vous ne pouvez pas modifier cet élément.'
  Else If Length(EdTitle) > 200 Then Err := 'Le titre est trop long (200 caractères au plus).'
  Else If (EdTitle = '') And (EdContent = '') Then Err := 'Écrivez au moins un titre ou un contenu.';
  If Err <> '' Then Exit;
  OldStatus := '';
  If Not IsNew Then OldStatus := DbScalar('SELECT Status FROM CmsPost WHERE Id = ' + IntToStr(EdId));
  { auteur : seul un editeur peut attribuer l'article a un autre }
  If (EdAuthor <= 0) Or Not Can('edit_others_posts') Then
  Begin
    If IsNew Then EdAuthor := UserId
    Else EdAuthor := StrToIntDef(DbScalar('SELECT AuthorId FROM CmsPost WHERE Id = ' + IntToStr(EdId)), UserId);
  End;
  { etat permis }
  If (EdStatus <> 'draft') And (EdStatus <> 'pending') And (EdStatus <> 'publish') And (EdStatus <> 'future') Then
    EdStatus := 'draft';
  If (EdStatus = 'publish') Or (EdStatus = 'future') Then
    If ((EdType = 'post') And Not Can('publish_posts')) Or ((EdType = 'page') And Not Can('publish_pages') And
       Not Can('manage_options')) Then EdStatus := 'pending';
  { date : vide -> maintenant ; future -> planifie }
  If EdDate <> '' Then
  Begin
    EdDate := NormIso(EdDate);
    If EdDate = '' Then
    Begin
      Err := 'Date de publication invalide (AAAA-MM-JJ HH:MM).';
      Exit;
    End;
  End;
  If EdDate = '' Then EdDate := NowIso;
  If (EdStatus = 'publish') And (EdDate > NowIso) Then EdStatus := 'future';
  If (EdStatus = 'future') And (EdDate <= NowIso) Then EdStatus := 'publish';
  If Not Can('unfiltered_html') Then
  Begin
    EdContent := Sanitize(EdContent);
    EdExcerpt := StripTags(EdExcerpt);
  End;
  If EdTitle = '' Then EdTitle := Words(EdContent, 8);
  If EdSlug = '' Then EdSlug := Slugify(EdTitle) Else EdSlug := Slugify(EdSlug);
  EdSlug := UniqueSlug(EdSlug, EdId, EdType);
  If EdType = 'page' Then EdSticky := 0 Else EdParent := 0;
  If EdParent = EdId Then EdParent := 0;
  If IsNew Then
  Begin
    Db.Execute('INSERT INTO CmsPost (PType, Title, Slug, Status, AuthorId, ParentId, MenuOrder, PostDate, Modified, ' +
               'Excerpt, ThumbId, CmtOpen, CmtCount, Views, Sticky, MetaDesc) VALUES (' + SqlS(EdType) + ', ' +
               SqlS(EdTitle) + ', ' + SqlS(EdSlug) + ', ' + SqlS(EdStatus) + ', ' + IntToStr(EdAuthor) + ', ' +
               IntToStr(EdParent) + ', ' + IntToStr(EdOrder) + ', ' + SqlS(EdDate) + ', ' + SqlS(NowIso) + ', ' +
               SqlS(Clip(EdExcerpt, 250)) + ', ' + IntToStr(EdThumb) + ', ' + IntToStr(EdCmtOpen) + ', 0, 0, ' +
               IntToStr(EdSticky) + ', ' + SqlS(Clip(EdMeta, 160)) + ')');
    EdId := DbLastId;
  End
  Else
    Db.Execute('UPDATE CmsPost SET PType = ' + SqlS(EdType) + ', Title = ' + SqlS(EdTitle) + ', Slug = ' + SqlS(EdSlug) +
               ', Status = ' + SqlS(EdStatus) + ', AuthorId = ' + IntToStr(EdAuthor) + ', ParentId = ' +
               IntToStr(EdParent) + ', MenuOrder = ' + IntToStr(EdOrder) + ', PostDate = ' + SqlS(EdDate) +
               ', Modified = ' + SqlS(NowIso) + ', Excerpt = ' + SqlS(Clip(EdExcerpt, 250)) + ', ThumbId = ' +
               IntToStr(EdThumb) + ', CmtOpen = ' + IntToStr(EdCmtOpen) + ', Sticky = ' + IntToStr(EdSticky) +
               ', MetaDesc = ' + SqlS(Clip(EdMeta, 160)) + ' WHERE Id = ' + IntToStr(EdId));
  { revision : le contenu precedent est garde (Kind 'R') }
  If Not IsNew Then TextSet('R', EdId, TextGet('P', EdId));
  TextSet('P', EdId, EdContent);
  If EdType = 'post' Then
  Begin
    If IdList(EdCats) = '' Then EdCats := IntToStr(StrToIntDef(Opt('default_category', '1'), 1));
    SetPostTerms(EdId, 'category', EdCats);
    TagIds := '';
    K := 1;
    While Field(EdTags, ',', K) <> '' Do
    Begin
      Tg := Trim(Field(EdTags, ',', K));
      If Tg <> '' Then
      Begin
        T := TagEnsure(Clip(Tg, 80));
        If T > 0 Then TagIds := TagIds + IntToStr(T) + ',';
      End;
      K := K + 1;
    End;
    SetPostTerms(EdId, 'tag', TagIds);
  End;
  TermRecount;
  If IsNew Then LogAct(IfS(EdType = 'page', 'Page créée', 'Article créé'), Clip(EdTitle, 80) + ' (' + StatusLabel(EdStatus) + ')')
  Else If (OldStatus <> EdStatus) And (EdStatus = 'publish') Then LogAct('Publication', Clip(EdTitle, 80))
  Else LogAct(IfS(EdType = 'page', 'Page modifiée', 'Article modifié'), Clip(EdTitle, 80) + ' (' + StatusLabel(EdStatus) + ')');
  PostSave := True;
End;

Function QuickDraft(Title, Content : String; Var Err : String) : Boolean;
Begin
  PostNew('post');
  EdTitle := Title; EdContent := Content; EdStatus := 'draft';
  QuickDraft := PostSave(Err);
End;

Function PostTrash(Id : Integer; Var Err : String) : Boolean;
Var T : String;
Begin
  PostTrash := False;
  Err := '';
  If Not PostCanEdit(Id) Then
  Begin
    Err := 'Vous ne pouvez pas mettre cet élément à la corbeille.';
    Exit;
  End;
  T := DbScalar('SELECT Title FROM CmsPost WHERE Id = ' + IntToStr(Id));
  { restaure plus tard en brouillon }
  Db.Execute('UPDATE CmsPost SET Status = ''trash'', Modified = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(Id));
  TermRecount;
  LogAct('Corbeille', Clip(T, 80));
  PostTrash := True;
End;

Function PostRestore(Id : Integer; Var Err : String) : Boolean;
Begin
  PostRestore := False;
  Err := '';
  If Not PostCanEdit(Id) Then
  Begin
    Err := 'Vous ne pouvez pas restaurer cet élément.';
    Exit;
  End;
  Db.Execute('UPDATE CmsPost SET Status = ''draft'', Modified = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(Id));
  LogAct('Restauration', DbScalar('SELECT Title FROM CmsPost WHERE Id = ' + IntToStr(Id)));
  PostRestore := True;
End;

Function PostDelete(Id : Integer; Var Err : String) : Boolean;
Var Rs : RecordSet; T : String;
Begin
  PostDelete := False;
  Err := '';
  If Not PostCanEdit(Id) Then
  Begin
    Err := 'Vous ne pouvez pas supprimer cet élément.';
    Exit;
  End;
  If DbScalar('SELECT Status FROM CmsPost WHERE Id = ' + IntToStr(Id)) <> 'trash' Then
  Begin
    Err := 'Mettez d''abord l''élément à la corbeille.';
    Exit;
  End;
  T := DbScalar('SELECT Title FROM CmsPost WHERE Id = ' + IntToStr(Id));
  Rs := Db.Query('SELECT Id FROM CmsComment WHERE PostId = ' + IntToStr(Id));
  While Not Rs.Eof Do
  Begin
    TextDel('C', Rs['Id']);
    Rs.Next;
  End;
  Rs.Close;
  Db.Execute('DELETE FROM CmsComment WHERE PostId = ' + IntToStr(Id));
  TextDel('P', Id);
  TextDel('R', Id);
  PostTermsDelete(Id);
  Db.Execute('UPDATE CmsPost SET ParentId = 0 WHERE ParentId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM CmsMenuItem WHERE Kind = ''page'' AND RefId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM CmsPost WHERE Id = ' + IntToStr(Id));
  TermRecount;
  LogAct('Suppression définitive', Clip(T, 80));
  PostDelete := True;
End;

Procedure PublishDue;
Var Rs : RecordSet; N : Integer;
Begin
  N := 0;
  Rs := Db.Query('SELECT Id, Title FROM CmsPost WHERE Status = ''future'' AND PostDate <= ' + SqlS(NowIso));
  While Not Rs.Eof Do
  Begin
    Db.Execute('UPDATE CmsPost SET Status = ''publish'' WHERE Id = ' + IntToStr(Rs['Id']));
    LogAct('Publication planifiée', Clip(Rs['Title'], 80));
    N := N + 1;
    Rs.Next;
  End;
  Rs.Close;
  If N > 0 Then TermRecount;
End;

Function StatusLabel(S : String) : String;
Begin
  If S = 'publish' Then StatusLabel := 'Publié'
  Else If S = 'draft' Then StatusLabel := 'Brouillon'
  Else If S = 'pending' Then StatusLabel := 'En attente'
  Else If S = 'future' Then StatusLabel := 'Planifié'
  Else If S = 'trash' Then StatusLabel := 'Corbeille'
  Else StatusLabel := S;
End;

Function AuthorName(Id : Integer) : String;
Var S : String;
Begin
  S := DbScalar('SELECT DisplayName FROM CmsUser WHERE Id = ' + IntToStr(Id));
  If S = '' Then S := DbScalar('SELECT Login FROM CmsUser WHERE Id = ' + IntToStr(Id));
  AuthorName := S;
End;

Function CountPosts(PType, Status : String) : Integer;
Begin
  If Status = '' Then CountPosts := DbCount('CmsPost', 'PType = ' + SqlS(PType) + ' AND Status <> ''trash''')
  Else CountPosts := DbCount('CmsPost', 'PType = ' + SqlS(PType) + ' AND Status = ' + SqlS(Status));
End;

End.

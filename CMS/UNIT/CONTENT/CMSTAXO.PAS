{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - taxonomies : categories (hierarchiques) et
                etiquettes des articles.
}

Unit CmsTaxo;

{ CmsTerm (TERMS.DAT) : Taxonomy ('category' ou 'tag'), Name, Slug (nom
  dans l'adresse, unique dans sa taxonomie), ParentId (categories),
  Description, PostCount (articles publies, recompte par TermRecount).
  CmsRel (TERMREL.DAT) : lien PostId -> TermId.
  La categorie numero 1, "Non classe", ne peut pas etre supprimee : un
  article sans categorie y est range (comme dans les CMS habituels). }

Interface

Uses CmsCore, CmsDb, CmsSeo;

Const
  DefaultCat = 1;

Function TermSave(Var Id : Integer; Tax, Name, Slug, Descr : String; ParentId : Integer; Var Err : String) : Boolean;
Function TermDelete(Id : Integer; Var Err : String) : Boolean;
Function TermIdBySlug(Tax, Slug : String) : Integer;
Function TermName(Id : Integer) : String;
{ etiquette par son nom (creee si besoin) }
Function TagEnsure(Name : String) : Integer;
{ numeros des termes de l'article : '3,7' }
Function PostTermIds(PostId : Integer; Tax : String) : String;
{ noms separes par des virgules (etiquettes dans l'editeur) }
Function PostTermNames(PostId : Integer; Tax : String) : String;
Procedure SetPostTerms(PostId : Integer; Tax, Ids : String);
{ liens HTML : <a href="/categorie/x/">X</a>, ... }
Function PostTermLinks(PostId : Integer; Tax : String) : String;
{ numeros des articles d'un terme : '4,9,12' ('' : aucun) }
Function TermPostIds(TermId : Integer) : String;
Procedure TermRecount;
Procedure PostTermsDelete(PostId : Integer);

Implementation

Function UniqueTermSlug(Tax, Slug : String; Id : Integer) : String;
Var S : String; N : Integer;
Begin
  If Slug = '' Then Slug := 'terme';
  S := Slug; N := 1;
  While DbCount('CmsTerm', 'Taxonomy = ' + SqlS(Tax) + ' AND Slug = ' + SqlS(S) + ' AND Id <> ' + IntToStr(Id)) > 0 Do
  Begin
    N := N + 1;
    S := Slug + '-' + IntToStr(N);
  End;
  UniqueTermSlug := S;
End;

Function TermSave(Var Id : Integer; Tax, Name, Slug, Descr : String; ParentId : Integer; Var Err : String) : Boolean;
Begin
  TermSave := False;
  Err := '';
  Name := Trim(Name);
  If (Tax <> 'category') And (Tax <> 'tag') Then Err := 'Taxonomie inconnue.'
  Else If Name = '' Then Err := 'Le nom est obligatoire.'
  Else If Length(Name) > 80 Then Err := 'Le nom est trop long (80 caractères au plus).'
  Else If (ParentId > 0) And (ParentId = Id) Then Err := 'Une catégorie ne peut pas être sa propre parente.';
  If Err <> '' Then Exit;
  If Tax = 'tag' Then ParentId := 0;
  If Slug = '' Then Slug := Slugify(Name) Else Slug := Slugify(Slug);
  Slug := UniqueTermSlug(Tax, Slug, Id);
  If Id > 0 Then
    Db.Execute('UPDATE CmsTerm SET Name = ' + SqlS(Name) + ', Slug = ' + SqlS(Slug) + ', Description = ' +
               SqlS(Clip(Descr, 250)) + ', ParentId = ' + IntToStr(ParentId) + ' WHERE Id = ' + IntToStr(Id))
  Else
  Begin
    Db.Execute('INSERT INTO CmsTerm (Taxonomy, Name, Slug, ParentId, Description, PostCount) VALUES (' + SqlS(Tax) + ', ' +
               SqlS(Name) + ', ' + SqlS(Slug) + ', ' + IntToStr(ParentId) + ', ' + SqlS(Clip(Descr, 250)) + ', 0)');
    Id := DbLastId;
  End;
  TermSave := True;
End;

Function TermDelete(Id : Integer; Var Err : String) : Boolean;
Var Rs : RecordSet; Tax : String; P : Integer;
Begin
  TermDelete := False;
  Err := '';
  If Id = DefaultCat Then
  Begin
    Err := 'La catégorie par défaut ne peut pas être supprimée.';
    Exit;
  End;
  Tax := DbScalar('SELECT Taxonomy FROM CmsTerm WHERE Id = ' + IntToStr(Id));
  If Tax = '' Then
  Begin
    Err := 'Terme introuvable.';
    Exit;
  End;
  { les articles qui n'auraient plus de categorie vont dans "Non classe" }
  If Tax = 'category' Then
  Begin
    Rs := Db.Query('SELECT PostId FROM CmsRel WHERE TermId = ' + IntToStr(Id));
    While Not Rs.Eof Do
    Begin
      P := Rs['PostId'];
      If DbCount('CmsRel', 'PostId = ' + IntToStr(P) + ' AND TermId <> ' + IntToStr(Id)) = 0 Then
        Db.Execute('INSERT INTO CmsRel (PostId, TermId) VALUES (' + IntToStr(P) + ', ' + IntToStr(DefaultCat) + ')');
      Rs.Next;
    End;
    Rs.Close;
    Db.Execute('UPDATE CmsTerm SET ParentId = 0 WHERE ParentId = ' + IntToStr(Id));
  End;
  Db.Execute('DELETE FROM CmsRel WHERE TermId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM CmsTerm WHERE Id = ' + IntToStr(Id));
  TermRecount;
  TermDelete := True;
End;

Function TermIdBySlug(Tax, Slug : String) : Integer;
Begin
  TermIdBySlug := StrToIntDef(DbScalar('SELECT Id FROM CmsTerm WHERE Taxonomy = ' + SqlS(Tax) + ' AND Slug = ' + SqlS(Slug)), 0);
End;

Function TermName(Id : Integer) : String;
Begin
  TermName := DbScalar('SELECT Name FROM CmsTerm WHERE Id = ' + IntToStr(Id));
End;

Function TagEnsure(Name : String) : Integer;
Var Id : Integer; Err : String;
Begin
  Name := Trim(Name);
  Id := StrToIntDef(DbScalar('SELECT Id FROM CmsTerm WHERE Taxonomy = ''tag'' AND Name = ' + SqlS(Name)), 0);
  If Id = 0 Then
    If Not TermSave(Id, 'tag', Name, '', '', 0, Err) Then Id := 0;
  TagEnsure := Id;
End;

Function PostTermIds(PostId : Integer; Tax : String) : String;
Var Rs : RecordSet; R : String;
Begin
  R := '';
  Rs := Db.Query('SELECT TermId FROM CmsRel WHERE PostId = ' + IntToStr(PostId));
  While Not Rs.Eof Do
  Begin
    If DbScalar('SELECT Taxonomy FROM CmsTerm WHERE Id = ' + IntToStr(Rs['TermId'])) = Tax Then
    Begin
      If R <> '' Then R := R + ',';
      R := R + IntToStr(Rs['TermId']);
    End;
    Rs.Next;
  End;
  Rs.Close;
  PostTermIds := R;
End;

Function PostTermNames(PostId : Integer; Tax : String) : String;
Var Ids, R : String; K : Integer;
Begin
  Ids := PostTermIds(PostId, Tax);
  R := '';
  K := 1;
  While Field(Ids, ',', K) <> '' Do
  Begin
    If R <> '' Then R := R + ', ';
    R := R + TermName(StrToIntDef(Field(Ids, ',', K), 0));
    K := K + 1;
  End;
  PostTermNames := R;
End;

Procedure SetPostTerms(PostId : Integer; Tax, Ids : String);
Var Old : String; K, T : Integer;
Begin
  Old := PostTermIds(PostId, Tax);
  K := 1;
  While Field(Old, ',', K) <> '' Do
  Begin
    Db.Execute('DELETE FROM CmsRel WHERE PostId = ' + IntToStr(PostId) + ' AND TermId = ' + Field(Old, ',', K));
    K := K + 1;
  End;
  Ids := IdList(Ids);
  K := 1;
  While Field(Ids, ',', K) <> '' Do
  Begin
    T := StrToIntDef(Field(Ids, ',', K), 0);
    If (T > 0) And (DbScalar('SELECT Taxonomy FROM CmsTerm WHERE Id = ' + IntToStr(T)) = Tax) Then
      If DbCount('CmsRel', 'PostId = ' + IntToStr(PostId) + ' AND TermId = ' + IntToStr(T)) = 0 Then
        Db.Execute('INSERT INTO CmsRel (PostId, TermId) VALUES (' + IntToStr(PostId) + ', ' + IntToStr(T) + ')');
    K := K + 1;
  End;
End;

Function PostTermLinks(PostId : Integer; Tax : String) : String;
Var Ids, R : String; K : Integer; Rs : RecordSet;
Begin
  Ids := PostTermIds(PostId, Tax);
  R := '';
  K := 1;
  While Field(Ids, ',', K) <> '' Do
  Begin
    Rs := Db.Query('SELECT Name, Slug FROM CmsTerm WHERE Id = ' + Field(Ids, ',', K));
    If Not Rs.Eof Then
    Begin
      If R <> '' Then R := R + ', ';
      R := R + '<a href="' + TermLink(Tax, Rs['Slug']) + '" rel="tag">' + H(Rs['Name']) + '</a>';
    End;
    Rs.Close;
    K := K + 1;
  End;
  PostTermLinks := R;
End;

Function TermPostIds(TermId : Integer) : String;
Var Rs : RecordSet; R : String;
Begin
  R := '';
  Rs := Db.Query('SELECT PostId FROM CmsRel WHERE TermId = ' + IntToStr(TermId));
  While Not Rs.Eof Do
  Begin
    If R <> '' Then R := R + ',';
    R := R + IntToStr(Rs['PostId']);
    Rs.Next;
  End;
  Rs.Close;
  TermPostIds := R;
End;

Procedure TermRecount;
Var Rs : RecordSet; Ids : String; N : Integer;
Begin
  Rs := Db.Query('SELECT Id FROM CmsTerm');
  While Not Rs.Eof Do
  Begin
    Ids := TermPostIds(Rs['Id']);
    If Ids = '' Then N := 0
    Else N := DbCount('CmsPost', 'Id IN (' + Ids + ') AND Status = ''publish''');
    Db.Execute('UPDATE CmsTerm SET PostCount = ' + IntToStr(N) + ' WHERE Id = ' + IntToStr(Rs['Id']));
    Rs.Next;
  End;
  Rs.Close;
End;

Procedure PostTermsDelete(PostId : Integer);
Begin
  Db.Execute('DELETE FROM CmsRel WHERE PostId = ' + IntToStr(PostId));
End;

End.

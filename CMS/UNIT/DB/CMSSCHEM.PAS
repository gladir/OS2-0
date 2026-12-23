{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - schema de la base Btrieve : tables, index,
                reglages par defaut et contenu de depart.
}

Unit CmsSchem;

{ Base Btrieve 5.x du dossier DB (un fichier .DAT par table, dictionnaire
  FILE.DDF, FIELD.DDF et INDEX.DDF tenus par le Serveur Web) :
    CmsOption    OPTIONS.DAT   reglages (OKey, OValue)
    CmsUser      USERS.DAT     utilisateurs et roles
    CmsPost      POSTS.DAT     articles et pages
    CmsText      TEXTS.DAT     textes longs par tranches de 240 caracteres
    CmsTerm      TERMS.DAT     categories et etiquettes
    CmsRel       TERMREL.DAT   liens article <-> categorie/etiquette
    CmsComment   COMMENTS.DAT  commentaires
    CmsMedia     MEDIA.DAT     mediatheque
    CmsMenuItem  MENUITEM.DAT  elements des menus
    CmsWidget    WIDGETS.DAT   widgets
    CmsPlugin    PLUGINS.DAT   extensions
    CmsActivity  ACTIVITY.DAT  journal d'activite
  SchemaInstall est idempotent (CREATE TABLE IF NOT EXISTS, index notes
  dans CmsOption sous "ix.<nom>") : il sert aussi de mise a jour.
  SchemaSeed ecrit le contenu de depart une seule fois (option "seeded") :
  la categorie "Non classe" (numero 1), l'article "Bonjour tout le monde",
  la page "A propos", un commentaire d'exemple, le menu, les widgets et
  le registre des extensions. Aucun compte n'est livre : l'administrateur
  est cree a l'installation (SchemaAdmin) avec le mot de passe choisi. }

Interface

Uses CmsCore, CmsDb, CmsText, CmsSec, CmsPlug;

Const
  SchemaVersion = '1';

Procedure SchemaInstall(Var Log : String);
Procedure SchemaSeed(Title, Tagline : String; Var Log : String);
Function SchemaAdmin(Login, Email, Pass : String; Var Log : String) : Boolean;

Implementation

Procedure T(Var Log : String; Sql, What : String);
Begin
  Db.Execute(Sql);
  Log := Log + What + #10;
End;

Procedure Ix(Var Log : String; Name, Table, Col : String);
Begin
  If DbCount('CmsOption', 'OKey = ' + SqlS('ix.' + Name)) = 0 Then
  Begin
    Db.Execute('CREATE INDEX ' + Name + ' ON ' + Table + ' (' + Col + ')');
    Db.Execute('INSERT INTO CmsOption (OKey, OValue) VALUES (' + SqlS('ix.' + Name) + ', ' + SqlS(NowIso) + ')');
    Log := Log + 'Index ' + Name + ' (' + Table + '.' + Col + ')' + #10;
  End;
End;

Procedure Def(Key, Value : String);
Begin
  If DbCount('CmsOption', 'OKey = ' + SqlS(Key)) = 0 Then
    Db.Execute('INSERT INTO CmsOption (OKey, OValue) VALUES (' + SqlS(Key) + ', ' + SqlS(Value) + ')');
End;

Procedure SchemaInstall(Var Log : String);
Begin
  If MakeDir(DbFolder) Then ;
  T(Log, 'CREATE TABLE IF NOT EXISTS CmsOption (Id IDENTITY PRIMARY KEY, OKey VARCHAR(40) UNIQUE, OValue VARCHAR(250)) ' +
         'USING ''OPTIONS.DAT''', 'Table CmsOption (réglages)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CmsUser (Id IDENTITY PRIMARY KEY, Login VARCHAR(30) UNIQUE, DisplayName VARCHAR(60), ' +
         'Email VARCHAR(80), Role VARCHAR(10), Salt VARCHAR(40), PassHash VARCHAR(64), Active INTEGER, FailCount INTEGER, ' +
         'LockedUntil CHAR(19), LastLogin CHAR(19), Created CHAR(19), Bio VARCHAR(250), Url VARCHAR(120)) ' +
         'USING ''USERS.DAT''', 'Table CmsUser (utilisateurs)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CmsPost (Id IDENTITY PRIMARY KEY, PType VARCHAR(8), Title VARCHAR(200), ' +
         'Slug VARCHAR(80), Status VARCHAR(8), AuthorId INTEGER, ParentId INTEGER, MenuOrder INTEGER, PostDate CHAR(19), ' +
         'Modified CHAR(19), Excerpt VARCHAR(250), ThumbId INTEGER, CmtOpen INTEGER, CmtCount INTEGER, Views INTEGER, ' +
         'Sticky INTEGER, MetaDesc VARCHAR(160)) USING ''POSTS.DAT''', 'Table CmsPost (articles et pages)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CmsText (Id IDENTITY PRIMARY KEY, Kind CHAR(1), OwnerId INTEGER, Seq INTEGER, ' +
         'Chunk VARCHAR(240)) USING ''TEXTS.DAT''', 'Table CmsText (textes longs)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CmsTerm (Id IDENTITY PRIMARY KEY, Taxonomy VARCHAR(10), Name VARCHAR(80), ' +
         'Slug VARCHAR(80), ParentId INTEGER, Description VARCHAR(250), PostCount INTEGER) USING ''TERMS.DAT''',
         'Table CmsTerm (catégories et étiquettes)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CmsRel (Id IDENTITY PRIMARY KEY, PostId INTEGER, TermId INTEGER) ' +
         'USING ''TERMREL.DAT''', 'Table CmsRel (classement des articles)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CmsComment (Id IDENTITY PRIMARY KEY, PostId INTEGER, ParentId INTEGER, ' +
         'Author VARCHAR(60), Email VARCHAR(80), Url VARCHAR(120), Ip VARCHAR(40), CDate CHAR(19), Status VARCHAR(10), ' +
         'UserId INTEGER) USING ''COMMENTS.DAT''', 'Table CmsComment (commentaires)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CmsMedia (Id IDENTITY PRIMARY KEY, FileName VARCHAR(20), OrigName VARCHAR(60), ' +
         'Title VARCHAR(120), Mime VARCHAR(40), Size INTEGER, AltText VARCHAR(120), Caption VARCHAR(250), ' +
         'AuthorId INTEGER, Uploaded CHAR(19)) USING ''MEDIA.DAT''', 'Table CmsMedia (médiathèque)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CmsMenuItem (Id IDENTITY PRIMARY KEY, MenuLoc VARCHAR(10), Label VARCHAR(80), ' +
         'Kind VARCHAR(8), RefId INTEGER, Url VARCHAR(200), ParentId INTEGER, Position INTEGER) USING ''MENUITEM.DAT''',
         'Table CmsMenuItem (menus)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CmsWidget (Id IDENTITY PRIMARY KEY, Area VARCHAR(10), Kind VARCHAR(12), ' +
         'Title VARCHAR(80), Setting VARCHAR(20), Position INTEGER, Active INTEGER) USING ''WIDGETS.DAT''',
         'Table CmsWidget (widgets)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CmsPlugin (Id IDENTITY PRIMARY KEY, Name VARCHAR(20) UNIQUE, Title VARCHAR(60), ' +
         'Description VARCHAR(250), Version VARCHAR(10), Author VARCHAR(60), Kind VARCHAR(8), Active INTEGER) ' +
         'USING ''PLUGINS.DAT''', 'Table CmsPlugin (extensions)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CmsActivity (Id IDENTITY PRIMARY KEY, At CHAR(19), UserId INTEGER, ' +
         'Action VARCHAR(30), Detail VARCHAR(200), Ip VARCHAR(40)) USING ''ACTIVITY.DAT''', 'Table CmsActivity (journal)');
  Ix(Log, 'IxTextOwner', 'CmsText', 'OwnerId');
  Ix(Log, 'IxPostSlug', 'CmsPost', 'Slug');
  Ix(Log, 'IxPostDate', 'CmsPost', 'PostDate');
  Ix(Log, 'IxRelPost', 'CmsRel', 'PostId');
  Ix(Log, 'IxRelTerm', 'CmsRel', 'TermId');
  Ix(Log, 'IxCmtPost', 'CmsComment', 'PostId');
  Ix(Log, 'IxTermSlug', 'CmsTerm', 'Slug');
  { reglages par defaut }
  Def('blogname', 'Mon site OS2-Zero');
  Def('blogdescription', 'Un site propulsé par OS2-Zero');
  Def('admin_email', '');
  Def('posts_per_page', '5');
  Def('date_format', 'long');
  Def('show_on_front', 'posts');
  Def('page_on_front', '0');
  Def('rss_count', '10');
  Def('rss_full', '0');
  Def('comments_open', '1');
  Def('comment_moderation', '0');
  Def('comment_previous', '1');
  Def('require_name_email', '1');
  Def('permalink', 'date');
  Def('theme', 'AURORE');
  Def('default_category', '1');
  Def('default_role', 'abonne');
  Def('users_can_register', '0');
  Def('upload_max_kb', '1024');
  Def('blog_public', '1');
  Def('schema.version', SchemaVersion);
  PluginsScan(Log);
  Log := Log + 'Réglages par défaut et registre des extensions' + #10;
End;

Procedure Wg(Area, Kind, Title : String; P : Integer);
Begin
  Db.Execute('INSERT INTO CmsWidget (Area, Kind, Title, Setting, Position, Active) VALUES (' + SqlS(Area) + ', ' + SqlS(Kind) +
             ', ' + SqlS(Title) + ', ''5'', ' + IntToStr(P) + ', 1)');
End;

Procedure SchemaSeed(Title, Tagline : String; Var Log : String);
Var Now_, Body : String; PostId, PageId, CmtId : Integer;
Begin
  If Opt('seeded', '') <> '' Then
  Begin
    If Title <> '' Then SetOpt('blogname', Title);
    If Tagline <> '' Then SetOpt('blogdescription', Tagline);
    Exit;
  End;
  If Title <> '' Then SetOpt('blogname', Title);
  If Tagline <> '' Then SetOpt('blogdescription', Tagline);
  Now_ := NowIso;
  { categorie 1 : "Non classe" }
  If DbCount('CmsTerm', '') = 0 Then
    Db.Execute('INSERT INTO CmsTerm (Taxonomy, Name, Slug, ParentId, Description, PostCount) VALUES (''category'', ' +
               '''Non classé'', ''non-classe'', 0, ''Catégorie par défaut des articles.'', 1)');
  Db.Execute('INSERT INTO CmsTerm (Taxonomy, Name, Slug, ParentId, Description, PostCount) VALUES (''tag'', ' +
             '''bienvenue'', ''bienvenue'', 0, '''', 1)');
  { article de bienvenue }
  Db.Execute('INSERT INTO CmsPost (PType, Title, Slug, Status, AuthorId, ParentId, MenuOrder, PostDate, Modified, Excerpt, ' +
             'ThumbId, CmtOpen, CmtCount, Views, Sticky, MetaDesc) VALUES (''post'', ''Bonjour tout le monde !'', ' +
             '''bonjour-tout-le-monde'', ''publish'', 1, 0, 0, ' + SqlS(Now_) + ', ' + SqlS(Now_) + ', '''', 0, 1, 1, 0, 0, ' +
             '''Premier article du site.'')');
  PostId := DbLastId;
  Body := 'Bienvenue sur votre nouveau site propulsé par CMS OS2-Zero ! Ceci est votre premier article. ' +
          'Modifiez-le ou supprimez-le, puis commencez à écrire.' + #10 + #10 +
          'Le site est fait de pages PSP (Pascal Server Pages) servies par le Serveur Web d''OS2-Zero ; ' +
          'le contenu est rangé dans une base Btrieve.' + #10 + #10 + '<!--suite-->' + #10 + #10 +
          '<h2>Pour commencer</h2>' + #10 + '<ul><li>Écrivez un article : Administration, Articles, Ajouter.</li>' +
          '<li>Choisissez un thème : Apparence, Thèmes.</li><li>Réglez le titre et le slogan : Réglages, Général.</li></ul>' + #10 +
          '<h2>Et ensuite</h2>' + #10 + 'Activez quelques extensions, composez le menu et les widgets de la barre latérale. ' +
          'Bonne écriture !';
  TextSet('P', PostId, Body);
  Db.Execute('INSERT INTO CmsRel (PostId, TermId) VALUES (' + IntToStr(PostId) + ', 1)');
  Db.Execute('INSERT INTO CmsRel (PostId, TermId) VALUES (' + IntToStr(PostId) + ', 2)');
  { page "A propos" }
  Db.Execute('INSERT INTO CmsPost (PType, Title, Slug, Status, AuthorId, ParentId, MenuOrder, PostDate, Modified, Excerpt, ' +
             'ThumbId, CmtOpen, CmtCount, Views, Sticky, MetaDesc) VALUES (''page'', ''À propos'', ''a-propos'', ''publish'', ' +
             '1, 0, 1, ' + SqlS(Now_) + ', ' + SqlS(Now_) + ', '''', 0, 0, 0, 0, 0, ''Qui sommes-nous ?'')');
  PageId := DbLastId;
  TextSet('P', PageId, 'Ceci est une page d''exemple. Contrairement aux articles, une page ne figure pas dans la liste ' +
          'chronologique du site : elle convient à une présentation, à des coordonnées ou à des mentions légales.' + #10 + #10 +
          'Une page peut avoir des sous-pages (page parente) ; elle s''affiche dans le menu du site.' + #10 + #10 +
          '© [annee] - ' + Opt('blogname', CmsName));
  { commentaire d'exemple }
  Db.Execute('INSERT INTO CmsComment (PostId, ParentId, Author, Email, Url, Ip, CDate, Status, UserId) VALUES (' +
             IntToStr(PostId) + ', 0, ''Un commentateur OS2-Zero'', ''commentateur@exemple.org'', ' +
             '''http://www.gladir.com/os2-0'', ''127.0.0.1'', ' + SqlS(Now_) + ', ''approved'', 0)');
  CmtId := DbLastId;
  TextSet('C', CmtId, 'Bonjour, ceci est un commentaire.' + #10 + 'Pour le modérer, le modifier ou le supprimer, ' +
          'ouvrez Commentaires dans l''administration du site.');
  { menu principal : accueil, A propos }
  Db.Execute('INSERT INTO CmsMenuItem (MenuLoc, Label, Kind, RefId, Url, ParentId, Position) VALUES ' +
             '(''primary'', ''Accueil'', ''home'', 0, '''', 0, 1)');
  Db.Execute('INSERT INTO CmsMenuItem (MenuLoc, Label, Kind, RefId, Url, ParentId, Position) VALUES ' +
             '(''primary'', ''À propos'', ''page'', ' + IntToStr(PageId) + ', '''', 0, 2)');
  { widgets }
  Wg('sidebar', 'search', 'Rechercher', 1);
  Wg('sidebar', 'recent', 'Articles récents', 2);
  Wg('sidebar', 'comments', 'Commentaires récents', 3);
  Wg('sidebar', 'archives', 'Archives', 4);
  Wg('sidebar', 'categories', 'Catégories', 5);
  Wg('sidebar', 'meta', 'Méta', 6);
  SetOpt('seeded', Now_);
  Log := Log + 'Contenu de départ : catégorie « Non classé », article « Bonjour tout le monde ! », page « À propos », ' +
         'un commentaire, menu et widgets' + #10;
End;

Function SchemaAdmin(Login, Email, Pass : String; Var Log : String) : Boolean;
Var Salt, Err : String; Id : Integer;
Begin
  SchemaAdmin := False;
  Login := Trim(Login);
  If Not ValidLogin(Login) Then Err := 'identifiant invalide'
  Else If Not PasswordRule(Pass, Err) Then
  Else Err := '';
  If Err <> '' Then
  Begin
    Log := Log + 'Administrateur non créé : ' + Err + #10;
    Exit;
  End;
  If Email = '' Then Email := Login + '@localhost';
  Salt := NewSalt;
  If DbCount('CmsUser', 'Login = ' + SqlS(Login)) > 0 Then
  Begin
    { reinstallation : nouveau mot de passe, role administrateur }
    Db.Execute('UPDATE CmsUser SET Salt = ' + SqlS(Salt) + ', PassHash = ' + SqlS(HashPassword(Salt, Pass)) +
               ', Role = ''admin'', Active = 1, FailCount = 0, LockedUntil = '''' WHERE Login = ' + SqlS(Login));
    Log := Log + 'Administrateur « ' + Login + ' » : mot de passe remplacé' + #10;
  End
  Else
  Begin
    Db.Execute('INSERT INTO CmsUser (Login, DisplayName, Email, Role, Salt, PassHash, Active, FailCount, LockedUntil, ' +
               'LastLogin, Created, Bio, Url) VALUES (' + SqlS(Login) + ', ' + SqlS(Login) + ', ' + SqlS(Email) +
               ', ''admin'', ' + SqlS(Salt) + ', ' + SqlS(HashPassword(Salt, Pass)) + ', 1, 0, '''', '''', ' +
               SqlS(NowIso) + ', '''', '''')');
    Id := DbLastId;
    { le contenu de depart appartient au premier administrateur }
    Db.Execute('UPDATE CmsPost SET AuthorId = ' + IntToStr(Id) + ' WHERE AuthorId = 1');
    If DbScalar('SELECT OValue FROM CmsOption WHERE OKey = ''admin_email''') = '' Then SetOpt('admin_email', Email);
    Log := Log + 'Administrateur « ' + Login + ' » créé' + #10;
  End;
  SchemaAdmin := True;
End;

End.

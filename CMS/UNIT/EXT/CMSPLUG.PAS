{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - extensions : registre, activation et
                points d'accroche (hooks) appeles par le theme, les
                commentaires et le tableau de bord.
}

Unit CmsPlug;

{ Deux sortes d'extensions, activables et desactivables dans
  Administration > Extensions (table CmsPlugin : Name, Title,
  Description, Version, Author, Kind, Active) :

  1. Extensions en Pascal, livrees avec le CMS, dont le code est ici :
       lecture   temps de lecture estime en tete de chaque article ;
       sommaire  table des matieres des intertitres (<h2>, <h3>) ;
       partage   liens "Partager par courriel" et "Imprimer" sous l'article ;
       compteur  nombre de lectures de chaque article (colonne Views),
                 widget "Les plus lus" ;
       antispam  commentaires indesirables : mots interdits (reglage
                 plug.antispam.mots), trop de liens, champ piege ;
       citation  citation du jour dans le tableau de bord.
  2. Extensions "dossier", sans programmation : un fichier
     WEB\PLUGINS\<NOM>.INI (Nom=, Description=, Version=, Auteur=) et un
     dossier WEB\PLUGINS\<NOM>\ avec, au choix :
       HEAD.HTM   insere dans <head> de chaque page publique ;
       HAUT.HTM   au debut de <body> ;
       PIED.HTM   a la fin de <body> ;
       APRES.HTM  apres le contenu de chaque article ;
       STYLE.CSS  feuille de style ajoutee aux pages.
     PluginsScan les inscrit (Extensions > Rechercher les extensions).
     Exemple livre : ANNONCE (bandeau d'annonce en haut des pages).

  Points d'accroche : HookHead, HookTop, HookFoot (pages publiques),
  HookContent (filtre du contenu d'un article), HookAfter (sous
  l'article), HookViewed (un article a ete lu), HookComment (etat d'un
  nouveau commentaire), HookDashboard (boite du tableau de bord). }

Interface

Uses CmsCore, CmsDb;

Var
  ActivePlugs : String;

Function PlugActive(Name : String) : Boolean;
Function PluginsDir : String;
Procedure PluginsScan(Var Log : String);
Procedure PluginsBuiltin;
Function PluginToggle(Name : String; On_ : Boolean; Var Err : String) : Boolean;
Function HookHead : String;
Function HookTop : String;
Function HookFoot : String;
Function HookContent(S : String; PostId : Integer) : String;
Function HookAfter(PostId : Integer; Title, Url : String) : String;
Procedure HookViewed(PostId : Integer);
Procedure HookComment(Author, Email, Url, Text, Trap : String; Var Status : String);
Function HookDashboard : String;

Implementation

Function PlugActive(Name : String) : Boolean;
Begin
  PlugActive := InList(Name, ActivePlugs);
End;

Function PluginsDir : String;
Begin
  PluginsDir := CmsRoot + 'WEB\PLUGINS\';
End;

Procedure Reg(Name, Title, Descr, Kind : String);
Begin
  If DbCount('CmsPlugin', 'Name = ' + SqlS(Name)) = 0 Then
    Db.Execute('INSERT INTO CmsPlugin (Name, Title, Description, Version, Author, Kind, Active) VALUES (' + SqlS(Name) +
               ', ' + SqlS(Title) + ', ' + SqlS(Clip(Descr, 250)) + ', ''1.0'', ''CMS OS2-Zero'', ' + SqlS(Kind) + ', 0)');
End;

Procedure PluginsBuiltin;
Begin
  Reg('lecture', 'Temps de lecture', 'Affiche en tête de chaque article le temps de lecture estimé (200 mots par minute).', 'pascal');
  Reg('sommaire', 'Sommaire automatique', 'Ajoute une table des matières des intertitres (h2, h3) aux articles qui en ont au moins deux.', 'pascal');
  Reg('partage', 'Partage', 'Ajoute sous chaque article les liens « Partager par courriel » et « Imprimer ».', 'pascal');
  Reg('compteur', 'Compteur de lectures', 'Compte les lectures de chaque article, les affiche sous l''article et ajoute le widget « Les plus lus ».', 'pascal');
  Reg('antispam', 'Anti-indésirables', 'Classe comme indésirables les commentaires qui contiennent des mots interdits, trop de liens ou qui remplissent le champ piège invisible.', 'pascal');
  Reg('citation', 'Citation du jour', 'Affiche une citation différente chaque jour dans le tableau de bord de l''administration.', 'pascal');
End;

{ valeur Key= d'un petit fichier INI (texte) }
Function IniVal(Txt, Key : String) : String;
Var L, Rest : String; P : Integer;
Begin
  IniVal := '';
  Rest := StrReplace(Txt, #13, '') + #10;
  While Rest <> '' Do
  Begin
    P := Pos(#10, Rest);
    L := Copy(Rest, 1, P - 1);
    Rest := Copy(Rest, P + 1, Length(Rest));
    If UpperCase(Copy(L, 1, Length(Key) + 1)) = UpperCase(Key) + '=' Then
    Begin
      IniVal := Trim(Copy(L, Length(Key) + 2, 250));
      Exit;
    End;
  End;
End;

Procedure PluginsScan(Var Log : String);
Var L, F, Nm, T : String; K : Integer;
Begin
  PluginsBuiltin;
  L := ListFiles(PluginsDir);
  K := 2;
  While Field(L, '|', K) <> '' Do
  Begin
    F := UpperCase(Field(L, '|', K));
    If Copy(F, Length(F) - 3, 4) = '.INI' Then
    Begin
      Nm := LowerCase(Copy(F, 1, Length(F) - 4));
      T := ReadTextFile(PluginsDir + F);
      If DbCount('CmsPlugin', 'Name = ' + SqlS(Nm)) = 0 Then
      Begin
        Db.Execute('INSERT INTO CmsPlugin (Name, Title, Description, Version, Author, Kind, Active) VALUES (' + SqlS(Nm) +
                   ', ' + SqlS(Clip(IfS(IniVal(T, 'Nom') <> '', IniVal(T, 'Nom'), Nm), 60)) + ', ' +
                   SqlS(Clip(IniVal(T, 'Description'), 250)) + ', ' + SqlS(Clip(IniVal(T, 'Version'), 10)) + ', ' +
                   SqlS(Clip(IniVal(T, 'Auteur'), 60)) + ', ''dossier'', 0)');
        Log := Log + 'Extension trouvée : ' + Nm + #10;
      End;
    End;
    K := K + 1;
  End;
End;

Function PluginToggle(Name : String; On_ : Boolean; Var Err : String) : Boolean;
Begin
  PluginToggle := False;
  Err := '';
  If DbCount('CmsPlugin', 'Name = ' + SqlS(Name)) = 0 Then
  Begin
    Err := 'Extension inconnue : ' + Name;
    Exit;
  End;
  Db.Execute('UPDATE CmsPlugin SET Active = ' + IfS(On_, '1', '0') + ' WHERE Name = ' + SqlS(Name));
  If On_ Then
  Begin
    If Not PlugActive(Name) Then ActivePlugs := ActivePlugs + Name + ',';
  End
  Else ActivePlugs := StrReplace(ActivePlugs, ',' + Name + ',', ',');
  LogAct(IfS(On_, 'Extension activée', 'Extension désactivée'), Name);
  PluginToggle := True;
End;

{ fichier d'une extension "dossier" active : texte de tous, bout a bout }
Function FolderFiles(FName : String) : String;
Var Rs : RecordSet; R, P : String;
Begin
  R := '';
  Rs := Db.Query('SELECT Name FROM CmsPlugin WHERE Kind = ''dossier'' AND Active = 1 ORDER BY Name');
  While Not Rs.Eof Do
  Begin
    P := PluginsDir + UpperCase(Rs['Name']) + '\' + FName;
    If FileExists(P) Then R := R + ReadTextFile(P) + #10;
    Rs.Next;
  End;
  Rs.Close;
  FolderFiles := R;
End;

Function HookHead : String;
Var Rs : RecordSet; R : String;
Begin
  R := '';
  Rs := Db.Query('SELECT Name FROM CmsPlugin WHERE Kind = ''dossier'' AND Active = 1 ORDER BY Name');
  While Not Rs.Eof Do
  Begin
    If FileExists(PluginsDir + UpperCase(Rs['Name']) + '\STYLE.CSS') Then
      R := R + '<link rel="stylesheet" href="/PLUGINS/' + UpperCase(Rs['Name']) + '/STYLE.CSS">' + #10;
    Rs.Next;
  End;
  Rs.Close;
  HookHead := R + FolderFiles('HEAD.HTM');
End;

Function HookTop : String;
Begin
  HookTop := FolderFiles('HAUT.HTM');
End;

Function HookFoot : String;
Begin
  HookFoot := FolderFiles('PIED.HTM');
End;

{ sommaire : ancres sur les intertitres h2 et h3 }
Function Toc(S : String) : String;
Var L, Lst, Tg, Txt : String; P, Q, E, N : Integer;
Begin
  L := LowerCase(S);
  N := 0; Lst := '';
  P := 1;
  While P <= Length(L) Do
  Begin
    If (Copy(L, P, 3) = '<h2') Or (Copy(L, P, 3) = '<h3') Then
    Begin
      Tg := Copy(L, P + 1, 2);
      Q := Pos('>', Copy(L, P, Length(L)));
      E := Pos('</' + Tg, Copy(L, P, Length(L)));
      If (Q > 0) And (E > Q) Then
      Begin
        N := N + 1;
        Txt := StripTags(Copy(S, P + Q, E - Q - 1));
        Lst := Lst + '<li class="toc-' + Tg + '"><a href="#s' + IntToStr(N) + '">' + H(Trim(Txt)) + '</a></li>';
        S := Copy(S, 1, P + 2) + ' id="s' + IntToStr(N) + '"' + Copy(S, P + 3, Length(S));
        L := LowerCase(S);
        P := P + E + 10;
      End
      Else P := P + 3;
    End
    Else P := P + 1;
  End;
  If N >= 2 Then Toc := '<div class="toc"><b>Sommaire</b><ol>' + Lst + '</ol></div>' + #10 + S
  Else Toc := S;
End;

Function HookContent(S : String; PostId : Integer) : String;
Var M : Integer;
Begin
  If PlugActive('sommaire') Then S := Toc(S);
  If PlugActive('lecture') Then
  Begin
    M := (WordCount(S) + 199) Div 200;
    If M < 1 Then M := 1;
    S := '<p class="reading">Temps de lecture : ' + IntToStr(M) + ' min</p>' + #10 + S;
  End;
  HookContent := S;
End;

Function HookAfter(PostId : Integer; Title, Url : String) : String;
Var R : String; V : Integer;
Begin
  R := '';
  If PlugActive('compteur') Then
  Begin
    V := StrToIntDef(DbScalar('SELECT Views FROM CmsPost WHERE Id = ' + IntToStr(PostId)), 0);
    R := R + '<p class="views">Lu ' + IntToStr(V) + ' fois</p>';
  End;
  If PlugActive('partage') Then
    R := R + '<p class="share">Partager : <a href="mailto:?subject=' + UrlE(Title) + '&amp;body=' + UrlE(Url) +
         '">par courriel</a> &middot; <a href="javascript:window.print()">imprimer</a></p>';
  HookAfter := R + FolderFiles('APRES.HTM');
End;

Procedure HookViewed(PostId : Integer);
Begin
  If PlugActive('compteur') Then
    Db.Execute('UPDATE CmsPost SET Views = Views + 1 WHERE Id = ' + IntToStr(PostId));
End;

Procedure HookComment(Author, Email, Url, Text, Trap : String; Var Status : String);
Var Words_, W, L : String; K, N, P : Integer;
Begin
  If Not PlugActive('antispam') Then Exit;
  If Trap <> '' Then
  Begin
    Status := 'spam';
    Exit;
  End;
  L := LowerCase(Author + ' ' + Email + ' ' + Url + ' ' + Text);
  { plus de deux liens : indesirable }
  N := 0;
  P := Pos('http', L);
  While P > 0 Do
  Begin
    N := N + 1;
    K := Pos('http', Copy(L, P + 4, Length(L)));
    If K = 0 Then P := 0 Else P := P + 3 + K;
  End;
  If N > 2 Then
  Begin
    Status := 'spam';
    Exit;
  End;
  Words_ := Opt('plug.antispam.mots', 'casino,viagra,crypto-gain,pret rapide,bitcoin gratuit');
  K := 1;
  W := Trim(LowerCase(Field(Words_, ',', K)));
  While Field(Words_, ',', K) <> '' Do
  Begin
    If (W <> '') And (Pos(W, L) > 0) Then
    Begin
      Status := 'spam';
      Exit;
    End;
    K := K + 1;
    W := Trim(LowerCase(Field(Words_, ',', K)));
  End;
End;

Function HookDashboard : String;
Var N : Integer; Q : String;
Begin
  HookDashboard := '';
  If Not PlugActive('citation') Then Exit;
  N := DayOfWeek(Now);
  Case N Of
    1 : Q := 'Petit à petit, l''oiseau fait son nid. (proverbe)';
    2 : Q := 'Ce que l''on conçoit bien s''énonce clairement. (Boileau)';
    3 : Q := 'Vingt fois sur le métier remettez votre ouvrage. (Boileau)';
    4 : Q := 'Rien ne sert de courir ; il faut partir à point. (La Fontaine)';
    5 : Q := 'Le style est l''homme même. (Buffon)';
    6 : Q := 'Il faut cultiver notre jardin. (Voltaire)';
  Else
    Q := 'La patience est amère, mais son fruit est doux. (Rousseau)';
  End;
  HookDashboard := '<div class="box"><h2>Citation du jour</h2><p class="quote">' + H(Q) + '</p></div>';
End;

Var
  IniRs : RecordSet;

Initialization
  ActivePlugs := ',';
  If DbInstalled Then
  Begin
    IniRs := Db.Query('SELECT Name FROM CmsPlugin WHERE Active = 1');
    While Not IniRs.Eof Do
    Begin
      ActivePlugs := ActivePlugs + IniRs['Name'] + ',';
      IniRs.Next;
    End;
    IniRs.Close;
  End;
End.

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - commentaires : depot par les visiteurs,
                moderation (approuve, en attente, indesirable, corbeille),
                reponses, compteurs.
}

Unit CmsCmt;

{ CmsComment (COMMENTS.DAT) : PostId, ParentId (reponse a un autre
  commentaire, un niveau d'imbrication montre), Author, Email, Url, Ip,
  CDate, Status (approved, pending, spam, trash), UserId. Le texte est
  dans CmsText (Kind 'C'), sans balise (echappe a l'affichage).
  Etat d'un nouveau commentaire :
    - utilisateur connecte qui peut moderer : approuve ;
    - reglage comment_moderation = 1 : en attente ;
    - reglage comment_previous = 1 et l'auteur (meme courriel) a deja un
      commentaire approuve : approuve ; sinon en attente ;
    - l'extension Anti-indesirables peut le classer "indesirable".
  Le nombre de commentaires approuves est garde dans CmsPost.CmtCount. }

Interface

Uses CmsCore, CmsDb, CmsText, CmsSec, CmsPlug;

Function CommentAdd(PostId, ParentId : Integer; Author, Email, Url, Text, Trap : String; Var Status, Err : String) : Integer;
Function CommentSetStatus(Id : Integer; Status : String; Var Err : String) : Boolean;
Function CommentDelete(Id : Integer; Var Err : String) : Boolean;
Procedure CommentRecount(PostId : Integer);
Function CmtStatusLabel(S : String) : String;
Function PendingComments : Integer;

Implementation

Function CmtStatusLabel(S : String) : String;
Begin
  If S = 'approved' Then CmtStatusLabel := 'Approuvé'
  Else If S = 'pending' Then CmtStatusLabel := 'En attente'
  Else If S = 'spam' Then CmtStatusLabel := 'Indésirable'
  Else If S = 'trash' Then CmtStatusLabel := 'Corbeille'
  Else CmtStatusLabel := S;
End;

Procedure CommentRecount(PostId : Integer);
Begin
  Db.Execute('UPDATE CmsPost SET CmtCount = ' + IntToStr(DbCount('CmsComment', 'PostId = ' + IntToStr(PostId) +
             ' AND Status = ''approved''')) + ' WHERE Id = ' + IntToStr(PostId));
End;

Function PendingComments : Integer;
Begin
  PendingComments := DbCount('CmsComment', 'Status = ''pending''');
End;

Function CommentAdd(PostId, ParentId : Integer; Author, Email, Url, Text, Trap : String; Var Status, Err : String) : Integer;
Var Rs : RecordSet; Ok : Boolean; Id : Integer; Ip : String;
Begin
  CommentAdd := 0;
  Err := ''; Status := '';
  Rs := Db.Query('SELECT Status, CmtOpen, PType FROM CmsPost WHERE Id = ' + IntToStr(PostId));
  Ok := False;
  If Not Rs.Eof Then Ok := (Rs['Status'] = 'publish') And (Rs['CmtOpen'] = 1);
  Rs.Close;
  If Not Ok Then
  Begin
    Err := 'Les commentaires sont fermés pour cet article.';
    Exit;
  End;
  If LoggedIn Then
  Begin
    Author := UserName; Email := UserEmail;
  End;
  Author := Trim(Author); Email := Trim(Email); Url := Trim(Url); Text := Trim(Text);
  If Text = '' Then Err := 'Écrivez votre commentaire.'
  Else If Length(Text) > 5000 Then Err := 'Le commentaire est trop long (5000 caractères au plus).'
  Else If (Opt('require_name_email', '1') = '1') And Not LoggedIn And ((Author = '') Or (Email = '')) Then
    Err := 'Le nom et l''adresse électronique sont obligatoires.'
  Else If (Email <> '') And Not ValidEmail(Email) Then Err := 'Adresse électronique invalide.'
  Else If (Url <> '') And Not ValidUrl(Url) Then Err := 'Adresse du site invalide (http://...).'
  Else If Length(Author) > 60 Then Err := 'Nom trop long (60 caractères au plus).';
  If Err <> '' Then Exit;
  If Author = '' Then Author := 'Anonyme';
  If ParentId > 0 Then
    If DbCount('CmsComment', 'Id = ' + IntToStr(ParentId) + ' AND PostId = ' + IntToStr(PostId)) = 0 Then ParentId := 0;
  { etat }
  If Can('moderate_comments') Then Status := 'approved'
  Else If Opt('comment_moderation', '0') = '1' Then Status := 'pending'
  Else If Opt('comment_previous', '1') = '1' Then
  Begin
    If (Email <> '') And (DbCount('CmsComment', 'Email = ' + SqlS(Email) + ' AND Status = ''approved''') > 0) Then
      Status := 'approved'
    Else Status := 'pending';
  End
  Else Status := 'approved';
  HookComment(Author, Email, Url, Text, Trap, Status);
  Ip := Clip(Request.ServerVariables('REMOTE_ADDR'), 40);
  Db.Execute('INSERT INTO CmsComment (PostId, ParentId, Author, Email, Url, Ip, CDate, Status, UserId) VALUES (' +
             IntToStr(PostId) + ', ' + IntToStr(ParentId) + ', ' + SqlS(Author) + ', ' + SqlS(Email) + ', ' + SqlS(Url) +
             ', ' + SqlS(Ip) + ', ' + SqlS(NowIso) + ', ' + SqlS(Status) + ', ' + IntToStr(UserId) + ')');
  Id := DbLastId;
  TextSet('C', Id, Text);
  CommentRecount(PostId);
  LogAct('Commentaire', Author + ' (' + CmtStatusLabel(Status) + ', article ' + IntToStr(PostId) + ')');
  CommentAdd := Id;
End;

Function CommentSetStatus(Id : Integer; Status : String; Var Err : String) : Boolean;
Var P : Integer;
Begin
  CommentSetStatus := False;
  Err := '';
  If Not Can('moderate_comments') Then
  Begin
    Err := 'Votre rôle ne permet pas de modérer les commentaires.';
    Exit;
  End;
  If (Status <> 'approved') And (Status <> 'pending') And (Status <> 'spam') And (Status <> 'trash') Then
  Begin
    Err := 'État inconnu.';
    Exit;
  End;
  P := StrToIntDef(DbScalar('SELECT PostId FROM CmsComment WHERE Id = ' + IntToStr(Id)), 0);
  If P = 0 Then
  Begin
    Err := 'Commentaire introuvable.';
    Exit;
  End;
  Db.Execute('UPDATE CmsComment SET Status = ' + SqlS(Status) + ' WHERE Id = ' + IntToStr(Id));
  CommentRecount(P);
  LogAct('Modération', 'commentaire ' + IntToStr(Id) + ' : ' + CmtStatusLabel(Status));
  CommentSetStatus := True;
End;

Function CommentDelete(Id : Integer; Var Err : String) : Boolean;
Var P : Integer;
Begin
  CommentDelete := False;
  Err := '';
  If Not Can('moderate_comments') Then
  Begin
    Err := 'Votre rôle ne permet pas de supprimer les commentaires.';
    Exit;
  End;
  P := StrToIntDef(DbScalar('SELECT PostId FROM CmsComment WHERE Id = ' + IntToStr(Id)), 0);
  If P = 0 Then
  Begin
    Err := 'Commentaire introuvable.';
    Exit;
  End;
  Db.Execute('UPDATE CmsComment SET ParentId = 0 WHERE ParentId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM CmsComment WHERE Id = ' + IntToStr(Id));
  TextDel('C', Id);
  CommentRecount(P);
  LogAct('Commentaire supprimé', IntToStr(Id));
  CommentDelete := True;
End;

End.

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: JURON - commentaires des tickets : ajouter, modifier (par
                son auteur), supprimer (auteur ou administrateur).
}

Unit JrCmt;

{ Un commentaire (table JrComment) : ticket, projet (pour supprimer un
  projet sans jointure), auteur, date, date de modification ; le texte
  est un texte long (JrText, genre 'C'). Le texte est affiche echappe,
  les fins de ligne en <br> : aucun HTML venant d'un utilisateur n'est
  jamais rendu tel quel. Les mentions @identifiant sont mises en gras. }

Interface

Uses JrCore, JrDb, JrSec, JrText, JrUser, JrProj, JrIssue;

Function CmtAdd(IssueId : Integer; Body : String; Var Err : String) : Boolean;
Function CmtEdit(Id : Integer; Body : String; Var Err : String) : Boolean;
Function CmtDelete(Id : Integer; Var Err : String) : Boolean;
Function CmtRender(Body : String) : String;

Implementation

Function CmtAdd(IssueId : Integer; Body : String; Var Err : String) : Boolean;
Var Id : Integer;
Begin
  CmtAdd := False;
  Err := '';
  Body := Trim(Body);
  If Body = '' Then Err := 'Le commentaire est vide.'
  Else If Length(Body) > TextMax Then Err := 'Commentaire trop long.'
  Else If Not IssueLoad(IssueId) Then Err := 'Ticket introuvable.';
  If Err <> '' Then Exit;
  Db.Execute('INSERT INTO JrComment (IssueId, ProjectId, AuthorId, CDate, Edited) VALUES (' + IntToStr(IssueId) + ', ' +
             IntToStr(IProj) + ', ' + IntToStr(UserId) + ', ' + SqlS(NowIso) + ', '''')');
  Id := DbLastId;
  TextSet('C', Id, Body);
  Db.Execute('UPDATE JrIssue SET Updated = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(IssueId));
  LogAct(IProj, 'Commentaire', IKey + ' : ' + Clip(StrReplace(Body, #10, ' '), 80));
  CmtAdd := True;
End;

Function CmtEdit(Id : Integer; Body : String; Var Err : String) : Boolean;
Var A : Integer;
Begin
  CmtEdit := False;
  Err := '';
  Body := Trim(Body);
  A := StrToIntDef(DbScalar('SELECT AuthorId FROM JrComment WHERE Id = ' + IntToStr(Id)), 0);
  If A = 0 Then Err := 'Commentaire introuvable.'
  Else If A <> UserId Then Err := 'Seul l''auteur modifie son commentaire.'
  Else If Body = '' Then Err := 'Le commentaire est vide.';
  If Err <> '' Then Exit;
  TextSet('C', Id, Body);
  Db.Execute('UPDATE JrComment SET Edited = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(Id));
  CmtEdit := True;
End;

Function CmtDelete(Id : Integer; Var Err : String) : Boolean;
Var A, P : Integer;
Begin
  CmtDelete := False;
  Err := '';
  A := StrToIntDef(DbScalar('SELECT AuthorId FROM JrComment WHERE Id = ' + IntToStr(Id)), 0);
  P := StrToIntDef(DbScalar('SELECT ProjectId FROM JrComment WHERE Id = ' + IntToStr(Id)), 0);
  If A = 0 Then Err := 'Commentaire introuvable.'
  Else If (A <> UserId) And Not CanManage(P) Then Err := 'Seuls l''auteur et le responsable du projet suppriment un commentaire.';
  If Err <> '' Then Exit;
  TextDel('C', Id);
  Db.Execute('DELETE FROM JrComment WHERE Id = ' + IntToStr(Id));
  LogAct(P, 'Commentaire supprimé', 'numéro ' + IntToStr(Id));
  CmtDelete := True;
End;

{ texte echappe, fins de ligne, mentions @nom en gras }
Function CmtRender(Body : String) : String;
Var S, R, W : String; K, N : Integer; C : String;
Begin
  S := HBr(Body);
  R := '';
  K := 1;
  N := Length(S);
  While K <= N Do
  Begin
    C := Copy(S, K, 1);
    If (C = '@') And ((K = 1) Or (Copy(S, K - 1, 1) = ' ') Or (Copy(S, K - 1, 1) = '>')) Then
    Begin
      W := '';
      K := K + 1;
      While (K <= N) And (Pos(LowerCase(Copy(S, K, 1)), 'abcdefghijklmnopqrstuvwxyz0123456789._-') > 0) Do
      Begin
        W := W + Copy(S, K, 1);
        K := K + 1;
      End;
      If (W <> '') And (DbCount('JrUser', 'Login = ' + SqlS(W)) > 0) Then R := R + '<b class="mention">@' + W + '</b>'
      Else R := R + '@' + W;
    End
    Else
    Begin
      R := R + C;
      K := K + 1;
    End;
  End;
  CmtRender := R;
End;

End.

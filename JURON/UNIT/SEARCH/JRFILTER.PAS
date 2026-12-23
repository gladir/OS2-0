{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: JURON - recherche de tickets : criteres (projet, type,
                etat, priorite, responsable, rapporteur, sprint, texte,
                etiquette), tri, filtres enregistres et partages.
}

Unit JrFilter;

{ Une recherche est une petite chaine de requete 'p=3&st=open&as=me...'
  (la meme que l'adresse de SEARCH.PSP) : on peut l'enregistrer comme
  filtre (table JrFilter : proprietaire, nom, requete, partage) et la
  rouvrir d'un clic. Criteres :
    p   projet (numero ; vide : tous les projets visibles)
    ty  type (story, task, bug, epic, subtask)
    st  etat (todo, progress, review, done ; open = pas termine)
    pr  priorite (1 a 5)
    as  responsable (numero, me = moi, none = non assigne)
    rp  rapporteur (numero, me)
    sp  sprint (numero, active = sprints actifs, backlog)
    q   texte cherche dans le resume (sans egard a la casse) ou la cle
    lb  etiquette
    o   tri (updated, created, prio, key, rank)
  FilterWhere en tire la condition SQL (toujours limitee aux projets
  visibles : JrProj.ProjFilter) ; FilterText la decrit en clair, a la
  maniere d'un langage de requete (projet = DEMO ET etat = ouvert...). }

Interface

Uses JrCore, JrDb, JrSec, JrUser, JrProj, JrIssue, JrSprint;

Function UrlD(S : String) : String;
Function QVal(Q, Name : String) : String;
Function QSet(Q, Name, Value : String) : String;
Function FilterWhere(Q : String) : String;
Function FilterOrder(Q : String) : String;
Function AndJoin(R, S : String) : String;

Function FilterText(Q : String) : String;
Function FilterSave(Name, Q : String; Shared : Boolean; Var Err : String) : Boolean;
Function FilterDelete(Id : Integer; Var Err : String) : Boolean;

Implementation

Function AndJoin(R, S : String) : String;
Begin
  If R <> '' Then AndJoin := R + ' ET ' + S Else AndJoin := S;
End;

Function HexV(C : String) : Integer;
Begin
  HexV := Pos(UpperCase(C), '0123456789ABCDEF') - 1;
End;

Function UrlD(S : String) : String;
Var R, C : String; K, A, B : Integer;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    C := Copy(S, K, 1);
    If C = '+' Then R := R + ' '
    Else If (C = '%') And (K + 2 <= Length(S)) Then
    Begin
      A := HexV(Copy(S, K + 1, 1)); B := HexV(Copy(S, K + 2, 1));
      If (A >= 0) And (B >= 0) Then
      Begin
        R := R + Chr(A * 16 + B);
        K := K + 2;
      End
      Else R := R + C;
    End
    Else R := R + C;
    K := K + 1;
  End;
  UrlD := R;
End;

Function QVal(Q, Name : String) : String;
Var K : Integer; F : String;
Begin
  QVal := '';
  K := 1;
  F := Field(Q, '&', K);
  While (F <> '') Or (K = 1) Do
  Begin
    If Copy(F, 1, Length(Name) + 1) = Name + '=' Then
    Begin
      QVal := Trim(UrlD(Copy(F, Length(Name) + 2, 250)));
      Exit;
    End;
    If F = '' Then Exit;
    K := K + 1;
    F := Field(Q, '&', K);
  End;
End;

{ remplace (ou ajoute) un critere ; valeur vide : le retire }
Function QSet(Q, Name, Value : String) : String;
Var K : Integer; F, R : String;
Begin
  R := '';
  K := 1;
  F := Field(Q, '&', K);
  While F <> '' Do
  Begin
    If Copy(F, 1, Length(Name) + 1) <> Name + '=' Then
    Begin
      If R <> '' Then R := R + '&';
      R := R + F;
    End;
    K := K + 1;
    F := Field(Q, '&', K);
  End;
  If Value <> '' Then
  Begin
    If R <> '' Then R := R + '&';
    R := R + Name + '=' + UrlE(Value);
  End;
  QSet := R;
End;

{ ',4,9' : sprints actifs des projets visibles (pas de sous-requete SQL) }
Function ActiveList : String;
Var Rs : RecordSet; R : String;
Begin
  R := '';
  Rs := Db.Query('SELECT Id FROM JrSprint WHERE State = ''active'' AND ' + ProjFilter('ProjectId'));
  While Not Rs.Eof Do
  Begin
    R := R + ',' + IntToStr(Rs[0]);
    Rs.Next;
  End;
  Rs.Close;
  ActiveList := R;
End;

Function FilterWhere(Q : String) : String;
Var W, V : String; N : Integer;
Begin
  W := ProjFilter('ProjectId');
  N := StrToIntDef(QVal(Q, 'p'), 0);
  If N > 0 Then W := W + ' AND ProjectId = ' + IntToStr(N);
  V := QVal(Q, 'ty');
  If ValidType(V) Then W := W + ' AND IType = ' + SqlS(V);
  V := QVal(Q, 'st');
  If V = 'open' Then W := W + ' AND Status <> ''done'''
  Else If (V = 'todo') Or (V = 'progress') Or (V = 'review') Or (V = 'done') Then W := W + ' AND Status = ' + SqlS(V);
  N := StrToIntDef(QVal(Q, 'pr'), 0);
  If (N >= 1) And (N <= 5) Then W := W + ' AND Priority = ' + IntToStr(N);
  V := QVal(Q, 'as');
  If V = 'me' Then W := W + ' AND AssigneeId = ' + IntToStr(UserId)
  Else If V = 'none' Then W := W + ' AND AssigneeId = 0'
  Else If StrToIntDef(V, 0) > 0 Then W := W + ' AND AssigneeId = ' + IntToStr(StrToIntDef(V, 0));
  V := QVal(Q, 'rp');
  If V = 'me' Then W := W + ' AND ReporterId = ' + IntToStr(UserId)
  Else If StrToIntDef(V, 0) > 0 Then W := W + ' AND ReporterId = ' + IntToStr(StrToIntDef(V, 0));
  V := QVal(Q, 'sp');
  If V = 'backlog' Then W := W + ' AND SprintId = 0'
  Else If V = 'active' Then W := W + ' AND SprintId IN (-1' + ActiveList + ')'
  Else If StrToIntDef(V, 0) > 0 Then W := W + ' AND SprintId = ' + IntToStr(StrToIntDef(V, 0));
  V := QVal(Q, 'q');
  If V <> '' Then
    W := W + ' AND (UPPER(Summary) LIKE ' + SqlS('%' + UpperCase(Clip(V, 60)) + '%') + ' OR IKey = ' + SqlS(UpperCase(V)) + ')';
  V := LowerCase(QVal(Q, 'lb'));
  If V <> '' Then W := W + ' AND (Labels = ' + SqlS(V) + ' OR Labels LIKE ' + SqlS(V + ',%') + ' OR Labels LIKE ' +
                       SqlS('%,' + V) + ' OR Labels LIKE ' + SqlS('%,' + V + ',%') + ')';
  FilterWhere := W;
End;

Function FilterOrder(Q : String) : String;
Var V : String;
Begin
  V := QVal(Q, 'o');
  If V = 'created' Then FilterOrder := 'Created DESC'
  Else If V = 'prio' Then FilterOrder := 'Priority, Updated DESC'
  Else If V = 'key' Then FilterOrder := 'ProjectId, Num'
  Else If V = 'rank' Then FilterOrder := 'Rank'
  Else FilterOrder := 'Updated DESC';
End;

Function FilterText(Q : String) : String;
Var R, V : String;
Begin
  R := '';
  If StrToIntDef(QVal(Q, 'p'), 0) > 0 Then R := AndJoin(R, 'projet = ' + ProjKeyOf(StrToIntDef(QVal(Q, 'p'), 0)));
  V := QVal(Q, 'ty');
  If ValidType(V) Then R := AndJoin(R, 'type = ' + TypeLabel(V));
  V := QVal(Q, 'st');
  If V = 'open' Then R := AndJoin(R, 'état != Terminé') Else If V <> '' Then R := AndJoin(R, 'état = ' + StatusLabel(V));
  If StrToIntDef(QVal(Q, 'pr'), 0) > 0 Then R := AndJoin(R, 'priorité = ' + PrioLabel(StrToIntDef(QVal(Q, 'pr'), 0)));
  V := QVal(Q, 'as');
  If V = 'me' Then R := AndJoin(R, 'responsable = moi') Else If V = 'none' Then R := AndJoin(R, 'responsable est vide')
  Else If StrToIntDef(V, 0) > 0 Then R := AndJoin(R, 'responsable = ' + ULogin(StrToIntDef(V, 0)));
  V := QVal(Q, 'rp');
  If V = 'me' Then R := AndJoin(R, 'rapporteur = moi') Else If StrToIntDef(V, 0) > 0 Then R := AndJoin(R, 'rapporteur = ' + ULogin(StrToIntDef(V, 0)));
  V := QVal(Q, 'sp');
  If V = 'active' Then R := AndJoin(R, 'sprint dans sprintsActifs()') Else If V = 'backlog' Then R := AndJoin(R, 'sprint est vide')
  Else If StrToIntDef(V, 0) > 0 Then R := AndJoin(R, 'sprint = "' + SprintName(StrToIntDef(V, 0)) + '"');
  V := QVal(Q, 'q');
  If V <> '' Then R := AndJoin(R, 'texte ~ "' + V + '"');
  V := QVal(Q, 'lb');
  If V <> '' Then R := AndJoin(R, 'étiquette = ' + V);
  If R = '' Then R := 'tous les tickets';
  V := QVal(Q, 'o');
  If V = 'created' Then R := R + ' TRIER PAR création DESC'
  Else If V = 'prio' Then R := R + ' TRIER PAR priorité'
  Else If V = 'key' Then R := R + ' TRIER PAR clé'
  Else If V = 'rank' Then R := R + ' TRIER PAR rang'
  Else R := R + ' TRIER PAR mise à jour DESC';
  FilterText := R;
End;

Function FilterSave(Name, Q : String; Shared : Boolean; Var Err : String) : Boolean;
Begin
  FilterSave := False;
  Err := '';
  Name := Trim(Name);
  If (Name = '') Or (Length(Name) > 60) Then Err := 'Donnez un nom au filtre (60 caractères au plus).'
  Else If Length(Q) > 250 Then Err := 'Recherche trop longue pour être enregistrée.'
  Else If DbCount('JrFilter', 'OwnerId = ' + IntToStr(UserId) + ' AND Name = ' + SqlS(Name)) > 0 Then
    Err := 'Vous avez déjà un filtre de ce nom.';
  If Err <> '' Then Exit;
  Db.Execute('INSERT INTO JrFilter (OwnerId, Name, Query, Shared, Created) VALUES (' + IntToStr(UserId) + ', ' + SqlS(Name) +
             ', ' + SqlS(Q) + ', ' + IfS(Shared, '1', '0') + ', ' + SqlS(NowIso) + ')');
  LogAct(0, 'Filtre enregistré', Name);
  FilterSave := True;
End;

Function FilterDelete(Id : Integer; Var Err : String) : Boolean;
Begin
  FilterDelete := False;
  Err := '';
  If DbCount('JrFilter', 'Id = ' + IntToStr(Id) + ' AND OwnerId = ' + IntToStr(UserId)) = 0 Then
  Begin
    Err := 'Filtre introuvable (seul son propriétaire le supprime).';
    Exit;
  End;
  Db.Execute('DELETE FROM JrFilter WHERE Id = ' + IntToStr(Id));
  FilterDelete := True;
End;

End.

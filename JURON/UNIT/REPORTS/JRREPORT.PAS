{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: JURON - rapports : graphique d'avancement d'un sprint
                (burndown), velocite des sprints termines, repartition des
                tickets par etat, par type et par responsable.
}

Unit JrReport;

{ Les graphiques sont des tableaux HTML dont les barres sont de petites
  images d'un point (SHARED\B_*.GIF) etirees par width et height : le
  Navigateur Web d'OS2-Zero les affiche sans CSS avance ni script.

  Graphique d'avancement (burndown) : pour chaque jour du sprint, les
  points restants = points du sprint (sans les sous-taches) moins les
  points des tickets resolus ce jour-la ou avant (date de resolution
  posee par JrIssue.IssueTransition, effacee a la reouverture) ; la ligne
  ideale descend en ligne droite du total au jour de debut jusqu'a zero
  au jour de fin. Les jours a venir n'ont pas de barre restante.
  Velocite : pour chaque sprint termine, points engages au demarrage et
  points livres a la fin ; la moyenne des trois derniers sert de repere
  pour remplir le prochain sprint. }

Interface

Uses JrCore, JrDb, JrSec, JrUser, JrProj, JrIssue, JrSprint;

Function Bar(Color : String; W, Hh : Integer; Tip : String) : String;
Procedure Burndown(S : Integer);
Procedure Velocity(P : Integer);
Procedure Breakdown(P : Integer; Col, Title : String);

Implementation

Function Bar(Color : String; W, Hh : Integer; Tip : String) : String;
Begin
  If W < 1 Then W := 1;
  If Hh < 1 Then Hh := 1;
  Bar := '<img src="/SHARED/B_' + Color + '.GIF" width="' + IntToStr(W) + '" height="' + IntToStr(Hh) + '" alt="' + H(Tip) +
         '" title="' + H(Tip) + '">';
End;

Procedure Burndown(S : Integer);
Var Rs : RecordSet; Total, D0, D1, Today, Days, K, Rem, Ideal, Hmax, Cw, Done, NRes, Den : Integer; Day, Res : String;
    RDay : Array[1..400] Of String;
    RPts : Array[1..400] Of Integer;
Begin
  If Not SprintLoad(S) Then Exit;
  If (SStart = '') Or (SEnd = '') Then
  Begin
    WriteLn('<p>Ce sprint n''a pas encore démarré : le graphique commencera au démarrage.</p>');
    Exit;
  End;
  { tickets du sprint (sans sous-taches) : points et date de resolution }
  Total := 0; NRes := 0;
  Rs := Db.Query('SELECT Points, Status, Resolved FROM JrIssue WHERE SprintId = ' + IntToStr(S) + ' AND IType <> ''subtask''');
  While Not Rs.Eof Do
  Begin
    Total := Total + Rs['Points'];
    If (Rs['Status'] = 'done') And (NRes < 400) Then
    Begin
      NRes := NRes + 1;
      RDay[NRes] := Copy(Rs['Resolved'], 1, 10);
      RPts[NRes] := Rs['Points'];
    End;
    Rs.Next;
  End;
  Rs.Close;
  { sprint termine : les tickets reportes ont quitte le sprint ; on part
    des points engages au demarrage }
  If (SState = 'closed') And (SPtsStart > Total) Then Total := SPtsStart;
  D0 := DayNum(SStart); D1 := DayNum(SEnd);
  Today := DayNum(TodayIso);
  If (SState = 'closed') And ValidDay(Copy(SCompleted, 1, 10)) Then Today := DayNum(Copy(SCompleted, 1, 10));
  Days := D1 - D0;
  If Days < 1 Then Days := 1;
  Den := Total;
  If Den = 0 Then Den := 1;
  Hmax := 160;
  Cw := 300 Div (Days + 1);
  If Cw > 24 Then Cw := 24;
  If Cw < 6 Then Cw := 6;
  WriteLn('<p><b>' + IntToStr(Total) + ' points</b> dans le sprint, du ' + DateFmt(SStart) + ' au ' + DateFmt(SEnd) + '.</p>');
  If Total = 0 Then
  Begin
    WriteLn('<p class="hint">Aucune estimation : donnez des points aux tickets pour suivre l''avancement.</p>');
  End;
  WriteLn('<table class="chart" cellspacing="0" cellpadding="0"><tr valign="bottom"><td class="axis" valign="top">' +
          IntToStr(Total) + '</td>');
  For K := 0 To Days Do
  Begin
    Day := DayIso(D0 + K);
    Ideal := Total - (Total * K) Div Days;
    { deux cellules par jour, une image par cellule (le Navigateur Web
      d'OS2-Zero perd parfois la seconde image d'une meme cellule) }
    Write('<td valign="bottom" align="right">');
    Write(Bar('GRAY', Cw Div 2, (Ideal * Hmax) Div Den, 'Idéal ' + DateShort(Day) + ' : ' +
          IntToStr(Ideal)));
    Write('</td><td valign="bottom" align="left">');
    If D0 + K <= Today Then
    Begin
      Done := 0;
      For Rem := 1 To NRes Do
        If (RDay[Rem] <> '') And (RDay[Rem] <= Day) Then Done := Done + RPts[Rem];
      Rem := Total - Done;
      Write(Bar('BLUE', Cw Div 2, (Rem * Hmax) Div Den, 'Restant ' + DateShort(Day) + ' : ' + IntToStr(Rem)));
    End
    Else Write(Bar('WHITE', Cw Div 2, 1, ''));
    WriteLn('</td>');
  End;
  WriteLn('</tr><tr><td class="axis">0</td>');
  For K := 0 To Days Do
  Begin
    Day := DayIso(D0 + K);
    If (K = 0) Or (K = Days) Or ((Days > 7) And (K Mod 7 = 0)) Or ((Days <= 7) And (D0 + K = Today)) Then
      Write('<td class="axis" align="center" colspan="2">' + DateShort(Day) + '</td>')
    Else Write('<td class="axis" colspan="2">&nbsp;</td>');
  End;
  WriteLn('</tr></table>');
  WriteLn('<p class="legend">' + Bar('GRAY', 10, 10, '') + ' ligne idéale &nbsp; ' + Bar('BLUE', 10, 10, '') +
          ' points restants</p>');
End;

Procedure Velocity(P : Integer);
Var Rs : RecordSet; MaxP, N, Sum3, K, A, B : Integer; Names : String;
Begin
  MaxP := 1; N := 0;
  Rs := Db.Query('SELECT PtsStart, PtsDone FROM JrSprint WHERE ProjectId = ' + IntToStr(P) + ' AND State = ''closed''');
  While Not Rs.Eof Do
  Begin
    If Rs['PtsStart'] > MaxP Then MaxP := Rs['PtsStart'];
    If Rs['PtsDone'] > MaxP Then MaxP := Rs['PtsDone'];
    N := N + 1;
    Rs.Next;
  End;
  Rs.Close;
  If N = 0 Then
  Begin
    WriteLn('<p>Aucun sprint terminé pour l''instant.</p>');
    Exit;
  End;
  WriteLn('<table class="list"><tr><th>Sprint</th><th>Engagé</th><th>Livré</th><th width="260">&nbsp;</th></tr>');
  Sum3 := 0; K := 0;
  Rs := Db.Query('SELECT Name, PtsStart, PtsDone, NDone, NOpen, Completed FROM JrSprint WHERE ProjectId = ' + IntToStr(P) +
                 ' AND State = ''closed'' ORDER BY Completed DESC');
  While Not Rs.Eof Do
  Begin
    A := Rs['PtsStart']; B := Rs['PtsDone'];
    K := K + 1;
    If K <= 3 Then Sum3 := Sum3 + B;
    WriteLn('<tr><td>' + H(Rs['Name']) + '<br><span class="hint">' + DateFmt(Rs['Completed']) + ' : ' + IntToStr(Rs['NDone']) +
            ' terminés, ' + IntToStr(Rs['NOpen']) + ' reportés</span></td><td class="num">' + IntToStr(A) +
            '</td><td class="num">' + IntToStr(B) + '</td><td>' + Bar('GRAY', (A * 240) Div MaxP, 8, 'Engagé : ' + IntToStr(A)) +
            '<br>' + Bar('GREEN', (B * 240) Div MaxP, 8, 'Livré : ' + IntToStr(B)) + '</td></tr>');
    Rs.Next;
  End;
  Rs.Close;
  If K > 3 Then K := 3;
  WriteLn('</table><p>Vélocité moyenne (' + IntToStr(K) + ' derniers sprints) : <b>' + IntToStr(Sum3 Div K) + ' points</b>.</p>');
  WriteLn('<p class="legend">' + Bar('GRAY', 10, 10, '') + ' engagé au démarrage &nbsp; ' + Bar('GREEN', 10, 10, '') + ' livré</p>');
End;

{ Col : 'Status', 'IType' ou 'AssigneeId' }
Procedure Breakdown(P : Integer; Col, Title : String);
Var Rs : RecordSet; Tot, N, K : Integer; V, Lbl, Vals : String;
Begin
  Tot := DbCount('JrIssue', 'ProjectId = ' + IntToStr(P) + ' AND IType <> ''epic''');
  WriteLn('<h3>' + H(Title) + '</h3>');
  If Tot = 0 Then
  Begin
    WriteLn('<p class="hint">Aucun ticket.</p>');
    Exit;
  End;
  If Col = 'Status' Then Vals := 'todo,progress,review,done'
  Else If Col = 'IType' Then Vals := 'story,task,bug,subtask'
  Else
  Begin
    Vals := '0';
    Rs := Db.Query('SELECT DISTINCT AssigneeId FROM JrIssue WHERE ProjectId = ' + IntToStr(P) + ' AND AssigneeId > 0');
    While Not Rs.Eof Do
    Begin
      Vals := Vals + ',' + IntToStr(Rs[0]);
      Rs.Next;
    End;
    Rs.Close;
  End;
  WriteLn('<table class="list small">');
  K := 1;
  V := Field(Vals, ',', K);
  While V <> '' Do
  Begin
    If Col = 'AssigneeId' Then N := DbCount('JrIssue', 'ProjectId = ' + IntToStr(P) + ' AND IType <> ''epic'' AND AssigneeId = ' + V)
    Else N := DbCount('JrIssue', 'ProjectId = ' + IntToStr(P) + ' AND IType <> ''epic'' AND ' + Col + ' = ' + SqlS(V));
    If Col = 'Status' Then Lbl := Lozenge(V)
    Else If Col = 'IType' Then Lbl := TypeIcon(V) + ' ' + TypeLabel(V)
    Else Lbl := UserLink(StrToIntDef(V, 0));
    If N > 0 Then
      WriteLn('<tr><td width="150">' + Lbl + '</td><td class="num" width="30">' + IntToStr(N) + '</td><td>' +
              Bar(IfS(V = 'done', 'GREEN', 'BLUE'), (N * 220) Div Tot, 10, IntToStr(N)) + ' <span class="hint">' +
              IntToStr((N * 100) Div Tot) + ' %</span></td></tr>');
    K := K + 1;
    V := Field(Vals, ',', K);
  End;
  WriteLn('</table>');
End;

End.

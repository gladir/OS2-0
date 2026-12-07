{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: APPEND - repertoires ou les programmes DOS trouvent leurs
  fichiers de donnees comme s'ils etaient dans le repertoire courant.
}

{ APPEND [[lecteur:]chemin[;...]] [/X[:ON|:OFF]] [/PATH:ON|/PATH:OFF] [/E]
  APPEND ;

  Sous OS/2, APPEND est une commande des sessions DOS : un programme DOS
  qui ouvre un fichier de donnees absent du repertoire courant le trouve
  dans un des repertoires de la liste APPEND.

    chemin[;...]  repertoires de recherche (unite et chemin, separes par ;)
    ;             seul : vider la liste
    /X ou /X:ON   la recherche vaut aussi pour l'execution des programmes
                  (fonction 4Bh) et la recherche de fichiers (4Eh/4Fh)
    /X:OFF        seulement l'ouverture des fichiers (3Dh) (par defaut)
    /PATH:ON      la recherche se fait meme si le programme donne un nom
                  avec unite ou chemin (par defaut)
    /PATH:OFF     un nom qui contient une unite ou un chemin n'est pas
                  cherche dans la liste
    /E            la liste est aussi gardee dans la variable
                  d'environnement APPEND (SET APPEND=...)

  Sans parametre, APPEND affiche la liste en vigueur.

  Fonctionnement sous OS2-Zero
  ----------------------------
  - La liste est gardee par le noyau, pour toutes les sessions DOS
    (machine virtuelle V86 de OS2KRNL) : KrnTaskCtl 90 la lit (rend
    bit 0 /X:ON, bit 1 /PATH:ON, bit 2 liste non vide), KrnTaskCtl 91 la
    change (P1 : nouvelle liste ASCIIZ, 0 inchangee ; P2 bit 8 : changer
    /X, bit 9 : changer /PATH).
  - Le noyau s'en sert dans le traitement de l'INT 21h des sessions DOS :
    ouverture (3Dh), et avec /X, execution (4Bh) et recherche (4Eh).
  - La meme commande existe dans l'interpreteur COMMAND.COM interne des
    sessions DOS (APPEND tape dans une fenetre DOS).
  - Les programmes OS/2 n'utilisent pas APPEND : pour eux, c'est DPATH
    (commande de CMD.EXE et variable DPATH de CONFIG.SYS).
}

Program Append;

{$R-,S-,I-}

Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function SetEnvironmentVariableA(N, V : LongInt) : LongInt; External 'DOSCALLS';

Var
  Buf    : Array[0..319] Of Char;
  Flags, Chg, I, R : LongInt;
  S, U, List : String;
  NewList, SetE : Boolean;

Function UpStr(S : String) : String;
Var I : Integer;
Begin
  For I := 1 To Length(S) Do
    If (S[I] >= 'a') And (S[I] <= 'z') Then S[I] := Chr(Ord(S[I]) - 32);
  UpStr := S;
End;

Procedure PutEnv(Name, Value : String);
Var N, V : Array[0..255] Of Char; K : Integer;
Begin
  For K := 1 To Length(Name) Do N[K - 1] := Name[K];
  N[Length(Name)] := #0;
  For K := 1 To Length(Value) Do V[K - 1] := Value[K];
  V[Length(Value)] := #0;
  If Value = '' Then SetEnvironmentVariableA(LongInt(@N), 0)
  Else SetEnvironmentVariableA(LongInt(@N), LongInt(@V));
End;

Procedure Help;
Begin
  WriteLn('APPEND   Cette commande permet aux programmes DOS d''ouvrir des fichiers de');
  WriteLn('         donn'#130'es situ'#130's dans les r'#130'pertoires indiqu'#130's comme s''ils se');
  WriteLn('         trouvaient dans le r'#130'pertoire courant.');
  WriteLn;
  WriteLn('Syntaxe : APPEND [[lecteur:]chemin[;...]] [/X[:ON|:OFF]] [/PATH:ON|/PATH:OFF] [/E]');
  WriteLn('          APPEND ;');
  WriteLn;
  WriteLn('  [lecteur:]chemin  R'#130'pertoire '#133' ajouter '#133' la recherche.');
  WriteLn('  ;                 Vide la liste des r'#130'pertoires.');
  WriteLn('  /X:ON (ou /X)     Recherche aussi pour l''ex'#130'cution des programmes et la');
  WriteLn('                    recherche de fichiers.');
  WriteLn('  /X:OFF            Recherche seulement '#133' l''ouverture des fichiers.');
  WriteLn('  /PATH:ON          Recherche m'#136'me si le nom contient une unit'#130' ou un chemin.');
  WriteLn('  /PATH:OFF         Pas de recherche si le nom contient une unit'#130' ou un chemin.');
  WriteLn('  /E                Garde aussi la liste dans la variable d''environnement APPEND.');
  WriteLn;
  WriteLn('Sans param'#138'tre, APPEND affiche la liste en vigueur.');
End;

BEGIN
  Chg := 0; NewList := False; SetE := False; List := '';
  For I := 1 To ParamCount Do
  Begin
    S := ParamStr(I);
    U := UpStr(S);
    If (U = '/?') Or (U = '-H') Or (U = '--HELP') Then
    Begin
      Help;
      Halt(0);
    End
    Else If (U = '/X') Or (U = '/X:ON') Then Chg := Chg Or $101
    Else If U = '/X:OFF' Then Chg := (Chg And Not 1) Or $100
    Else If U = '/PATH:ON' Then Chg := Chg Or $202
    Else If U = '/PATH:OFF' Then Chg := (Chg And Not 2) Or $200
    Else If U = '/E' Then SetE := True
    Else If Copy(U, 1, 1) = '/' Then
    Begin
      WriteLn('SYS1003: Param'#138'tre incorrect : ', S);
      Halt(1);
    End
    Else
    Begin
      { chemins (peuvent aussi etre separes par des espaces) }
      NewList := True;
      If U <> ';' Then
      Begin
        If (List <> '') And (List[Length(List)] <> ';') Then List := List + ';';
        List := List + U;
      End;
    End;
  End;
  While (List <> '') And (List[Length(List)] = ';') Do List := Copy(List, 1, Length(List) - 1);
  While (List <> '') And (List[1] = ';') Do List := Copy(List, 2, 255);

  If NewList Or (Chg <> 0) Then
  Begin
    If NewList Then
    Begin
      For I := 1 To Length(List) Do Buf[I - 1] := List[I];
      Buf[Length(List)] := #0;
      R := KTaskCtl(91, LongInt(@Buf), Chg, 0);
    End
    Else R := KTaskCtl(91, 0, Chg, 0);
    If R = 0 Then
    Begin
      WriteLn('SYS0001: Le noyau ne g'#138're pas APPEND.');
      Halt(1);
    End;
  End;

  For I := 0 To High(Buf) Do Buf[I] := #0;
  Flags := KTaskCtl(90, LongInt(@Buf), SizeOf(Buf) - 1, 0);
  List := '';
  I := 0;
  While (Buf[I] <> #0) And (Length(List) < 255) Do
  Begin
    List := List + Buf[I];
    Inc(I);
  End;
  { /E : la variable APPEND suit la liste (deja associee : mise a jour) }
  If SetE Or (NewList And (GetEnv('APPEND') <> '')) Then PutEnv('APPEND', List);

  If Not NewList And (Chg = 0) And Not SetE Then
  Begin
    If List = '' Then WriteLn('Aucun chemin APPEND')
    Else WriteLn('APPEND=', List);
    Write('  /X:');
    If (Flags And 1) <> 0 Then Write('ON') Else Write('OFF');
    Write('  /PATH:');
    If (Flags And 2) <> 0 Then WriteLn('ON') Else WriteLn('OFF');
  End;
END.

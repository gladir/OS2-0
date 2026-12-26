{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: KEYS - rappel et edition des commandes deja tapees
  (historique de l'editeur de ligne).
}

{ KEYS [ON | OFF | LIST]

  L'editeur de ligne de la console est dans le noyau (OS2KRNL, partie 6,
  ReadLine) : il sert CMD.EXE et tout programme en mode texte qui lit
  une ligne. Il garde les 64 dernieres lignes tapees (16 avant la
  demande 234 ; HISTORY de CMD.EXE les affiche) ; KEYS le regle par
  KrnTaskCtl 99 (etat : 0 OFF, 1 ON, autre valeur : lire) et lit les
  lignes par KrnTaskCtl 98 (nombre de lignes ; ligne n en P2).

    KEYS ON    les fleches haut et bas rappellent les commandes deja
               tapees (par defaut) ; gauche, droite, Debut, Fin, Suppr,
               Retour arriere et Echap editent la ligne
    KEYS OFF   pas de rappel (l'historique est vide) ; F3 redonne
               toujours la derniere ligne
    KEYS LIST  les commandes gardees, de la plus ancienne a la plus
               recente
    KEYS       l'etat actuel (ON ou OFF)

  Une meme ligne tapee deux fois de suite n'est gardee qu'une fois. }

Program Keys;

{$R-,S-,I-}

Var
 A:String;
 B:Array[0..259]of Char;
 N,I,K,R:LongInt;
 S:String;

{$IFDEF OS2PC}
Function KTaskCtl(Op,P1,P2,P3:LongInt):LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
{$ELSE}
Function KTaskCtl(Op,P1,P2,P3:LongInt):LongInt;Begin KTaskCtl:=0;End;
{$ENDIF}

Function StrToUpper(S:String):String;
Var
 J:Integer;
Begin
 For J:=1 to Length(S)do S[J]:=UpCase(S[J]);
 StrToUpper:=S;
End;

BEGIN
 A:=StrToUpper(ParamStr(1));
 If(A='/?')or(A='-?')or(A='--HELP')Then Begin
  WriteLn('KEYS : Cette commande permet de rappeler et d''editer les commandes d'#130'j'#133);
  WriteLn('       tap'#130'es (fl'#138'ches haut et bas).');
  WriteLn;
  WriteLn('Syntaxe : KEYS [ON | OFF | LIST]');
  WriteLn;
  WriteLn('  ON    active le rappel des commandes (par d'#130'faut)');
  WriteLn('  OFF   d'#130'sactive le rappel des commandes');
  WriteLn('  LIST  affiche les commandes gard'#130'es');
  WriteLn('Sans param'#138'tre, l'''#130'tat actuel est affich'#130'.');
  Halt(0);
 End;
 If A=''Then Begin
  If KTaskCtl(99,-1,0,0)=1Then WriteLn('KEYS est ON.')
                          Else WriteLn('KEYS est OFF.');
 End
  Else
 If A='ON'Then R:=KTaskCtl(99,1,0,0)
  Else
 If A='OFF'Then R:=KTaskCtl(99,0,0,0)
  Else
 If A='LIST'Then Begin
  If KTaskCtl(99,-1,0,0)<>1Then Begin
   WriteLn('KEYS est OFF : aucune commande n''est gard'#130'e.');
   Halt(0);
  End;
  N:=KTaskCtl(98,-1,0,0);
  { la ligne KEYS LIST elle-meme est deja gardee : elle est la derniere }
  For I:=0 to N-1 do Begin
   For K:=0 to 259 do B[K]:=#0;
   R:=KTaskCtl(98,I,LongInt(@B),256);
   S:='';K:=0;
   While(K<255)and(B[K]<>#0)do Begin
    S:=S+B[K];
    Inc(K);
   End;
   WriteLn(I+1:3,'  ',S);
  End;
 End
  Else
 Begin
  WriteLn('SYS1003: La syntaxe de la commande n''est pas correcte.');
  WriteLn('Syntaxe : KEYS [ON | OFF | LIST]');
  Halt(1);
 End;
END.

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SHUTDOWN - fermer l'ordinateur (arret, redemarrage,
  fermeture de la session) depuis la ligne de commande, avec delai,
  annulation et message.
}

{ SHUTDOWN [/S | /R | /L | /A | /W] [/T:n | heure] [/F] [/Y] [/C "texte"]

  Sans parametre, SHUTDOWN demande "Voulez-vous fermer l'ordinateur
  (O/N) ?" et n'arrete l'ordinateur que sur O (ou Y, pour l'anglais) ;
  toute autre reponse (N, Echap...) annule (code de sortie 1).

  Actions (une seule) :
    /S  -h  -P  --halt  --poweroff  arreter l'ordinateur (hors tension)
    /R  -r  --reboot                redemarrer l'ordinateur
    /L  --logoff                    fermer la session : les programmes
                                    ouverts sont arretes (sauf le bureau,
                                    le LaunchPad et SHUTDOWN lui-meme),
                                    comme "Fermer la session" de la boite
                                    Ctrl+Alt+Suppr du bureau
    /A  -c  --cancel                annuler un arret programme (/T) par un
                                    autre SHUTDOWN, dans une autre fenetre
    /W  -w                          ecrire seulement les fichiers sur les
                                    disques (vider les tampons), sans
                                    arreter
  Options :
    /T:n  /T n  -t n   delai de n secondes (0 a 86400) avant l'action
    now                tout de suite (comme -t 0)
    +m                 dans m minutes (convention de shutdown d'Unix)
    hh:mm              a l'heure indiquee (aujourd'hui, sinon demain)
    /F  -f  --force    forcer : pas de confirmation, et le compte a rebours
                       ne s'annule plus au clavier (seulement par /A)
    /Y  /Q  -y         ne pas demander de confirmation
    /C "texte"         message affiche avant l'action (/C:"texte" aussi)
    /?  /H  --help     aide

  Une action explicite (/S, /R, /L) s'execute sans confirmation, comme le
  shutdown de Windows ; seule la forme sans action (SHUTDOWN, SHUTDOWN
  /T:30...) demande confirmation, sauf avec /Y ou /F.

  Le meme chemin que l'objet Arret du bureau (PMSHELL, procedure
  Shutdown) : DosShutdown(0) ecrit les fichiers ouverts du processus, puis
  le noyau vide les tampons de tous les volumes (FlushAllVolumes) et coupe
  l'alimentation par l'ACPI, etat S5 (KrnDiskCtl 16) ; s'il ne le peut
  pas, il rend la main et SHUTDOWN indique que l'ordinateur peut etre
  eteint. Le redemarrage passe par KrnDiskCtl 9 (vidage, puis commande
  FEh du controleur clavier, puis remise a zero du processeur). Les
  programmes ne recoivent pas de message de fermeture (OS2-Zero n'en
  envoie pas, avec ou sans /F) : ce sont les tampons du noyau qui sont
  ecrits.

  Compte a rebours (/T) : la ligne indique les secondes restantes ; Echap
  (ou A) annule, sauf avec /F. Un arret programme est decrit dans la
  memoire partagee nommee \SHAREMEM\SHUTDOWN (action, echeance, message,
  battement de coeur mis a jour plusieurs fois par seconde) : SHUTDOWN /A,
  lance d'une autre fenetre, y leve le drapeau d'annulation ; un
  battement de plus de 3 secondes veut dire que le SHUTDOWN qui attendait
  n'existe plus (fenetre fermee, Ctrl+C). Un seul arret programme a la
  fois.

  Langue : francais ; anglais si SET LANGUAGE=EN (comme les autres
  commandes).

  Codes de sortie : 0 fait, 1 annule ou impossible, 2 parametre
  incorrect. }

Program Shutdown;

{$R-,S-,I-}

Uses Crt,DOS;

Const
 PAG_READ=1;
 PAG_WRITE=2;
 PAG_COMMIT=$10;
 QSV_MS_COUNT=14;
 ShmMagic=$54554853;    { 'SHUT' }
 ShmName:String[24]='\SHAREMEM\SHUTDOWN'#0;

 ActNone=0;
 ActHalt=1;
 ActReboot=2;
 ActLogoff=3;
 ActCancel=4;
 ActFlush=5;

Type
 TShm=Record
  Magic:LongInt;
  Action:LongInt;
  Deadline:LongInt;
  Heart:LongInt;
  Cancel:LongInt;
  Comment:String[127];
 End;
 PShm=^TShm;

Var
 Language:(_French,_English,_Germany,_Italian,_Spain);
 TmpLanguage:String;
 Action,Delay0,I,Code,V:LongInt;
 HasDelay,Force,NoConfirm:Boolean;
 Comment,A,U:String;
 Shm:PShm;

Function DosShutdown(Reserved:LongInt):LongInt; External 'DOSCALLS';
Function KDiskCtl(Op,P1,P2:LongInt):LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
Function KTaskCtl(Op,P1,P2,P3:LongInt):LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function DosAllocSharedMem(PPb,PName,Cb,Flag:LongInt):LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb,PName,Flag:LongInt):LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(IStart,ILast,PBuf,CbBuf:LongInt):LongInt; External 'DOSCALLS';

Function StrToUpper(S:String):String;
Var
 J:Integer;
Begin
 For J:=1 to Length(S)do If S[J] in['a'..'z']Then S[J]:=Chr(Ord(S[J])-32);
 StrToUpper:=S;
End;

Function IStr(N:LongInt):String;
Var
 S:String;
Begin
 Str(N,S);
 IStr:=S;
End;

{ texte selon la langue (francais par defaut) }
Function M(Fr,En:String):String;
Begin
 If Language=_English Then M:=En Else M:=Fr;
End;

{ millisecondes depuis le demarrage }
Function MsCount:LongInt;
Var
 T:LongInt;
Begin
 T:=0;
 If DosQuerySysInfo(QSV_MS_COUNT,QSV_MS_COUNT,LongInt(@T),4)<>0 Then T:=0;
 MsCount:=T;
End;

{ memoire partagee de l'arret programme (Creer : la creer si besoin) }
Function OpenShm(Creer:Boolean):Boolean;
Var
 P:LongInt;
Begin
 OpenShm:=False;
 Shm:=Nil;
 P:=0;
 If DosGetNamedSharedMem(LongInt(@P),LongInt(@ShmName[1]),PAG_READ or PAG_WRITE)<>0 Then Begin
  If Not Creer Then Exit;
  P:=0;
  If DosAllocSharedMem(LongInt(@P),LongInt(@ShmName[1]),4096,PAG_READ or PAG_WRITE or PAG_COMMIT)<>0 Then Exit;
  If P=0 Then Exit;
  Shm:=PShm(P);
  Shm^.Magic:=ShmMagic;
  Shm^.Action:=ActNone;
  Shm^.Deadline:=0;
  Shm^.Heart:=0;
  Shm^.Cancel:=0;
  Shm^.Comment:='';
 End;
 If P=0 Then Exit;
 Shm:=PShm(P);
 If Shm^.Magic<>ShmMagic Then Begin
  Shm^.Magic:=ShmMagic;
  Shm^.Action:=ActNone;
  Shm^.Heart:=0;
  Shm^.Cancel:=0;
  Shm^.Comment:='';
 End;
 OpenShm:=True;
End;

{ un SHUTDOWN attend-il deja (battement de moins de 3 secondes) ? }
Function Pending:Boolean;
Begin
 Pending:=False;
 If Shm=Nil Then Exit;
 If Shm^.Action=ActNone Then Exit;
 If Abs(MsCount-Shm^.Heart)>3000 Then Exit;
 Pending:=True;
End;

Function ActName(Act:LongInt):String;
Begin
 Case Act of
  ActReboot:ActName:=M('le red'#130'marrage','the restart');
  ActLogoff:ActName:=M('la fermeture de la session','the log off');
  ActFlush:ActName:=M('l'''#130'criture des fichiers','the file flush');
  Else ActName:=M('l''arr'#136't','the shutdown');
 End;
End;

{ meme nom, avec une majuscule (debut de phrase) }
Function ActTitle(Act:LongInt):String;
Var
 S:String;
Begin
 S:=ActName(Act);
 S[1]:=UpCase(S[1]);
 ActTitle:=S;
End;

Procedure Help;
Begin
 If Language=_English Then Begin
  WriteLn('SHUTDOWN : This command shuts down or restarts the computer.');
  WriteLn;
  WriteLn('Syntax : SHUTDOWN [/S | /R | /L | /A | /W] [/T:n | now | +m | hh:mm]');
  WriteLn('                  [/F] [/Y] [/C "text"]');
  WriteLn;
  WriteLn('  (none)  Ask "Do you want to shut down the computer (Y/N) ?"');
  WriteLn('  /S  -h  Shut down the computer (power off)');
  WriteLn('  /R  -r  Restart the computer');
  WriteLn('  /L      Log off: close the running programs (not the desktop)');
  WriteLn('  /A  -c  Abort a shutdown scheduled by another SHUTDOWN /T');
  WriteLn('  /W  -w  Only write the files to the disks (flush the buffers)');
  WriteLn('  /T:n    Wait n seconds (0 to 86400) before the action; Esc aborts');
  WriteLn('  now     At once          +m  In m minutes      hh:mm  At that time');
  WriteLn('  /F      Force: no confirmation, the countdown ignores the keyboard');
  WriteLn('  /Y  /Q  Do not ask for confirmation');
  WriteLn('  /C "x"  Message displayed before the action');
  WriteLn('  /?      This help');
  WriteLn;
  WriteLn('Files are written to the disks first (DosShutdown, kernel buffers),');
  WriteLn('then the power is switched off by ACPI (S5), as the desktop Shutdown.');
  Exit;
 End;
 WriteLn('SHUTDOWN : Cette commande permet de fermer l''ordinateur.');
 WriteLn;
 WriteLn('Syntaxe : SHUTDOWN [/S | /R | /L | /A | /W] [/T:n | now | +m | hh:mm]');
 WriteLn('                   [/F] [/Y] [/C "texte"]');
 WriteLn;
 WriteLn('  (aucun) Demander "Voulez-vous fermer l''ordinateur (O/N) ?"');
 WriteLn('  /S  -h  Arr'#136'ter l''ordinateur (mise hors tension)');
 WriteLn('  /R  -r  Red'#130'marrer l''ordinateur');
 WriteLn('  /L      Fermer la session : arr'#136'ter les programmes (pas le bureau)');
 WriteLn('  /A  -c  Annuler un arr'#136't programm'#130' par un autre SHUTDOWN /T');
 WriteLn('  /W  -w  '#144'crire seulement les fichiers sur les disques (tampons)');
 WriteLn('  /T:n    Attendre n secondes (0 '#133' 86400) avant l''action ; '#144'chap annule');
 WriteLn('  now     Tout de suite    +m  Dans m minutes    hh:mm  '#133' cette heure');
 WriteLn('  /F      Forcer : pas de confirmation, compte '#133' rebours sans clavier');
 WriteLn('  /Y  /Q  Ne pas demander de confirmation');
 WriteLn('  /C "x"  Message affich'#130' avant l''action');
 WriteLn('  /?      Cette aide');
 WriteLn;
 WriteLn('Les fichiers sont d''abord '#130'crits sur les disques (DosShutdown, tampons');
 WriteLn('du noyau), puis l''alimentation est coup'#130'e par l''ACPI (S5), comme');
 WriteLn('l''objet Arr'#136't du bureau.');
End;

Procedure BadParam(S:String);
Begin
 WriteLn(M('Param'#138'tre invalide : ','Invalid parameter: '),S);
 WriteLn(M('SHUTDOWN /? affiche l''aide.','SHUTDOWN /? displays the help.'));
 Halt(2);
End;

{ "hh:mm" -> secondes d'attente (aujourd'hui, sinon demain) ; -1 si ce
  n'est pas une heure }
Function UntilTime(S:String):LongInt;
Var
 P,H,Mi,C1,C2:LongInt;
 Hr,Mn,Sc,Cs:Word;
 Now0,Tg:LongInt;
Begin
 UntilTime:=-1;
 P:=Pos(':',S);
 If(P<2)or(P>3)Then Exit;
 Val(Copy(S,1,P-1),H,C1);
 Val(Copy(S,P+1,255),Mi,C2);
 If(C1<>0)or(C2<>0)or(Length(S)-P<>2)Then Exit;
 If(H<0)or(H>23)or(Mi<0)or(Mi>59)Then Exit;
 GetTime(Hr,Mn,Sc,Cs);
 Now0:=LongInt(Hr)*3600+LongInt(Mn)*60+Sc;
 Tg:=H*3600+Mi*60;
 Tg:=Tg-Now0;
 If Tg<0 Then Tg:=Tg+86400;
 UntilTime:=Tg;
End;

Procedure SetAction(Act:LongInt;S:String);
Begin
 If(Action<>ActNone)and(Action<>Act)Then BadParam(S);
 Action:=Act;
End;

Procedure SetDelay(S,Orig:String);
Begin
 Val(S,V,Code);
 If(S='')or(Code<>0)or(V<0)or(V>86400)Then BadParam(Orig);
 Delay0:=V;
 HasDelay:=True;
End;

{ confirmation : True sur O (ou Y) }
Function Confirm:Boolean;
Var
 C:Char;
Begin
 Write(M('Voulez-vous fermer l''ordinateur (O/N) ? ',
         'Do you want to shut down the computer (Y/N) ? '));
 Repeat
  C:=ReadKey;
  If C=#0 Then Begin
   ReadKey;
   C:=' ';
  End;
  C:=UpCase(C);
 Until C in['O','Y','N',#27,#13,#3];
 If C in['O','Y']Then Begin
  WriteLn(M('Oui','Yes'));
  Confirm:=True;
 End
  Else
 Begin
  WriteLn(M('Non','No'));
  Confirm:=False;
 End;
End;

{ compte a rebours ; False s'il est annule (clavier ou SHUTDOWN /A) }
Function CountDown(Secs:LongInt):Boolean;
Var
 Deadline,Now0,Left,Shown:LongInt;
 C:Char;
 Have:Boolean;
Begin
 CountDown:=False;
 Have:=OpenShm(True);
 If Have and Pending Then Begin
  WriteLn(M('Un SHUTDOWN est d'#130'j'#133' en attente (','A SHUTDOWN is already waiting ('),ActName(Shm^.Action),
          M(') : SHUTDOWN /A pour l''annuler.','): SHUTDOWN /A aborts it.'));
  Exit;
 End;
 Deadline:=MsCount+Secs*1000;
 If Have Then Begin
  Shm^.Cancel:=0;
  Shm^.Deadline:=Deadline;
  Shm^.Heart:=MsCount;
  Shm^.Comment:=Copy(Comment,1,127);
  Shm^.Action:=Action;
 End;
 Shown:=-1;
 Repeat
  Now0:=MsCount;
  Left:=(Deadline-Now0+999) Div 1000;
  If Left<0 Then Left:=0;
  If Left<>Shown Then Begin
   Shown:=Left;
   If Force Then
    Write(#13,ActTitle(Action),M(' commence dans ',' starts in '),Left,' s.     ')
   Else
    Write(#13,ActTitle(Action),M(' commence dans ',' starts in '),Left,M(' s (','s ('),
          M(#144'chap : annuler','Esc: abort'),').     ');
  End;
  If Have Then Begin
   Shm^.Heart:=MsCount;
   If Shm^.Cancel<>0 Then Begin
    WriteLn;
    WriteLn(M('Annul'#130' par SHUTDOWN /A : ','Aborted by SHUTDOWN /A: '),ActName(Action),
            M(' n''aura pas lieu.',' will not take place.'));
    Shm^.Action:=ActNone;
    Shm^.Cancel:=0;
    Exit;
   End;
  End;
  If(Not Force)and KeyPressed Then Begin
   C:=ReadKey;
   If C=#0 Then ReadKey
   Else If(C=#27)or(UpCase(C)='A')or(C=#3)Then Begin
    WriteLn;
    WriteLn(M('Annul'#130' : ','Aborted: '),ActName(Action),M(' n''aura pas lieu.',' will not take place.'));
    If Have Then Shm^.Action:=ActNone;
    Exit;
   End;
  End;
  If Left>0 Then Delay(100);
 Until Left<=0;
 WriteLn;
 If Have Then Shm^.Action:=ActNone;
 CountDown:=True;
End;

{ annuler l'arret programme par un autre SHUTDOWN }
Procedure DoCancel;
Begin
 If Not OpenShm(False)Then Begin
  WriteLn(M('Aucun arr'#136't n''est programm'#130'.','No shutdown is scheduled.'));
  Halt(1);
 End;
 If Not Pending Then Begin
  WriteLn(M('Aucun arr'#136't n''est programm'#130'.','No shutdown is scheduled.'));
  Halt(1);
 End;
 Shm^.Cancel:=1;
 WriteLn(M('Annul'#130' : ','Aborted: '),ActName(Shm^.Action),
         M(' n''aura pas lieu.',' will not take place.'));
 Halt(0);
End;

{ ecrire les fichiers : ceux du processus (DosShutdown) puis les tampons
  de tous les volumes (noyau) }
Procedure FlushAll;
Begin
 WriteLn(M(#144'criture des fichiers sur les disques...','Writing the files to the disks...'));
 DosShutdown(0);
 KDiskCtl(8,0,0);
End;

{ fermer la session : comme Logoff de PMSHELL (boite Ctrl+Alt+Suppr) }
Procedure DoLogoff;
Var
 K,N,Me,Parent:LongInt;
 PB:Array[0..63]of LongInt;
 Nm:String;

 Function PbName:String;
 Var
  S:String;
  J:Integer;
  B:Array[0..63]of Char;
 Begin
  Move(PB[8],B,64);
  S:='';J:=0;
  While(J<63)and(B[J]<>#0)do Begin
   S:=S+B[J];
   Inc(J);
  End;
  PbName:=StrToUpper(S);
 End;

Begin
 Me:=0;Parent:=0;
 For K:=0 to 63 do If KTaskCtl(35,K,LongInt(@PB),0)=1 Then
  If(PB[6]and 8)<>0 Then Begin
   Me:=PB[0];
   Parent:=PB[1];
  End;
 WriteLn(M('Fermeture de la session : arr'#136't des programmes ouverts...',
           'Logging off: closing the running programs...'));
 N:=0;
 For K:=0 to 63 do If KTaskCtl(35,K,LongInt(@PB),0)=1 Then
  If((PB[6]and 8)=0)and(PB[0]<>Me)and(PB[0]<>Parent)Then Begin
   Nm:=PbName;
   If(Pos('PMSHELL',Nm)=0)and(Pos('LAUNCHPD',Nm)=0)Then Begin
    KTaskCtl(5,PB[0],1,0);
    Inc(N);
   End;
  End;
 WriteLn(M('Programmes arr'#136't'#130's : ','Programs closed: '),N+Ord(Parent<>0));
 { l'interpreteur qui a lance SHUTDOWN est arrete en dernier }
 If Parent<>0 Then Begin
  For K:=0 to 63 do If KTaskCtl(35,K,LongInt(@PB),0)=1 Then
   If PB[0]=Parent Then Begin
    Nm:=PbName;
    If(Pos('PMSHELL',Nm)=0)and(Pos('LAUNCHPD',Nm)=0)Then KTaskCtl(5,Parent,1,0);
   End;
 End;
 Halt(0);
End;

Procedure DoHalt;
Begin
 FlushAll;
 WriteLn(M('Arr'#136't du syst'#138'me.','The system is shutting down.'));
 Delay(500);
 KDiskCtl(16,0,0);
 { l'alimentation n'a pas pu etre coupee : les fichiers sont ecrits }
 WriteLn(M('L''arr'#136't est termin'#130' : vous pouvez mettre l''ordinateur hors tension,',
           'Shutdown is complete: you can now switch the computer off,'));
 WriteLn(M('ou appuyer sur Ctrl+Alt+Suppr pour red'#130'marrer.',
           'or press Ctrl+Alt+Del to restart.'));
 Halt(1);
End;

Procedure DoReboot;
Begin
 FlushAll;
 WriteLn(M('Red'#130'marrage du syst'#138'me.','The system is restarting.'));
 Delay(300);
 KDiskCtl(9,0,0);
 WriteLn(M('Le red'#130'marrage a '#130'chou'#130'.','The restart failed.'));
 Halt(1);
End;

BEGIN
 Language:=_French;
 TmpLanguage:=GetEnv('LANGUAGE');
 If TmpLanguage<>''Then Begin
  If TmpLanguage[1]='"'Then TmpLanguage:=Copy(TmpLanguage,2,255);
  If StrToUpper(Copy(TmpLanguage,1,2))='EN'Then Language:=_English;
 End;
 Action:=ActNone;Delay0:=0;HasDelay:=False;
 Force:=False;NoConfirm:=False;Comment:='';
 I:=1;
 While I<=ParamCount do Begin
  A:=ParamStr(I);
  U:=StrToUpper(A);
  If(U='/?')or(U='/H')or(U='--HELP')or(U='-?')Then Begin
   Help;
   Halt(0);
  End
  Else If(U='/S')or(U='-S')or(A='-h')or(A='-H')or(A='-P')or(U='--HALT')or(U='--POWEROFF')Then SetAction(ActHalt,A)
  Else If(U='/R')or(A='-r')or(U='--REBOOT')Then SetAction(ActReboot,A)
  Else If(U='/L')or(U='--LOGOFF')Then SetAction(ActLogoff,A)
  Else If(U='/A')or(A='-c')or(U='--CANCEL')Then SetAction(ActCancel,A)
  Else If(U='/W')or(A='-w')Then SetAction(ActFlush,A)
  Else If(U='/F')or(A='-f')or(U='--FORCE')Then Force:=True
  Else If(U='/Y')or(U='/Q')or(A='-y')Then NoConfirm:=True
  Else If U='NOW'Then Begin
   Delay0:=0;
   HasDelay:=True;
  End
  Else If(U='/T')or(A='-t')Then Begin
   Inc(I);
   If I>ParamCount Then BadParam(A);
   SetDelay(ParamStr(I),A+' '+ParamStr(I));
  End
  Else If(Copy(U,1,3)='/T:')Then SetDelay(Copy(A,4,255),A)
  Else If(Length(A)>1)and(A[1]='+')Then Begin
   Val(Copy(A,2,255),V,Code);
   If(Code<>0)or(V<0)or(V>1440)Then BadParam(A);
   Delay0:=V*60;
   HasDelay:=True;
  End
  Else If(U='/C')Then Begin
   Inc(I);
   If I>ParamCount Then BadParam(A);
   Comment:=ParamStr(I);
  End
  Else If(Copy(U,1,3)='/C:')Then Comment:=Copy(A,4,255)
  Else If(U='/M')or(Copy(U,1,3)='/M:')or(Copy(A,1,2)='\\')Then Begin
   WriteLn(M('La fermeture d''un autre ordinateur (/M) n''est pas prise en charge.',
             'Shutting down another computer (/M) is not supported.'));
   Halt(1);
  End
  Else If UntilTime(A)>=0 Then Begin
   Delay0:=UntilTime(A);
   HasDelay:=True;
  End
  Else BadParam(A);
  Inc(I);
 End;
 { guillemets laisses par la ligne de commande }
 If(Length(Comment)>1)and(Comment[1]='"')and(Comment[Length(Comment)]='"')Then
  Comment:=Copy(Comment,2,Length(Comment)-2);
 If Action=ActCancel Then DoCancel;
 If Action=ActNone Then Begin
  Action:=ActHalt;
  If Not(NoConfirm or Force)Then Begin
   If Not Confirm Then Begin
    WriteLn(M('L''ordinateur n''est pas arr'#136't'#130'.','The computer is not shut down.'));
    Halt(1);
   End;
  End;
 End;
 If Comment<>''Then WriteLn(M('Message : ','Message: '),Comment);
 If HasDelay and(Delay0>0)Then Begin
  If Not CountDown(Delay0)Then Halt(1);
 End
  Else
 Begin
  { refuser si un autre SHUTDOWN attend deja }
  If OpenShm(False)Then If Pending and(Action<>ActFlush)Then Begin
   WriteLn(M('Un SHUTDOWN est d'#130'j'#133' en attente (','A SHUTDOWN is already waiting ('),ActName(Shm^.Action),
           M(') : SHUTDOWN /A pour l''annuler.','): SHUTDOWN /A aborts it.'));
   Halt(1);
  End;
 End;
 Case Action of
  ActReboot:DoReboot;
  ActLogoff:DoLogoff;
  ActFlush:Begin
   FlushAll;
   WriteLn(M('Les fichiers sont '#130'crits ; l''ordinateur n''est pas arr'#136't'#130'.',
             'The files are written; the computer is not shut down.'));
   Halt(0);
  End;
  Else DoHalt;
 End;
END.

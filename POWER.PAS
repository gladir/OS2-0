{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: POWER - fixer ou demander les parametres d'economiseur
  d'energie du systeme d'exploitation. Portage de POWER.PAS de MSDOS-0
  (https://github.com/gladir/MSDOS-0, 2023, Turbo Pascal 7).
}

{ POWER [ADV:MAX|ADV:MIN|ADV:OFF|ADV:REG|ADV:STD] [/?]

  Memes parametres que POWER.PAS de MSDOS-0 :
    ADV:MAX  utiliser au maximum l'alimentation, sans economiser
    ADV:MIN  utiliser au minimum l'alimentation
    ADV:OFF  eteindre l'ordinateur
    ADV:REG  alimentation selon les demandes des applications (defaut)
    ADV:STD  gestion propre au materiel (APM)
    /?  --help  -h  /h  /H  aide
  Plusieurs parametres peuvent se suivre (traites dans l'ordre) ; un
  parametre inconnu affiche "Parametre inconnu ...!" et arrete POWER.
  Les messages de l'aide sont ceux de l'original.

  Ce que fait l'original (MSDOS-0) : il appelle le BIOS APM par
  l'interruption 15h (5301h connexion de l'interface en mode reel, 530Eh
  pilote APM 1.1, 5308h activer la gestion, puis 5307h "fixer l'etat") :
  etat 0 (pret) pour ADV:MAX, ADV:REG et ADV:STD, etat 2 (suspension)
  pour ADV:MIN, etat 3 (hors tension) pour ADV:OFF.

  Ce que fait le portage sous OS2-Zero : le noyau tourne en mode protege
  32 bits et n'appelle jamais le BIOS APM (l'interruption 15h n'existe
  que dans la machine DOS virtuelle, ou elle n'atteint pas le materiel).
  Le reglage est garde par le noyau (KrnDiskCtl 40, PwrCtl), jusqu'au
  redemarrage, et partage avec l'objet "Gestion de l'alimentation" du
  dossier Configuration du systeme (les deux disent toujours la meme
  chose) :
    - ADV:REG (defaut) et ADV:STD : le processeur est arrete (instruction
      HLT, dans Idle) des que toutes les taches attendent ; l'ecran
      s'eteint apres le delai choisi dans l'objet (jamais par defaut) ;
      STD : il n'y a pas de pilote APM, la gestion est celle du noyau ;
    - ADV:MIN : comme REG, et l'ecran s'eteint apres 5 minutes sans
      clavier ni souris si aucun delai n'est choisi ; il n'y a pas de mise
      en veille (suspension APM, etat 2) : l'ordinateur n'est pas
      suspendu, POWER le dit ;
    - ADV:MAX : le processeur n'est plus jamais arrete au repos et l'ecran
      ne s'eteint pas : aucune economie (temps de repos a 0 %) ;
    - ADV:OFF : vraie mise hors tension, par le meme chemin que l'objet
      Arret du bureau et la commande SHUTDOWN : DosShutdown(0) ecrit les
      fichiers, puis le noyau vide les tampons de tous les volumes et
      coupe l'alimentation par l'ACPI, etat S5 (KrnDiskCtl 16) ; si c'est
      impossible, POWER indique que l'ordinateur peut etre eteint.
  POWER sans parametre (l'original ne faisait rien) affiche l'etat, comme
  le POWER de MS-DOS 6 : reglage, economie d'energie active ou non, temps
  de repos du processeur mesure sur une seconde (tops de la minuterie a
  100 Hz passes processeur arrete), extinction de l'ecran, APM (absent),
  ce que declarent les tables ACPI (revision, constructeur, mode ACPI,
  batterie, mise hors tension S5). }

Program POWER;

{$R-,S-,I-}

Uses Crt;

Type
 TPwrInfo=Array[0..31]of LongInt;

Var
 I:Integer;
 S:String;
 Info:TPwrInfo;

Function DosShutdown(Reserved:LongInt):LongInt; External 'DOSCALLS';
Function KDiskCtl(Op,P1,P2:LongInt):LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';

Function StrToUpper(S:String):String;
Var
 I:Byte;
Begin
 For I:=1 to Length(S)do Begin
  If S[I] in['a'..'z']Then S[I]:=Chr(Ord(S[I])-32);
 End;
 StrToUpper:=S;
End;

{ etat de la gestion de l'alimentation (noyau, KrnDiskCtl 40) ; False si
  le noyau ne la connait pas }
Function GetInfo(Var B:TPwrInfo):Boolean;
Var
 K:Integer;
Begin
 For K:=0 to 31 do B[K]:=-1;
 GetInfo:=(KDiskCtl(40,0,LongInt(@B))=0)and(B[0]>=0)and(B[0]<=3);
End;

Function ModeName(M:LongInt):String;
Begin
 Case M of
  1:ModeName:='MAX';
  2:ModeName:='MIN';
  3:ModeName:='STD';
  Else ModeName:='REG';
 End;
End;

Function OemName(Var B:TPwrInfo):String;
Var
 C:Array[0..7]of Char;
 S:String;
 K:Integer;
Begin
 Move(B[12],C,8);
 S:='';
 For K:=0 to 5 do If C[K]>=' 'Then S:=S+C[K];
 While(S<>'')and(S[Length(S)]=' ')do Dec(S[0]);
 OemName:=S;
End;

Procedure Status;
Var
 A,B:TPwrInfo;
 P,T:LongInt;
Begin
 WriteLn('Gestion de l''alimentation d''OS2-Zero');
 WriteLn;
 If Not GetInfo(A)Then Begin
  WriteLn('Ce noyau ne g'#138're pas l''alimentation (KrnDiskCtl 40 absent).');
  WriteLn('Pilote APM : absent.');
  Exit;
 End;
 Write('R'#130'glage              : ADV:',ModeName(A[0]));
 If A[0]=0 Then WriteLn(' (valeur par d'#130'faut)')
           Else WriteLn;
 If A[5]<>0 Then
  WriteLn(#144'conomie d'''#130'nergie   : active (processeur arr'#136't'#130', HLT, au repos)')
 Else
  WriteLn(#144'conomie d'''#130'nergie   : inactive (ADV:MAX : processeur jamais arr'#136't'#130')');
 Delay(1000);
 If GetInfo(B)Then Begin
  T:=B[6]-A[6];
  If T>0 Then Begin
   P:=((B[7]-A[7])*100) Div T;
   If P>100 Then P:=100;
   If P<0 Then P:=0;
   WriteLn('Temps de repos       : ',P,' % (processeur arr'#136't'#130' pendant la derni'#138're seconde)');
  End;
  A:=B;
 End;
 Write('Extinction de l'''#130'cran: ');
 If A[2]=0 Then WriteLn('jamais')
           Else WriteLn('apr'#138's ',A[2],' min sans clavier ni souris');
 If A[3]<>0 Then WriteLn(#144'cran                : '#130'teint')
            Else WriteLn(#144'cran                : allum'#130);
 WriteLn('Pilote APM           : absent (noyau en mode prot'#130'g'#130' 32 bits)');
 If(A[8]and 1)=0 Then WriteLn('ACPI                 : absent')
 Else Begin
  Write('ACPI                 : pr'#130'sent (r'#130'vision ',A[10],', ',OemName(A),')');
  If(A[8]and 8)<>0 Then WriteLn(', mode ACPI actif')
                   Else WriteLn;
 End;
 If(A[8]and 16)<>0 Then
  WriteLn('Alimentation         : batterie ACPI d'#130'clar'#130'e (charge non lue)')
 Else If(A[8]and 1)<>0 Then
  WriteLn('Alimentation         : secteur (aucune batterie ACPI d'#130'clar'#130'e)')
 Else
  WriteLn('Alimentation         : inconnue');
 WriteLn('Mise en veille       : non disponible');
 If(A[8]and 4)<>0 Then
  WriteLn('Mise hors tension    : ACPI, '#130'tat S5 (POWER ADV:OFF, SHUTDOWN, Arr'#136't)')
 Else
  WriteLn('Mise hors tension    : ports connus de QEMU, Bochs et VirtualBox (pas de S5)');
End;

Procedure SetAdv(Mode:LongInt);
Var
 B:TPwrInfo;
Begin
 If KDiskCtl(40,1,Mode)<>0 Then Begin
  WriteLn('Ce noyau ne g'#138're pas l''alimentation : r'#130'glage ADV:',ModeName(Mode),' non appliqu'#130'.');
  Exit;
 End;
 If Not GetInfo(B)Then Exit;
 WriteLn('R'#130'glage de l''alimentation : ADV:',ModeName(B[0]),'.');
 If B[5]<>0 Then
  WriteLn('Le processeur est arr'#136't'#130' (HLT) d'#138's que toutes les t'#131'ches attendent.')
 Else
  WriteLn('Le processeur n''est plus arr'#136't'#130' au repos : aucune '#130'conomie d'''#130'nergie.');
 If B[2]>0 Then WriteLn('L'''#130'cran s'''#130'teint apr'#138's ',B[2],' min sans clavier ni souris.')
           Else WriteLn('L'''#130'cran ne s'''#130'teint pas.');
 If Mode=2 Then
  WriteLn('La mise en veille n''existe pas sous OS2-Zero : l''ordinateur n''est pas suspendu.');
 If Mode=3 Then
  WriteLn('Pas de pilote APM : la gestion est celle du noyau (HLT au repos, ACPI).');
End;

{ remplace SetAPMMode(3) : mise hors tension }
Procedure PowerOff;
Begin
 WriteLn(#144'criture des fichiers sur les disques...');
 DosShutdown(0);
 WriteLn('Arr'#136't du syst'#138'me.');
 Delay(500);
 KDiskCtl(16,0,0);
 WriteLn('L''alimentation n''a pas pu '#136'tre coup'#130'e : vous pouvez mettre l''ordinateur');
 WriteLn('hors tension, ou appuyer sur Ctrl+Alt+Suppr pour red'#130'marrer.');
 Halt(1);
End;

BEGIN
 If(ParamStr(1)='/?')or(ParamStr(1)='--help')or(ParamStr(1)='-h')or
   (ParamStr(1)='/h')or(ParamStr(1)='/H')Then Begin
  WriteLn('POWER: Cette commande permet de fixer ou de ',
                  'demander les param'#138'tres d''',#130'conomiseur ',
                  'd''',#130'nergie du syst'#138'me d''exploitation.');
  WriteLn;
  WriteLn('Syntaxe: POWER ADV:MAX|MIN|OFF|REG|STD');
  WriteLn;
  WriteLn('MAX  Ce param'#138'tre permet d''utiliser au maximum ',
                 'l''alimentation en courant sans jamais tenter d''',#130'conomiser le courant.');
  WriteLn('MIN  Ce param'#138'tre permet d''utiliser au minimum ',
                 'l''alimentation en courant.');
  WriteLn('OFF  Ce param'#138'tre permet d''',#130'teindre l''ordinateur.');
  WriteLn('REG  Ce param'#138'tre permet d''utiliser l''alimentation en ',
                'courant selon les demandes des applications. ',
                'Valeur par d'#130'faut.');
  WriteLn('STD  Ce param'#138'tre permet d''effectuer la gestion propre ',
                'au mat'#130'riel si compatible avec APM (Gestionnaire ',
                'am'#130'liorer de courant).');
 End
  Else
 If ParamCount>0 Then Begin
  For I:=1 to ParamCount do Begin
   S:=StrToUpper(ParamStr(I));
   If S='ADV:MIN'Then SetAdv(2)Else
   If S='ADV:OFF'Then PowerOff Else
   If S='ADV:MAX'Then SetAdv(1)Else
   If S='ADV:REG'Then SetAdv(0)Else
   If S='ADV:STD'Then SetAdv(3)
    Else
   Begin
    WriteLn('Param'#138'tre inconnu ',ParamStr(I),'!');
    Halt;
   End;
  End;
 End
  Else
 Status;
END.

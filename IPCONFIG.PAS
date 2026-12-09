{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: IPCONFIG - configuration IP de l'ordinateur, comme la
                commande IPCONFIG de Windows (portee de Pasdows 95).
}

Program IPCONFIG;

{$R-,S-,I-}

{ Compilation : OS2PC IPCONFIG.PAS   (produit IPCONFIG.EXE)

  IPCONFIG [/ALL] [/RENEW]
  Affiche l'adresse IP, le masque de sous-reseau et la passerelle par
  defaut de la carte reseau lan0 ; /ALL ajoute le nom de l'hote, la
  description de la carte, l'adresse physique, le DHCP (serveur, bail) et
  le serveur DNS ; /RENEW refait la configuration (nouvelle demande DHCP).

  /RENEW affiche chaque etape pendant qu'elle se deroule : la demande
  DHCP tourne dans un fil (DosCreateThread) et IPCONFIG lit le journal de
  TCPIP32.DLL (TCPIPDHCPLOG) : ancienne adresse liberee, attente du lien
  de la carte, DHCPDISCOVER (essai, attente), DHCPOFFER (serveur,
  adresse), DHCPREQUEST, DHCPACK (bail) ou DHCPNAK, puis le masque, la
  passerelle et le DNS ; en cas d'echec, le nombre de trames recues dit
  si la carte recoit quelque chose (aucune : cable, mode d'acces reseau
  de la machine virtuelle ; des trames : pas de serveur DHCP).

  Pasdows 95 (Win32) lisait IPHLPAPI.DLL (GetAdaptersInfo et
  GetNetworkParams) ; OS/2-0 lit la pile TCP/IP elle-meme (TCPIP32.DLL,
  point d'entree TCPIPINFO, comme IFCONFIG). La langue suit la variable
  LANGUAGE (EN : anglais). }

Uses DOS;

Function TcpipInfo(P : LongInt) : LongInt; External 'TCPIP32' Name 'TCPIPINFO';
Function TcpipRenew : LongInt; External 'TCPIP32' Name 'TCPIPRENEW';
Function TcpipDhcpLog(P, Max : LongInt) : LongInt; External 'TCPIP32' Name 'TCPIPDHCPLOG';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';

Var
  Language : (_French, _English);
  TmpLanguage, S, Desc, Mac : String;
  All, Renew : Boolean;
  Info : Array[0..15] Of LongInt;
  Txt : Array[0..255] Of Byte;
  I, K, St : LongInt;
  { /RENEW : fil de la demande DHCP et journal }
  RnRes, RnDone, RnTid, RnShown, RnRx, RnNoOffer : LongInt;
  Ev : Array[0..63, 0..3] Of LongInt;

Function StrToUpper(S : String) : String;
Var J : LongInt;
Begin
  For J := 1 To Length(S) Do S[J] := UpCase(S[J]);
  StrToUpper := S;
End;

Function L(Const Fr, En : String) : String;
Begin
  If Language = _English Then L := En Else L := Fr;
End;

Function IpStr(V : LongInt) : String;
Var A, B, C, D : String;
Begin
  Str((V Shr 24) And 255, A); Str((V Shr 16) And 255, B); Str((V Shr 8) And 255, C); Str(V And 255, D);
  IpStr := A + '.' + B + '.' + C + '.' + D;
End;

{ fil : la demande DHCP (aucune chaine : celles du runtime ne sont pas
  partagees entre fils) }
Function RenewThread(P : LongInt) : LongInt;
Begin
  RnRes := TcpipRenew;
  RnDone := 1;
  RenewThread := 0;
End;

Function Sec(Ms : LongInt) : String;
Var A, B : String;
Begin
  If Ms < 0 Then Ms := 0;
  Str(Ms Div 1000, A); Str((Ms Mod 1000) Div 100, B);
  Sec := A + L(',', '.') + B + ' s';
End;

Function NStr(V : LongInt) : String;
Var A : String;
Begin
  Str(V, A);
  NStr := A;
End;

{ etapes du journal pas encore affichees }
Procedure ShowLog;
Var N, J, C, A, B : LongInt; T : String;
Begin
  N := TcpipDhcpLog(LongInt(@Ev), 64);
  If N > 64 Then N := 64;
  For J := RnShown To N - 1 Do
  Begin
    C := Ev[J, 0]; A := Ev[J, 1]; B := Ev[J, 2];
    T := '  [' + Sec(Ev[J, 3]) + '] ';
    Case C Of
      1 : T := T + L('Lien de la carte inactif : attente qu''il revienne...',
                     'Adapter link is down: waiting for it to come back...');
      2 : T := T + L('Lien de la carte actif (apr'#138's ', 'Adapter link is up (after ') + Sec(A) + ').';
      3 : T := T + L('Lien de la carte toujours inactif : la demande est envoy'#130'e quand m'#136'me.',
                     'Adapter link still down: sending the request anyway.');
      4 : T := T + L('DHCPDISCOVER envoy'#130' en diffusion (essai ', 'DHCPDISCOVER broadcast (attempt ') + NStr(A) +
                 '/5, ' + L('attente ', 'waiting ') + NStr(B Div 1000) + ' s)...';
      5 : T := T + L('DHCPOFFER du serveur ', 'DHCPOFFER from server ') + IpStr(B) + ' : ' +
                 L('adresse propos'#130'e ', 'offered address ') + IpStr(A) + '.';
      6 :
      Begin
        T := T + L('Aucune offre (essai ', 'No offer (attempt ') + NStr(A) + ') ; ' + NStr(B) +
             L(' trame(s) re'#135'ue(s) pendant l''attente.', ' frame(s) received while waiting.');
        RnRx := RnRx + B;
        Inc(RnNoOffer);
      End;
      7 : T := T + L('DHCPREQUEST : demande de l''adresse ', 'DHCPREQUEST: requesting address ') + IpStr(A) +
                 L(' au serveur ', ' from server ') + IpStr(B) + '...';
      8 : T := T + L('DHCPACK : adresse ', 'DHCPACK: address ') + IpStr(A) + L(' attribu'#130'e, bail de ',
                 ' assigned, lease ') + NStr(B) + ' s.';
      9 : T := T + L('DHCPNAK du serveur ', 'DHCPNAK from server ') + IpStr(A) +
                 L(' : adresse refus'#130'e, nouvelle demande.', ': address refused, starting over.');
      10 : T := T + L('Pas d''accus'#130' (DHCPACK) pour ', 'No acknowledgement (DHCPACK) for ') + IpStr(A) +
                  L(' : nouvelle demande.', ': starting over.');
      11 : T := T + L('Masque ', 'Mask ') + IpStr(A) + L(', passerelle ', ', gateway ') + IpStr(B) + '.';
      12 : T := T + L('Serveur DNS ', 'DNS server ') + IpStr(A) + '.';
      13 : T := T + L('Aucun serveur DHCP n''a r'#130'pondu.', 'No DHCP server answered.');
      14 : T := T + L('Ancienne adresse ', 'Previous address ') + IpStr(A) + L(' lib'#130'r'#130'e.', ' released.');
      15 : T := T + L('Adresse fixe (SET IP_ADDRESS) : ', 'Static address (SET IP_ADDRESS): ') + IpStr(A) + '.';
      16 : T := T + L('Interface d'#130'sactiv'#130'e (SET IP_INTERFACE=OFF).', 'Interface disabled (SET IP_INTERFACE=OFF).');
    Else
      T := T + '?';
    End;
    WriteLn(T);
  End;
  If N > RnShown Then RnShown := N;
End;

{ ligne "   Libelle . . . . . . . . : valeur" comme Windows : points dans les
  colonnes impaires (le dernier en 37, parfois colle au libelle comme
  "Physical Address. . ."), deux-points toujours en 39 }
Procedure Row(Const Lbl, V : String);
Var T : String; C : LongInt;
Begin
  T := '   ' + Lbl;
  For C := Length(T) + 1 To 38 Do
    If Odd(C) Then T := T + '.' Else T := T + ' ';
  WriteLn(T, ': ', V);
End;

BEGIN
  Language := _French;
  TmpLanguage := GetEnv('LANGUAGE');
  If StrToUpper(Copy(TmpLanguage, 1, 2)) = 'EN' Then Language := _English;
  All := False; Renew := False;
  For I := 1 To ParamCount Do
  Begin
    S := StrToUpper(ParamStr(I));
    If (S = '/?') Or (S = '-?') Then
    Begin
      WriteLn(L('IPCONFIG : Cette commande affiche la configuration IP de l''ordinateur.',
                'IPCONFIG : Displays the IP configuration of the computer.'));
      WriteLn;
      WriteLn(L('Syntaxe : IPCONFIG [/ALL] [/RENEW]', 'Usage: IPCONFIG [/ALL] [/RENEW]'));
      WriteLn;
      WriteLn(L(' /ALL     Affiche tous les d'#130'tails de la configuration.',
                ' /ALL     Display full configuration information.'));
      WriteLn(L(' /RENEW   Renouvelle l''adresse IP (nouvelle demande DHCP).',
                ' /RENEW   Renew the IP address (new DHCP request).'));
      Halt(0);
    End
    Else If (S = '/ALL') Or (S = '-ALL') Then All := True
    Else If (S = '/RENEW') Or (S = '-RENEW') Then Renew := True
    Else
    Begin
      WriteLn(L('IPCONFIG : option inconnue : ', 'IPCONFIG: unknown option: '), ParamStr(I));
      Halt(1);
    End;
  End;
  If Renew Then
  Begin
    WriteLn;
    WriteLn(L('Renouvellement de l''adresse IP de lan0 (DHCP)...', 'Renewing the IP address of lan0 (DHCP)...'));
    RnShown := 0; RnRx := 0; RnNoOffer := 0; RnDone := 0; RnRes := 1; RnTid := 0;
    St := TcpipDhcpLog(0, -1);                    { journal vide }
    If DosCreateThread(LongInt(@RnTid), LongInt(@RenewThread), 0, 0, 65536) = 0 Then
    Begin
      While RnDone = 0 Do
      Begin
        ShowLog;
        DosSleep(100);
      End;
    End
    Else RnRes := TcpipRenew;
    ShowLog;
    If RnRes <> 0 Then
    Begin
      WriteLn(L('IPCONFIG : le serveur DHCP ne r'#130'pond pas.', 'IPCONFIG: the DHCP server does not respond.'));
      If (RnNoOffer > 0) And (RnRx = 0) Then
        WriteLn(L('La carte ne re'#135'oit aucune trame : v'#130'rifiez le c'#131'ble, ou dans VirtualBox le mode d''acc'#138's ' +
                  'r'#130'seau (Acc'#138's par pont : la carte de l''h'#147'te choisie doit '#136'tre celle qui est ' +
                  'connect'#130'e, et le c'#131'ble branch'#130').',
                  'The adapter receives no frames: check the cable, or in VirtualBox the network attachment (Bridged ' +
                  'Adapter: the selected host adapter must be the connected one, cable connected).'))
      Else If RnNoOffer > 0 Then
        WriteLn(L('Des trames arrivent, mais aucun serveur DHCP ne r'#130'pond sur ce r'#130'seau : v'#130'rifiez le ' +
                  'routeur, ou fixez l''adresse (SET IP_ADDRESS, IP_NETMASK, IP_GATEWAY, IP_DNS dans CONFIG.SYS).',
                  'Frames arrive, but no DHCP server answers on this network: check the router, or set a static ' +
                  'address (SET IP_ADDRESS, IP_NETMASK, IP_GATEWAY, IP_DNS in CONFIG.SYS).'));
    End;
  End;
  WriteLn;
  WriteLn(L('Configuration IP d''OS/2-0', 'OS/2-0 IP Configuration'));
  WriteLn;
  For K := 0 To 15 Do Info[K] := 0;
  For K := 0 To 255 Do Txt[K] := 0;
  Info[10] := LongInt(@Txt); Info[11] := 255;
  St := TcpipInfo(LongInt(@Info));
  If St = 0 Then
  Begin
    WriteLn(L('Aucune carte r'#130'seau : TCP/IP fonctionne seulement en boucle locale (127.0.0.1).',
              'No network adapter: TCP/IP only works on the loopback address (127.0.0.1).'));
    Halt(1);
  End;
  { description de la carte et adresse MAC : "Carte (PILOTE.DLL), MAC aa:bb:..." }
  Desc := '';
  K := 0;
  While (K < 255) And (Txt[K] <> 0) Do
  Begin
    Desc := Desc + Chr(Txt[K]);
    Inc(K);
  End;
  Mac := '';
  K := Pos(', MAC ', Desc);
  If K > 0 Then
  Begin
    Mac := Copy(Desc, K + 6, 17);
    Desc := Copy(Desc, 1, K - 1);
    For K := 1 To Length(Mac) Do
      If Mac[K] = ':' Then Mac[K] := '-' Else Mac[K] := UpCase(Mac[K]);
  End;
  If All Then
  Begin
    S := GetEnv('HOSTNAME');
    If S = '' Then S := 'OS2-0';
    Row(L('Nom de l''h'#147'te', 'Host Name'), S);
    Row(L('Type de noeud', 'Node Type'), L('Diffusion', 'Broadcast'));
    Row(L('Routage IP activ'#130, 'IP Routing Enabled'), L('Non', 'No'));
    WriteLn;
  End;
  WriteLn(L('Carte Ethernet lan0 :', 'Ethernet adapter lan0:'));
  WriteLn;
  If All Then
  Begin
    Row('Description', Desc);
    Row(L('Adresse physique', 'Physical Address'), Mac);
    If Info[5] <> 0 Then Row(L('DHCP activ'#130, 'DHCP Enabled'), L('Oui', 'Yes'))
    Else Row(L('DHCP activ'#130, 'DHCP Enabled'), L('Non', 'No'));
    If Info[6] <> 0 Then Row(L('Etat du lien', 'Media State'), L('Connect'#130, 'Connected'))
    Else Row(L('Etat du lien', 'Media State'), L('D'#130'connect'#130, 'Disconnected'));
  End;
  If (St = 1) And ((Info[14] And 1) <> 0) Then
  Begin
    Row(L('Adresse IP', 'IP Address'), L('aucune (interface d'#130'sactiv'#130'e : Configuration TCP/IP)',
        'none (interface disabled: TCP/IP Configuration)'));
    Halt(1);
  End;
  If St = 1 Then
  Begin
    Row(L('Adresse IP', 'IP Address'), L('aucune (le serveur DHCP ne r'#130'pond pas)',
        'none (the DHCP server does not respond)'));
    Halt(1);
  End;
  Row(L('Adresse IP', 'IP Address'), IpStr(Info[1]));
  Row(L('Masque de sous-r'#130'seau', 'Subnet Mask'), IpStr(Info[2]));
  Row(L('Passerelle par d'#130'faut', 'Default Gateway'), IpStr(Info[3]));
  If All Then
  Begin
    If Info[5] <> 0 Then
    Begin
      Row(L('Serveur DHCP', 'DHCP Server'), IpStr(Info[12]));
      Str(Info[9], S);
      Row(L('Bail (secondes)', 'Lease (seconds)'), S);
    End;
    Row(L('Serveurs DNS', 'DNS Servers'), IpStr(Info[4]));
    { DNS secondaire (IP_DNS2), sur la ligne suivante comme Windows }
    If Info[13] <> 0 Then WriteLn('                                         ', IpStr(Info[13]));
  End;
END.

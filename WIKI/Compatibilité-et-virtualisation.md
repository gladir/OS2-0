OS2-Zero exécute d'autres programmes que les siens : les programmes **MS-DOS** dans une machine virtuelle 8086 (mode V86, avec XMS, EMS et DPMI), les programmes d'**OS/2 2.x et Warp** (format LX) et ceux d'**OS/2 1.x** (NE 16 bits, par API16.DLL). Il tourne lui-même dans VirtualBox et VMware avec leurs outils invités, et il sait exécuter des machines virtuelles de VirtualBox par AMD-V, Intel VT-x ou le mode virtuel 8086.

**Sur cette page :**

- [VirtualBox : Additions d'OS/2-0, réseau TCP/IP et Gestionnaire de périphériques](#virtualbox--additions-dos2-0-réseau-tcpip-et-gestionnaire-de-périphériques)
- [VirtualBox : presse-papiers partagé](#virtualbox--presse-papiers-partagé)
- [VirtualBox : mode intégré (Host+L)](#virtualbox--mode-intégré-hostl)
- [Presse-papiers du système : plein écran, Fenêtre OS/2, bash, Bloc-notes](#presse-papiers-du-système--plein-écran-fenêtre-os2-bash-bloc-notes)
- [VMware Workstation : VMware Tools d'OS/2-0](#vmware-workstation--vmware-tools-dos2-0)
- [Sessions DOS : machine virtuelle 8086 (Turbo Pascal, DPMI, EMS, XMS)](#sessions-dos--machine-virtuelle-8086-turbo-pascal-dpmi-ems-xms)
- [Paramètres DOS d'un objet programme (comme OS/2 Warp 3)](#paramètres-dos-dun-objet-programme-comme-os2-warp-3)
- [Noms longs dans les sessions DOS : DOS_LFN (INT 21h fonction 71h)](#noms-longs-dans-les-sessions-dos--dos_lfn-int-21h-fonction-71h)
- [DOS à partir de A: (DOS_STARTUP_DRIVE)](#dos-à-partir-de-a-dos_startup_drive)
- [Programmes d'OS/2 2.x (LX) et d'OS/2 1.x (NE 16 bits)](#programmes-dos2-2x-lx-et-dos2-1x-ne-16-bits)
- [Programmes Windows 3.x (NE) : WIN-OS/2](#programmes-windows-3x-ne--win-os2)
- [Programmes Linux (ELF) : couche ELFRUN (nouveau)](#programmes-linux-elf--couche-elfrun-nouveau)
- [IBM Works sous OS/2-0](#ibm-works-sous-os2-0)
- [Virtualisation (APPS/VIRTUAL.PAS) : machines de VirtualBox par AMD-V, Intel VT-x ou mode V86](#virtualisation-appsvirtualpas--machines-de-virtualbox-par-amd-v-intel-vt-x-ou-mode-v86)
- [Émulateur PC (APPS/EMULPC.PAS) : processeur 8086, 80386 ou Pentium Pro émulé en Pascal](#émulateur-pc-appsemulpcpas--processeur-8086-80386-ou-pentium-pro-émulé-en-pascal)

## VirtualBox : Additions d'OS/2-0, réseau TCP/IP et Gestionnaire de périphériques


OS/2-0 reconnaît maintenant le matériel des machines virtuelles de <b>VirtualBox</b> et en a les pilotes, comme les « Additions invitées » :

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td><b>VBOXGST.DLL</b> (DLL/VBOXGST.PAS)</td><td>Pilote du « VirtualBox Guest Service » (VMMDev, PCI 80EE:CAFE) : il se présente à l'hôte (ReportGuestInfo, ReportGuestInfo2 avec la version de l'hôte, ReportGuestStatus), annonce qu'il sait changer la taille de l'écran (SetGuestCapabilities : graphisme) et la souris absolue, cache le pointeur de l'hôte au-dessus de la machine (un seul pointeur : celui d'OS/2-0) et lit les demandes de l'hôte (AcknowledgeEvents, GetDisplayChangeRequest2), sans interruption. Il tient aussi le <b>presse-papiers partagé</b> (service HGCM VBoxSharedClipboard, voir plus bas) et le <b>mode intégré</b> (SetGuestCapabilities : seamless, VideoSetVisibleRegion, voir plus bas).</td></tr>
	<tr><td>Souris intégrée</td><td>MOUCALLS.DLL lit la position absolue (GetMouseStatus) à chaque paquet de la souris PS/2 que VirtualBox envoie : le pointeur d'OS/2-0 suit exactement celui de l'hôte, sans capture de la souris ni pointeur en double ; si l'hôte ne veut plus de souris absolue (souris capturée), les déplacements relatifs reprennent.</td></tr>
	<tr><td>Taille de l'écran</td><td>VIOCALLS.DLL sait programmer l'adaptateur graphique de VirtualBox (VBoxVGA, VMSVGA) par l'interface VBE DISPI (ports 1CEh/1CFh) à <b>n'importe quelle</b> résolution (mémoire linéaire des modes VESA, taille de la mémoire vidéo vérifiée) ; PMWIN.DLL lit toutes les 300 ms les demandes de l'hôte (fenêtre de la machine redimensionnée, « Ajuster automatiquement la taille de l'écran », menu Écran virtuel → Redimensionner) et passe l'écran à cette taille (WINSETSCREENMODE) ; le bureau (WM_SYSVALUECHANGED) et le LaunchPad se réorganisent. La même interface DISPI existe dans QEMU et Bochs (<code>SET PMRESOLUTION=</code> accepte alors toute taille).</td></tr>
	<tr><td>Mode intégré</td><td>Menu Écran → Mode intégré (Host+L) : seules les fenêtres d'OS2-Zero restent visibles, par-dessus le bureau de l'hôte ; voir <a href="#virtualbox--mode-intégré-hostl">VirtualBox : mode intégré (Host+L)</a>.</td></tr>
	<tr><td>Presse-papiers partagé</td><td>Texte copié sur l'hôte → presse-papiers de PM, et l'inverse (Périphériques → Presse-papier partagé → Bidirectionnel) : voir <a href="#virtualbox--presse-papiers-partagé">VirtualBox : presse-papiers partagé</a>.</td></tr>
	<tr><td><b>E1000.DLL</b> (DLL/E1000.PAS)</td><td>Intel PRO/1000 : 82540EM (« Intel PRO/1000 MT Desktop », la carte par défaut de VirtualBox ; QEMU <code>e1000</code>), 82543GC, 82545EM, 82544, 82574L : registres en mémoire, anneaux de descripteurs (bus maître), adresse MAC de l'EEPROM.</td></tr>
	<tr><td><b>PCNET.DLL</b> (DLL/PCNET.PAS)</td><td>AMD PCnet-PCI II (Am79C970A) et PCnet-FAST III (Am79C973), les autres cartes de VirtualBox (QEMU <code>pcnet</code>) : mode 32 bits, structures de style 2, bloc d'initialisation, anneaux de descripteurs.</td></tr>
	<tr><td><b>ENA.DLL</b> (DLL/ENA.PAS)</td><td>Amazon <b>Elastic Network Adapter</b>, la carte des instances <b>Nitro</b> d'AWS EC2 (t3, t3a, m5, c5… ; PCI 1D0F:EC20, EC21, 0EC2, 1EC2) : registres lus par la carte elle-même quand la révision PCI l'exige (« readless » : MMIO_REG_READ, réponse en mémoire), remise à zéro (DEV_CTL/DEV_STS), file d'administration AQ/ACQ de 64 octets par entrée avec bits de phase, événements AENQ (changement de lien, maintien en vie), GET_FEATURE attributs (adresse MAC, MTU maximal), SET_FEATURE (événements, MTU 1500), CREATE_CQ puis CREATE_SQ pour l'émission et la réception en mémoire de l'ordinateur (sans LLQ, repli prévu par la carte), files de complétion par interrogation (mode interruption demandé, jamais démasqué, si la carte l'exige), un descripteur par trame, tampons de réception de 2 Ko rendus aussitôt, trame sur plusieurs tampons jetée.</td></tr>
	<tr><td><b>XENNET.DLL</b> (DLL/XENNET.PAS)</td><td>Carte paravirtuelle de <b>Xen</b> (« netfront ») des invites HVM (AWS EC2 t2, m4…) : le noyau détecte Xen (CPUID « XenVMMXenVMM ») et installe la page d'hypercalls par le MSR annoncé (<code>KrnVirt</code> 20 ; les hypercalls passent par <code>KrnVirt</code> 21, en anneau 0) ; paramètres HVM (page et canal du xenstore), table d'autorisations v1 placée par <code>XENMEM_add_to_physmap</code> dans l'espace de la carte PCI de la plate-forme Xen (5853:0001), xenstore (READ, WRITE, DIRECTORY sur l'anneau de 1 Ko), canal d'événements vers le dorsal (<code>EVTCHNOP_alloc_unbound</code>, <code>EVTCHNOP_send</code>), anneaux d'émission et de réception de 256 entrées, clés <code>tx-ring-ref</code>, <code>rx-ring-ref</code>, <code>event-channel</code>, <code>request-rx-copy=1</code>, état Connected ; réception par copie dans 32 pages autorisées au dorsal, émission depuis 16 pages en lecture seule.</td></tr>
	<tr><td><b>GAMEPAD.DLL</b> (DLL/GAMEPAD.PAS)</td><td>Manettes de jeu <b>USB</b> : première pile USB d'OS2-Zero, scrutée (sans IRQ), sur les contrôleurs UHCI, OHCI, EHCI (et ses compagnons) et xHCI, ports racine ; protocoles GIP (Xbox One et Series, ASUS ROG Raikiri Pro), XInput (Xbox 360) et HID. Voir « Manettes de jeu USB ». <b>Nouveau :</b> flux en bloc en sortie (<code>UsbStrWrite</code>, export n° 20 ; <code>UsbStrOpen</code> accepte un point de sortie) et reconnaissance de la clé TV USB Mygica A681B (1F4D:692F, E691, 692A ; genre 12, « Syntoniseur TV USB »), utilisés par le <a href="Programmes-Multimédia#téléviseur-tvpas">Téléviseur</a>. <b>Nouveau :</b> lecture générique d'un point d'interruption (<code>UsbIntOpen</code>, <code>UsbIntRead</code>, <code>UsbIntClose</code>, exports n° 21 à 23 ; file de 4 Ko) et reconnaissance des adaptateurs Bluetooth USB (interface E0h/01h/01h ; genre 13, « Adaptateur Bluetooth (HCI) »), utilisés par l'application <a href="Programmes-Outils-réseau#outils-réseau--bluetooth-appsbluetootpas-nouveau">Bluetooth</a>.</td></tr>
	<tr><td><b>CAMERA.DLL</b> (DLL/CAMERA.PAS)</td><td>Caméras <b>USB</b> de la classe vidéo (<b>UVC</b> 1.0, 1.1 et 1.5) : descripteurs, formats MJPEG, YUY2 et NV12, négociation du flux (PROBE / COMMIT), réglage de bande passante, images réassemblées, commandes de l'image. Ne touche pas au matériel : s'appuie sur la couche USB générique de GAMEPAD.DLL (<code>UsbCtl</code>, flux isochrones et en bloc sur EHCI et xHCI). Voir « Caméras USB ».</td></tr>
	<tr><td><b>GAMERS.DLL</b> (DLL/GAMERS.PAS)</td><td>Statistiques de jeu du joueur courant, <b>résidente</b> : lancements, parties jouées, gagnées et perdues, meilleur et dernier pointage, temps de jeu, trophées d'or, d'argent et de bronze avec le jeu où ils ont été gagnés ; plusieurs joueurs ; fichier C:\GAMERS.DAT (D:\ sur le CD en direct) ; exportation et importation en texte. Chargée par les jeux, par le bureau à l'ouverture du dossier Jeux et par Statistiques de jeu. Voir « Globule blanc, GAMERS.DLL et Statistiques de jeu ».</td></tr>
	<tr><td><b>GAMENET.DLL</b> (DLL/GAMENET.PAS)</td><td>API cliente du <b>Serveur de jeux</b> (GAMESRV, protocole GNP/1) : boîte « Jouer en ligne » avec la liste des salons ouverts (GnLobby, et GnLobbyEx qui nomme le salon créé), connexion (GnOpen), salons (GnQuick, GnCreate, GnJoin, GnGo), paquets de jeu (GnSend, GnNext), messages (GnChat), résultats (GnResult), classement (GnTop), envoi des statistiques et trophées de GAMERS.DLL (GnSyncStats). Chargée par DosLoadModule par les jeux qui se jouent en ligne (Blox). Voir « Outils réseau : Serveur de jeux ».</td></tr>
	<tr><td><b>TLS32.DLL</b> (DLL/TLS32.PAS)</td><td>Connexions chiffrées <b>TLS 1.3</b> (TLS_AES_128_GCM_SHA256) et <b>TLS 1.2</b> (ECDHE-RSA et ECDHE-ECDSA-AES128-GCM-SHA256) sur une socket de TCPIP32.DLL, échange de clés <b>X25519</b> ; SHA-256, HMAC, HKDF, PRF, AES-128, GCM et X25519 écrits en Pascal. Points d'entrée <code>TLSOPEN</code>, <code>TLSSEND</code>, <code>TLSRECV</code>, <code>TLSCLOSE</code>, <code>TLSERROR</code>, <code>TLSINFO</code> ; utilisée par le Navigateur Web et WGET pour <code>https://</code>. Les certificats du serveur ne sont pas vérifiés (pas de magasin d'autorités) : la connexion est chiffrée, pas authentifiée.</td></tr>
	<tr><td><b>TCPIP32.DLL</b> (DLL/TCPIP32.PAS)</td><td>Pile TCP/IP : ARP, IPv4, ICMP (réponse aux échos, sockets bruts), UDP, DHCP (au premier usage ; sinon <code>SET IP_ADDRESS=</code>, <code>IP_NETMASK</code>, <code>IP_GATEWAY</code>, <code>IP_DNS</code>), DNS, TCP client (ouverture en trois temps, MSS, accusés de réception et réémission, fenêtre, FIN, RST) ; interface des sockets d'OS/2 : <code>sock_init</code>, <code>socket</code>, <code>bind</code>, <code>connect</code>, <code>send</code>, <code>recv</code>, <code>sendto</code>, <code>recvfrom</code>, <code>soclose</code>, <code>shutdown</code>, <code>sock_errno</code>, <code>gethostbyname</code>, <code>gethostid</code>, <code>inet_addr</code>. Pilote : <code>SET NETDRIVER=E1000</code>, <code>PCNET</code> ou <code>NONE</code>, sinon détection.</td></tr>
	<tr><td>Commandes</td><td><b>IFCONFIG</b> (interface lan0 : carte, MAC, adresse, masque, passerelle, DNS, DHCP et bail ; <code>/RENEW</code>), <b>PING</b> hôte [nombre], <b>HOST</b> nom (DNS), <b>WGET</b> http[s]://hôte[:port]/chemin [fichier] (HTTP/1.0 ; https:// par TLS32.DLL), <b>NET USE</b> (lecteurs réseau Windows et Samba par SMB.IFS, voir <i>Lecteurs réseau</i>), <b>IPCONFIG</b> [/ALL] [/RENEW] et <b>CURL</b> [options] url, portées de Pasdows 95 (voir ci-dessous).</td></tr>
	<tr><td><b>Gestionnaire de périphériques</b> (DEVMGR.PAS)</td><td>Système OS2-Zero → Configuration du système : le matériel par catégorie (affichage, réseau, multimédia, stockage, entrée, ports, système, ponts, USB) lu sur le bus PCI, dans la zone du BIOS et auprès du noyau, avec ses ressources, son pilote d'OS/2-0 et son état (en rouge : aucun pilote). Sous VirtualBox : VirtualBox Guest Service (VBOXGST.DLL), adaptateur graphique VirtualBox (DISPI), souris VirtualBox intégrée, carte réseau (E1000.DLL ou PCNET.DLL, avec son adresse MAC). Sur AWS EC2 : Amazon ENA (ENA.DLL), carte de la plate-forme Xen (XENNET.DLL), contrôleur NVMe d'EBS (lu par l'INT 13h du BIOS).</td></tr>
	<tr><td>Carte son dans le Gestionnaire</td><td>Catégorie Multimédia : la carte trouvée par MDM.DLL (Sound Blaster, AC'97, AudioPCI) et son pilote, ou « Carte son : aucune detectee » en rouge avec la raison de chaque pilote ; menu Périphériques → Rechercher une carte son (point d'entrée <code>MDMDETECT</code> de MDM.DLL).</td></tr>
</table>

<b>IPCONFIG</b> et <b>CURL</b> sont les commandes de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a>, portées des API Win32 vers celles d'OS/2. IPCONFIG lisait IPHLPAPI.DLL (GetAdaptersInfo, GetNetworkParams) ; il lit maintenant la pile elle-même (TCPIP32.DLL, point d'entrée TCPIPINFO, qui donne aussi le serveur DHCP). CURL passait par WININET.DLL ; il parle maintenant HTTP/1.1 sur les sockets de TCPIP32.DLL et chiffre les adresses https:// par TLS32.DLL (TLS 1.3 et 1.2, certificat non vérifié). Il décode les corps « chunked », suit les redirections (-L, au plus 10) et passe par un proxy : requête absolue en http://, tunnel CONNECT en https://. Il rend les codes de sortie de curl : 6 hôte inconnu, 7 connexion, 22 erreur HTTP avec -f, 35 TLS, 47 trop de redirections. IPCONFIG suit la variable LANGUAGE (EN : anglais).

<b>IPCONFIG /RENEW</b> affiche maintenant chaque étape pendant qu'elle se déroule (la demande DHCP tourne dans un fil et IPCONFIG lit le journal de TCPIP32.DLL, point d'entrée <code>TCPIPDHCPLOG</code>) : ancienne adresse libérée, attente du lien de la carte, DHCPDISCOVER (essai et attente), DHCPOFFER (serveur et adresse proposée), DHCPREQUEST, DHCPACK (bail) ou DHCPNAK, puis masque, passerelle et DNS. Le client DHCP garde le même identifiant (xid) pendant toute la demande et renvoie DHCPDISCOVER après 2, 4, 8, 8 puis 8 s : un routeur domestique qui vérifie d'abord que l'adresse est libre (ARP ou ping) répond souvent après plus de 2 s, et sa réponse était jetée (nouvel identifiant à chaque essai de 2 s) ; c'est ce qui laissait OS/2-0 sans adresse après le passage de VirtualBox de NAT à « Accès par pont ». DHCPREQUEST est renvoyé une fois, un DHCPNAK fait recommencer, le lien de la carte est attendu 6 s, et la demande porte l'identifiant du client (option 61). En cas d'échec, le nombre de trames reçues pendant l'attente donne le diagnostic : aucune trame (câble, ou carte de l'hôte choisie dans « Accès par pont ») ou des trames mais aucun serveur DHCP (routeur, ou adresse fixe par <code>SET IP_ADDRESS</code>).

<pre>
[C:\]IPCONFIG /RENEW

Renouvellement de l'adresse IP de lan0 (DHCP)...
  [0,0 s] Ancienne adresse 10.0.2.15 libérée.
  [0,0 s] DHCPDISCOVER envoyé en diffusion (essai 1/5, attente 2 s)...
  [2,0 s] Aucune offre (essai 1) ; 0 trame(s) reçue(s) pendant l'attente.
  [2,0 s] DHCPDISCOVER envoyé en diffusion (essai 2/5, attente 4 s)...
  [2,6 s] DHCPOFFER du serveur 192.168.1.1 : adresse proposée 192.168.1.50.
  [2,6 s] DHCPREQUEST : demande de l'adresse 192.168.1.50 au serveur 192.168.1.1...
  [2,7 s] DHCPACK : adresse 192.168.1.50 attribuée, bail de 86400 s.
  [2,7 s] Masque 255.255.255.0, passerelle 192.168.1.1.
  [2,7 s] Serveur DNS 192.168.1.1.
</pre>

<pre>
[C:\]IPCONFIG /ALL
   Description. . . . . . . . . . . . : Intel PRO/1000 MT Desktop (82540EM) (E1000.DLL)
   Adresse physique . . . . . . . . . : 52-54-00-12-34-56
   DHCP activé. . . . . . . . . . . . : Oui
   Adresse IP . . . . . . . . . . . . : 10.0.2.15
   Serveur DHCP . . . . . . . . . . . : 10.0.2.2
[C:\]CURL -o D:\LIC.TXT https://raw.githubusercontent.com/gladir/OS2-0/main/LICENSE
1072 octets recus dans D:\LIC.TXT (HTTP 200)
</pre>

<img width="640" height="480" alt="OS/2-0 : le Gestionnaire de périphériques" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PERIPHERIQUES.png" />

Réglages conseillés de la machine virtuelle : type « OS/2 Warp 3 » (ou « Autre »), contrôleur graphique VBoxVGA ou VMSVGA, carte réseau Intel PRO/1000 MT Desktop ou PCnet-FAST III en NAT, souris PS/2. Les Additions ne demandent aucune installation : VBOXGST.DLL est chargé dès qu'il trouve le VMMDev.

<img width="804" height="671" alt="OS/2-0 dans VirtualBox 7 sous Windows : le bureau et le dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALBOX.png" />

<i>OS/2-0 dans <b>VirtualBox 7.0</b> sous Windows (VirtualBox au-dessus de Hyper-V) : le bureau, le dossier Système OS2-Zero (encore appelé « Système OS/2 » sur cette capture, prise avant le changement de nom) et le LaunchPad.</i>

<b>Installation depuis VirtualBox.</b> Le CD-ROM d'installation s'arrêtait dès le démarrage du noyau : « OS/2-0 OS2LDR...... » restait affiché et plus rien ne se passait. Trois causes ont été trouvées et corrigées :

<table>
	<tr><th>Réglage de VirtualBox</th><th>Problème</th><th>Correction</th></tr>
	<tr><td>Tous (la panne principale), surtout quand VirtualBox tourne au-dessus de Hyper-V (mode « NEM », journal : <code>HM: ... fall back to NEM</code>)</td><td>OS2LDR copie le noyau en mémoire étendue par INT 15h AH=87h ; le BIOS de VirtualBox laisse la <b>ligne A20 coupée</b> à la sortie de ces copies. Le noyau démarrait donc avec A20 coupée : sous Hyper-V, VirtualBox retire alors de la machine la zone 1 Mo – 1 Mo + 64 Ko et exécute ce qui s'y trouve (les gestionnaires d'interruptions et la console du noyau) en repliant les adresses sur la mémoire basse. Journal : <code>A20 disabled (changed 221 times)</code>, des millions d'instructions émulées (<code>/IEM/CPU0/cPotentialExits</code>), processeur arrêté dans le noyau avec une pile perdue.</td><td>OS2LDR réactive la ligne A20 après le chargement, juste avant le passage en mode protégé, et vérifie qu'elle l'est (0000:0500 et FFFF:0510 ne doivent pas désigner la même case) ; sinon il passe par le contrôleur du clavier (commande D1h). La régression reproduit la panne (OS2LDR d'essai qui coupe A20 : QEMU replie alors toute la mémoire) et vérifie que le bureau s'affiche.</td></tr>
	<tr><td>Plus de 2 Go de mémoire (les types Windows proposent 2 à 4 Go)</td><td>Le noyau calcule les adresses en entiers signés de 32 bits : la taille de la mémoire devenait négative, et l'appel au BIOS vidéo qui suit partait dans le vide (écran figé après « Mémoire : … Ko »).</td><td>La mémoire gérée est plafonnée à 1792 Mo (OS/2-0 n'en demande pas plus) ; la vraie taille reste affichée.</td></tr>
	<tr><td>Disque et CD-ROM sur un contrôleur <b>SATA</b> (AHCI), le choix par défaut de nombreux types, et le seul du chipset ICH9</td><td>Le noyau ne connaissait que l'IDE : « lecteur de CD-ROM ATAPI introuvable », puis aucun disque où installer.</td><td>Nouveau pilote AHCI dans le noyau : contrôleur cherché sur le bus PCI (classe 01h, sous-classe 06h), ports SATA, lecteur ATAPI (PACKET, READ(10)) et disques ATA (IDENTIFY, lecture et écriture DMA 48 bits, vidage du cache). Installation, démarrage du disque dur SATA et fichiers sur C: fonctionnent comme en IDE.</td></tr>
	<tr><td>Tous : lancement d'un programme (.EXE) depuis le CD-ROM</td><td>Le noyau lisait le CD-ROM un secteur de 2 Ko par commande ATAPI ; sous VirtualBox chaque commande coûte cher et la souris restait figée quelques secondes pendant le chargement d'un gros programme.</td><td>Lecture anticipée : une commande READ(10) lit 16 secteurs (32 Ko, IDE ou AHCI) et les secteurs suivants passent dans le cache du CD-ROM ; le chargement d'un programme demande seize fois moins de commandes.</td></tr>
</table>

Ces cas sont reproduits dans la régression avec QEMU (<code>-m 3584</code> ; <code>-M q35</code>, dont le disque et le lecteur de CD-ROM sont en SATA) ; le CD d'installation démarre aussi sous Bochs, dont le BIOS est l'ancêtre de celui de VirtualBox. Il faut enfin laisser <b>EFI désactivé</b> (Système → Carte mère) : le CD-ROM d'OS/2-0 démarre par le BIOS (El Torito), comme celui d'OS/2 Warp 3.

<pre>qemu-system-i386 -m 3584 -cdrom IMAGE/OS2INST.ISO -boot d -drive file=disque.img,format=raw,if=ide
qemu-system-i386 -M q35 -m 512 -cdrom IMAGE/OS2INST.ISO -boot d -drive file=disque.img,format=raw,if=ide</pre>

<pre>qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d -nic user,model=e1000
qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d -nic user,model=pcnet</pre>

## VirtualBox : presse-papiers partagé

<b>Nouveau.</b> Un texte copié sur l'hôte (par exemple l'adresse d'une vidéo dans le navigateur de Windows) se colle dans OS2-Zero, et un texte copié dans OS2-Zero se colle sur l'hôte, comme avec les Additions invitées de VirtualBox. Il suffit de choisir, dans la fenêtre de la machine, <b>Périphériques → Presse-papier partagé → Bidirectionnel</b> (ou <i>Hôte vers invité</i>, <i>Invité vers hôte</i> ; le même réglage est dans Configuration → Général → Avancé). Rien à installer dans OS2-Zero.

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td><b>VBOXGST.DLL</b></td><td>Client du service HGCM <b>VBoxSharedClipboard</b> de l'hôte, dans le protocole des Additions 6.0 (que VirtualBox 6.1 et 7.x acceptent toujours) : Connect, puis <code>MSG_OLD_GET_WAIT</code> (fonction 1) laissée en attente chez l'hôte (réponse différée <code>VINF_HGCM_ASYNC_EXECUTE</code>) dans une requête à part ; le drapeau <code>VBOX_HGCM_REQ_DONE</code> dit si l'hôte a répondu, sans interruption et sans jamais bloquer la session de PM. Message <code>FORMATS_REPORT</code> (l'hôte a copié du texte, format UNICODETEXT) : <code>DATA_READ</code> (fonction 3) le lit aussitôt ; message <code>READ_DATA</code> (l'hôte colle) : <code>DATA_WRITE</code> (fonction 4) lui rend le texte d'OS2-Zero ; <code>REPORT_FORMATS</code> (fonction 2) annonce un nouveau texte copié dans OS2-Zero. Commandes 6 et 7 de <code>VBOXGUESTREQUEST</code>.</td></tr>
	<tr><td><b>PMWIN.DLL</b></td><td>Toutes les 300 ms (avec la taille de l'écran) : un texte venu de l'hôte devient le contenu <code>CF_TEXT</code> du presse-papiers de PM, comme si un programme l'avait copié (l'ancien propriétaire reçoit <code>WM_DESTROYCLIPBOARD</code>, la visionneuse <code>WM_DRAWCLIPBOARD</code>) ; un texte posé par un programme (<code>WinSetClipbrdData</code>, Copier d'un champ de saisie, du Bloc-notes, d'une fenêtre OS/2…) est annoncé à l'hôte. Un texte venu de l'hôte ne lui est pas renvoyé.</td></tr>
	<tr><td>Texte</td><td>UTF-16 (hôte) ↔ page de codes 850 (OS2-Zero) : lettres accentuées et symboles de la page 850 conservés ; guillemets et apostrophes typographiques (’ “ ”), tirets (– —), espaces fines et points de suspension remplacés par leurs équivalents simples ; autres caractères (emoji, idéogrammes…) : <code>?</code>. Fins de ligne en CR LF. 32 Ko au plus (limite du presse-papiers de PMWIN).</td></tr>
	<tr><td>Limites</td><td>Texte seulement : ni images ni fichiers (ni glisser-déposer entre l'hôte et OS2-Zero). La synchronisation continue quand une session plein écran est au premier plan (voir la section suivante).</td></tr>
</table>

<img width="640" height="480" alt="OS2-Zero : une adresse copiée sur l'hôte collée dans le Navigateur Web" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VBOX_PRESSEPAPIERS_WEB.png" />

<img width="640" height="480" alt="OS2-Zero : un texte de trois lignes copié sur l'hôte collé dans le Bloc-notes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VBOX_PRESSEPAPIERS_BLOCNOTES.png" />

Essais : QEMU n'a pas de VMMDev. Avec <code>SET VBOXSIM=COM2</code> dans CONFIG.SYS (et seulement sans VMMDev), VBOXGST.DLL envoie les mêmes requêtes HGCM, avec le contenu de leurs tampons, par le port série COM2 à un simulateur de l'hôte écrit d'après le protocole du service ; une requête en attente est alors renvoyée à chaque vérification au lieu de lire le drapeau. Dans QEMU : une adresse YouTube copiée sur l'« hôte » collée dans le champ Adresse du Navigateur Web ; un texte accentué avec apostrophe et tiret typographiques, guillemets français, points de suspension et emoji (<code>Café à l’été — « Montréal » … 😀</code> devenu <code>Café à l'été - « Montréal » ... ?</code>) ; un texte de trois lignes collé dans le Bloc-notes ; l'adresse copiée dans le Navigateur Web et le texte du Bloc-notes (CR LF, accents) reçus par l'hôte ; un nouveau texte de l'hôte pris pendant que le système tourne. Le chemin du vrai VMMDev (port d'entrée-sortie, drapeau de fin) est celui de VBOXSF.IFS.

<b>Essayé dans VirtualBox :</b> le copier-coller fonctionne dans les deux sens entre l'hôte (Windows) et OS2-Zero, avec Presse-papier partagé réglé sur Bidirectionnel (essai de l'auteur avec l'image OS2CD.ISO).

<b>Corrigé (demande 152 : bureau figé sous VirtualBox).</b> Les échanges avec le presse-papiers de l'hôte (service HGCM) sont faits depuis la boucle d'entrée de Presentation Manager, toutes les 300 ms. Pendant qu'on attend l'hôte, ni la souris ni le clavier ne sont lus. VBOXGST.DLL attendait la fin d'un appel jusqu'à 5 secondes. Si le service ne répondait pas au démarrage, cette attente se répétait jusqu'à cinq fois. Pendant ce temps, le bureau était figé : pointeur très lent, clavier sans réponse. VBOXGST n'attend plus que 200 ms. Au-delà, l'appel reste chez l'hôte et se termine plus tard : son résultat (connexion, texte de l'hôte, réponse à une lecture) est traité à la vérification suivante, et une annonce de nouveau texte faite entre-temps part dès que l'appel précédent est fini. Sans réponse pendant 15 s, le presse-papiers partagé est coupé pour la session, comme avant.

Essayé dans OS2-Zero (QEMU, simulateur de l'hôte sur COM2) : un texte de l'hôte collé dans une Fenêtre OS/2, et l'écran de la fenêtre copié (Ctrl+Inser) et reçu par l'hôte. Le cas d'un hôte lent ne peut pas être reproduit hors de VirtualBox.

<b>Corrigé (demande 152, suite : pointeur par saccades après une session plein écran).</b> La lenteur est revenue avec la correction précédente en place, presse-papiers partagé actif ou coupé : après les Échecs, Mahjongg, puis North Commander en graphique et dans une session « OS/2 plein écran », le retour au bureau rendait le pointeur très lent. Indices de l'utilisateur : le pointeur avance <i>par saccades</i> (la distance est juste), le clavier reste rapide (les flèches entre les icônes Arrêt et Technologie répondent tout de suite) et le Gestionnaire des tâches montre UC 0 %, 4 processus, 5 fils. Ce n'était donc ni le processeur ni l'hôte, mais le chemin de la souris. La cause est dans <b>MOUCALLS.DLL</b>, commune à tous les programmes : elle n'avait qu'<b>un seul état</b> (masque des événements, échelle, seuils, état, forme du pointeur, file) pour toutes les sessions. North Commander et EDIT, en plein écran, ne demandent que les événements des boutons (<code>MouSetEventMask</code> 031Eh : sans 01h, le déplacement sans bouton). En revenant au bureau, ce masque restait celui de Presentation Manager : MOUCALLS jetait tous les déplacements sans bouton, PMWIN ne recevait plus de <code>WM_MOUSEMOVE</code>, et le pointeur ne bougeait que lorsqu'un programme demandait sa position (<code>WinQueryPointerPos</code> du LaunchPad, toutes les 400 ms) : d'où les saccades. Le premier cas (TURBO, QP, EDIT, 123) comptait aussi EDIT, qui n'ouvre la souris qu'en plein écran. Le chemin est le même avec la souris absolue de VirtualBox (VMMDev) : le paquet PS/2 qui l'annonce passait par le même filtre.

Correction : comme les groupes d'écrans d'OS/2, <b>chaque session a sa souris</b> dans MOUCALLS (position, échelle, seuils, masque, état, forme et dessin du pointeur, file de 64 événements) ; l'état de la session de l'appelant (<code>KrnSesCtl</code> 1) est chargé à chaque appel. La première ouverture d'une session repart des valeurs par défaut (masque 7Fh). Seule la session au premier plan lit les paquets du noyau (avant, seule la session de PM s'en abstenait : un programme resté dans une session plein écran mise en arrière-plan pouvait prendre les paquets de PM). Le pointeur du mode texte disparaît à la dernière fermeture de <i>sa</i> session.

Essais dans QEMU (souris PS/2, sans KVM) : session « Invite de commandes OS/2 » plein écran, <code>nc</code>, F10 et Oui, <code>EXIT</code>, puis pointeur posé sur le bord gauche du dossier Jeux. Avec l'ancienne MOUCALLS, il reste une flèche (aucun <code>WM_MOUSEMOVE</code> : PMWIN ne voit pas le bord) ; avec la nouvelle, il devient la flèche de taille. Même essai réussi après EDIT plein écran, et avec North Commander laissé ouvert dans sa session (Alt+Échap vers le bureau). La souris de North Commander plein écran (clic sur une ligne des panneaux) et celle d'EDIT fonctionnent ; <code>TESTMOU</code> réussit ses 60 vérifications. La correction n'a pas pu être essayée dans VirtualBox même.

<table>
	<tr>
		<td align="center"><img width="640" height="480" alt="Avant : pointeur sur le bord du dossier Jeux après North Commander plein écran, resté une flèche" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOURIS152_AVANT.png" /><br><i>Avant : après North Commander plein écran, le pointeur posé sur le bord du dossier reste une flèche (PM ne reçoit plus les déplacements)</i></td>
	</tr>
	<tr>
		<td align="center"><img width="640" height="480" alt="Après : la flèche de taille apparaît sur le bord du dossier Jeux" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOURIS152_APRES.png" /><br><i>Après : même séquence, la flèche de taille apparaît sur le bord</i></td>
	</tr>
</table>

<b>À relever dans VirtualBox si la lenteur revenait</b> : la souris est-elle par saccades (environ deux fois par seconde) ou simplement lente ; le clavier reste-t-il rapide ; le Gestionnaire des tâches, onglet Processus (colonne UC, tri par processeur), montre-t-il un programme qui prend le processeur ; quels programmes plein écran ou en Fenêtre OS/2 ont été ouverts juste avant.

## VirtualBox : mode intégré (Host+L)

<b>Nouveau.</b> Le menu <b>Écran → Mode intégré</b> (Host+L) de VirtualBox n'est plus grisé : OS2-Zero l'annonce à l'hôte comme les Additions invitées. En mode intégré, le fond du bureau d'OS2-Zero disparaît : les fenêtres d'OS2-Zero (dossiers, programmes, LaunchPad, menus) s'affichent directement sur le bureau de l'hôte, mêlées à ses propres fenêtres. Rien à installer ni à régler dans OS2-Zero ; Host+L de nouveau revient à la fenêtre normale.

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td><b>VBOXGST.DLL</b></td><td>Annonce la possibilité <code>VMMDEV_GUEST_SUPPORTS_SEAMLESS</code> (SetGuestCapabilities, avec le graphisme) et la facilité 1000 « Seamless » active (ReportGuestStatus) : l'hôte rend le menu disponible. Il écoute l'événement <code>SEAMLESS_MODE_CHANGE_REQUEST</code> (8) et lit le mode demandé par <code>GetSeamlessChangeRequest</code> (requête 73 : 0 arrêt, 1 région visible, 2 fenêtres de l'hôte, ce dernier non géré). Commande 8 de <code>VBOXGUESTREQUEST</code> : le mode ; commande 9 : envoi de la région visible par <code>VideoSetVisibleRegion</code> (requête 71 : en-tête, nombre de rectangles, puis <code>RTRECT</code> xLeft, yTop, xRight, yBottom, origine en haut à gauche ; 128 rectangles au plus).</td></tr>
	<tr><td><b>PMWIN.DLL</b></td><td>Tant que l'hôte demande le mode 1 : les rectangles des fenêtres de premier niveau visibles (enfants du bureau de PM, limités à l'écran), sans le fond du bureau du Workplace Shell (classe <code>WPDesktop</code>). La région est renvoyée dès qu'elle change (fenêtre ouverte, fermée, déplacée, redimensionnée, réduite, menu ouvert, taille de l'écran), et aussi toutes les secondes sans changement (corrigé, voir plus bas) ; elle est vérifiée toutes les 100 ms en mode intégré (300 ms sinon).</td></tr>
	<tr><td>Écran</td><td>En mode intégré, VirtualBox demande la taille du bureau de l'hôte : PMWIN y passe l'écran comme pour « Ajuster automatiquement la taille de l'écran ». Les icônes du bureau d'OS2-Zero ne se voient plus (elles sont sur le fond) : le LaunchPad, la Liste des fenêtres et les dossiers déjà ouverts restent accessibles.</td></tr>
</table>

Essais : QEMU n'a pas de VMMDev. Le calcul de la région a été vérifié dans QEMU avec une copie d'essai de VBOXGST.DLL (non livrée) qui, en mode simulateur (<code>SET VBOXSIM=COM2</code>), se met d'elle-même en mode intégré et écrit les rectangles reçus sur le port COM2 : au démarrage, un seul rectangle, celui du LaunchPad (194,407 – 446,472), le fond du bureau étant exclu ; après l'ouverture du dossier Loisirs, un deuxième rectangle (154,54 – 574,354), exactement celui de sa fenêtre ; rien n'est renvoyé tant que rien ne bouge. Les requêtes au vrai VMMDev (capacités, événement 8, requêtes 71 et 73) suivent les définitions de <code>VMMDev.h</code> ; <b>le mode intégré n'a pas encore été essayé dans VirtualBox</b>.

<b>Corrigé : rien ne s'affichait en mode intégré.</b> En passant en mode intégré, le fond du bureau disparaissait comme prévu, mais on ne voyait plus aucune fenêtre, pas même celle du programme actif. La lecture du code de VirtualBox (<code>DisplayImpl.cpp</code>, <code>UIFrameBuffer.cpp</code>) explique pourquoi : l'interface de VirtualBox refuse la région visible (<code>SetVisibleRegion</code> rend E_FAIL sans la garder) pendant qu'elle remplace sa fenêtre normale par la fenêtre du mode intégré, et cette fenêtre commence avec une région vide. Le module Display ne renvoie la dernière région qu'au prochain changement de taille de l'écran. OS2-Zero, lui, ne renvoyait la région que lorsqu'elle changeait. Si elle arrivait pendant la bascule, elle était perdue, et rien ne la renvoyait tant qu'aucune fenêtre ne bougeait. Or, sans rien à l'écran, on ne peut rien déplacer. Maintenant :
<ul>
	<li><b>PMWIN.DLL</b> renvoie la région toutes les secondes en mode intégré, même sans changement, et aussitôt après un changement de mode de l'écran demandé par l'hôte (nouvelle taille) ;</li>
	<li><b>VBOXGST.DLL</b> tient un diagnostic, montré dans le Gestionnaire de périphériques (description du « VirtualBox Guest Service ») : <code>mode integre : actif (N envoi(s), R refus, K rect.)</code>, avec le code d'erreur de la dernière requête si l'hôte l'a refusée. Si le mode intégré reste vide, ces nombres disent si la région part (N augmente chaque seconde), si l'hôte la refuse (R) ou si elle est vide (0 rect.).</li>
</ul>
Essai : dans QEMU (sans VMMDev), le bureau démarre normalement avec ces DLL. <b>Pas encore essayé dans VirtualBox</b> : c'est l'essai qui dira si la correction suffit.

## Presse-papiers du système : plein écran, Fenêtre OS/2, bash, Bloc-notes

<b>Nouveau.</b> Le presse-papiers (et donc celui de l'hôte VirtualBox) sert maintenant partout, pas seulement dans les fenêtres de Presentation Manager : dans <b>OS/2 Plein écran</b> (CMD.EXE), <b>Bash plein écran</b> et tout programme en mode texte plein écran, dans la <b>Fenêtre OS/2</b> et <b>Bash en fenêtre</b>, dans <b>bash</b> par les commandes <code>xclip</code> et <code>xsel</code>, et dans le <b>Bloc-notes</b> par les touches d'OS/2. Un texte copié sur l'hôte se colle dans une session plein écran ; un texte marqué dans une session plein écran se colle sur l'hôte ou dans un programme de PM.

<table>
	<tr><th>Où</th><th>Copier</th><th>Coller</th></tr>
	<tr><td>Session plein écran en mode texte (OS/2 Plein écran, Bash plein écran, programmes en mode texte)</td><td><b>Ctrl+Inser</b> : mode de marquage, un rectangle en vidéo inverse part du curseur ; les flèches, Début, Fin, Pg.Préc. et Pg.Suiv. en déplacent le coin, Ctrl+A prend tout l'écran ; <b>Entrée</b> (ou Ctrl+Inser) copie le rectangle (lignes sans les espaces de droite), Échap abandonne. Pendant le marquage, les touches ne vont pas au programme.</td><td><b>Maj+Inser</b> : le texte est tapé au clavier de la session (Entrée à chaque fin de ligne, 1 600 caractères par seconde) ; Échap arrête un long collage.</td></tr>
	<tr><td>Fenêtre OS/2, Bash en fenêtre, Fenêtre DOS (PMVIOP.DLL)</td><td><b>Ctrl+Inser</b> : le rectangle marqué à la souris (menu Marquer), ou tout l'écran s'il n'y en a pas ; menu Copier, Tout copier</td><td><b>Maj+Inser</b> ou menu Coller : jusqu'à 8 Ko (255 caractères auparavant)</td></tr>
	<tr><td>bash</td><td><code>commande | xclip</code>, <code>xclip fichier</code>, <code>xsel -i</code> (les LF deviennent CR LF)</td><td><code>xclip -o</code>, <code>xsel -o</code> (ou <code>xsel</code> seul quand l'entrée n'est pas redirigée) ; <code>xsel -c</code> vide le presse-papiers</td></tr>
	<tr><td>Bloc-notes</td><td>Ctrl+C, <b>Ctrl+Inser</b> ; couper : Ctrl+X, <b>Maj+Suppr</b></td><td>Ctrl+V, <b>Maj+Inser</b></td></tr>
</table>

<img width="720" height="400" alt="OS2-Zero : Bash plein écran, un rectangle marqué par Ctrl+Inser" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PLEIN_ECRAN_MARQUER.png" />

<img width="640" height="480" alt="OS2-Zero : Fenêtre OS/2, texte de l'hôte collé par Maj+Inser et menu avec Copier Ctrl+Inser et Coller Maj+Inser" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FENETRE_OS2_COLLER.png" />

<img width="640" height="480" alt="OS2-Zero : texte de l'hôte collé dans le Bloc-notes par Maj+Inser" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BLOCNOTES_MAJINSER.png" />

Fonctionnement :
<ul>
	<li><b>Noyau (partie 6a de OS2KRNL.PAS)</b> : un texte de 32 Ko au plus, commun à tout le système, avec un numéro de version qui change à chaque copie : <code>KrnTaskCtl 140</code> le remplace, <code>141</code> le lit, <code>142</code> rend la version. L'interruption du clavier reconnaît Maj+Inser et Ctrl+Inser quand une session plein écran en mode texte est au premier plan (ni PM, ni la machine DOS). Le collage est versé dans la file du clavier de la session par la minuterie (16 caractères par tic). Le marquage écrit dans l'écran de la session : la mémoire du VGA (B8000h) n'est visible que dans la table de pages du noyau ou de la session au premier plan, et l'interruption peut tomber pendant une tâche d'une autre session. Le noyau met donc sa propre table de pages dans le répertoire le temps du dessin, comme lors d'un changement de session.</li>
	<li><b>PMWIN.DLL</b> : le presse-papiers de PM et celui du noyau sont tenus égaux dans les deux sens. <code>WinSetClipbrdData CF_TEXT</code> recopie le texte au noyau. Toutes les 300 ms, un texte copié hors de PM (version changée) devient le contenu <code>CF_TEXT</code> de PM et part vers l'hôte VirtualBox. La vérification de l'hôte continue quand une session plein écran est au premier plan ; seuls les changements de taille de l'écran attendent le retour de PM.</li>
	<li><b>PMVIOP.DLL</b> : Maj+Inser et Ctrl+Inser dans la fenêtre ; tampon de collage de 8 Ko par fenêtre.</li>
	<li><b>bash</b> : <code>xclip</code> et <code>xsel</code> sont des commandes internes (dans BASH.PAS), avec les options de X11 acceptées : <code>-selection clipboard</code>, <code>-b</code>, <code>-p</code>, etc. Il n'y a qu'une sélection.</li>
</ul>

Essais dans QEMU, avec le simulateur de l'hôte sur COM2 (<code>SET VBOXSIM=COM2</code>) :
<ul>
	<li>Textes de l'hôte collés par Maj+Inser dans OS/2 Plein écran, y compris un texte arrivé pendant que la session plein écran était au premier plan (commandes <code>echo</code> exécutées, plusieurs lignes).</li>
	<li>Rectangle marqué par Ctrl+Inser dans la liste de DIR et dans Bash plein écran, puis reçu par l'hôte.</li>
	<li>Fenêtre OS/2 : collage de deux lignes par Maj+Inser, Ctrl+Inser (tout l'écran) reçu par l'hôte.</li>
	<li>Bloc-notes : Maj+Inser colle deux lignes ; une ligne choisie par Maj+Haut puis copiée par Ctrl+Inser est reçue par l'hôte.</li>
	<li>bash :
		<ul>
			<li><code>echo ... | xclip</code> puis <code>xclip -o</code> rend deux lignes, que l'hôte reçoit aussi ;</li>
			<li><code>xsel -o | WC -l</code> donne 2 ;</li>
			<li><code>echo abc | xsel -i</code> puis <code>xsel</code> rend abc ;</li>
			<li><code>xsel -c</code> vide le presse-papiers ;</li>
			<li><code>xclip fichier</code> fonctionne ;</li>
			<li><code>xclip -h</code> affiche l'aide.</li>
		</ul>
	</li>
</ul>

## VMware Workstation : VMware Tools d'OS/2-0


Sous <b>VMware Workstation</b> (et VMware Player, Fusion, ESXi), OS/2-0 a aussi ses pilotes, comme les « VMware Tools » :

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td><b>VMWTOOLS.DLL</b> (DLL/VMWTOOLS.PAS)</td><td>VMware Tools d'OS/2-0 : porte dérobée de VMware (port 5658h, nombre magique 564D5868h ; GETVERSION), souris <b>vmmouse</b> (ABSPOINTER : READ_ID, REQUEST_ABSOLUTE, file des paquets) et canal <b>GuestRPC</b> (RPCI pour parler à l'hôte, TCLO pour en recevoir les ordres) : version des Tools (<code>tools.set.version</code>), capacités (<code>tools.capability.resolution_set</code>, <code>resolution_server toolbox</code>, <code>resolution_min</code>), réponses à <code>reset</code>, <code>ping</code>, <code>Capabilities_Register</code>, <code>Set_Option</code> et <b><code>Resolution_Set</code></b> (taille de l'écran voulue par l'hôte). Chargé par MOUCALLS.DLL et PMWIN.DLL seulement si la porte dérobée répond <b>et</b> que la carte VMware SVGA II est sur le bus PCI (QEMU répond aussi à la porte dérobée).</td></tr>
	<tr><td>Souris</td><td>MOUCALLS.DLL lit la position absolue de la vmmouse (0..65535) et ses boutons à chaque paquet PS/2 : le pointeur d'OS/2-0 suit exactement celui de l'hôte, qui le masque au-dessus de la machine — un seul pointeur, sans capture (Ctrl+Alt) ni pointeur en double.</td></tr>
	<tr><td>Carte graphique <b>VMware SVGA II</b></td><td>VIOCALLS.DLL programme la carte (PCI 15AD:0405) par ses registres (ports BAR0 : index et valeur ; identification SVGA_ID_2) : n'importe quelle résolution jusqu'au maximum de la carte, en 32 bits par pel, mémoire linéaire (FB_START + FB_OFFSET, BYTES_PER_LINE), file de commandes (FIFO : MIN, MAX, NEXT_CMD, STOP) ; PMWIN.DLL envoie au plus toutes les 30 ms la commande UPDATE pour que l'hôte recopie l'écran, et un curseur matériel transparent (DEFINE_CURSOR) est défini si la carte en a. Sous VMware, le bureau passe en 32 bits dès le démarrage, puis prend la taille que VMware Workstation demande (fenêtre redimensionnée, « Ajuster l'invité maintenant », plein écran, menu Affichage → Taille automatique) : le bureau et le LaunchPad se réorganisent.</td></tr>
	<tr><td>Carte réseau</td><td>Les cartes de VMware Workstation : <b>vlance</b> (AMD PCnet-PCI II : PCNET.DLL), <b>e1000</b> (Intel 82545EM : E1000.DLL) et <b>e1000e</b> (Intel 82574L : E1000.DLL), avec la pile TCP/IP (DHCP du NAT de VMware). La carte paravirtuelle VMXNET3 n'a pas de pilote : choisir e1000 ou vlance (<code>ethernet0.virtualDev = "e1000"</code> dans le fichier .vmx).</td></tr>
	<tr><td>Gestionnaire de périphériques</td><td>Sous VMware : « VMware Tools d'OS/2-0 » (VMWTOOLS.DLL : version de la machine virtuelle, souris absolue, canal des Tools et nombre d'ordres reçus de l'hôte), « Souris VMware (PS/2 + vmmouse absolue) », « Adaptateur graphique VMware SVGA II » (pilote SVGA II de VIOCALLS.DLL), carte réseau VMware (vlance ou e1000), et le reste du matériel de VMware (VMCI, ponts PCI Express, USB, SATA, VMXNET3).</td></tr>
</table>

<img width="800" height="600" alt="OS/2-0 sous VMware : le Gestionnaire de périphériques" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VMWARE.png" />

Réglages conseillés de la machine virtuelle : système invité « OS/2 » (ou « Autre »), carte réseau e1000 ou vlance (NAT), mémoire 64 Mo ou plus. Rien à installer : VMWTOOLS.DLL est chargé dès qu'il trouve VMware. Dans QEMU, <code>-vga vmware</code> donne la même carte SVGA II et la même souris vmmouse (QEMU n'a pas le canal GuestRPC : pas de Resolution_Set) :

<pre>qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d -vga vmware -nic user,model=pcnet</pre>

## Sessions DOS : machine virtuelle 8086 (Turbo Pascal, DPMI, EMS, XMS)


Comme OS/2 2.0, OS/2-0 exécute les programmes <b>MS-DOS</b> (fichiers <b>.COM</b>, et <b>.EXE</b> sans en-tête PE ni NE) dans une <b>machine virtuelle DOS</b> en <b>mode virtuel 8086</b>. Le moniteur, le BIOS, le DOS, la souris, XMS, EMS et le serveur DPMI viennent de la machine virtuelle de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a> (KERNEL/VMM32.PAS, partie 17), adaptés au noyau d'OS/2-0 (partie 13b de KERNEL/OS2KRNL.PAS). On lance un programme DOS depuis l'invite de commandes OS/2 (CMD.EXE l'attend, comme un programme OS/2), depuis un dossier du bureau, ou on ouvre <b>Fenêtre DOS</b> ou <b>DOS plein écran</b> (dossier Système OS2-Zero) : l'interpréteur de commandes intégré de la machine (COMMAND.COM : DIR, CD, COPY, DEL, MD, RD, REN, TYPE, SET, VER, EXIT, programmes...).

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td>Mode virtuel 8086</td><td>Une tâche du noyau exécute le code 16 bits (EFLAGS.VM, IOPL 0). Le processeur a maintenant une <b>TSS</b> (pile de l'anneau 0 de chaque tâche, ESP0 changé avec la tâche) et une <b>LDT</b> (sélecteurs des clients DPMI) ; les procédures <i>Interrupt</i> du noyau rechargent DS et ES (compilateur OS2PC), car une interruption peut survenir en mode V86 ou en anneau 3. L'horloge partage le temps entre la machine et les autres tâches.</td></tr>
	<tr><td>Mémoire</td><td>Le premier mégaoctet de la machine est projeté par la <b>table de pages de sa session</b> (entrée 0 du répertoire de pages, qui suit la session) : 0 à 9FFFFh, B0000h à B7FFFh et C0000h à FFFFFh sont 1 Mo de mémoire physique de la machine ; A0000h à AFFFFh et B8000h à BFFFFh sont l'écran de la session (la carte au premier plan, le tampon de la session sinon). Les tâches du noyau gardent les pages d'identité (CtxSwitch change l'entrée 0 après le changement de pile).</td></tr>
	<tr><td>Moniteur</td><td>INT, IRET, PUSHF, POPF, CLI, STI, HLT, IN, OUT provoquent une faute de protection générale émulée ; IF virtuel ; horloge (INT 08h, 1Ch, minuterie reprogrammable), clavier (INT 09h, port 60h : les codes de balayage de la session au premier plan) et souris PS/2 sont des interruptions virtuelles.</td></tr>
	<tr><td>BIOS et DOS 5.00</td><td>BIOS écrit en Pascal (INT 10h, 11h, 12h, 13h, 15h, 16h, 1Ah, zone de données), DOS (INT 21h : mémoire MCB, PSP, chargement des .COM et .EXE, EXEC, fichiers du noyau sur toutes les unités, recherche, répertoire courant par unité, pays...), INT 2Fh, souris INT 33h (pointeur en mode texte).</td></tr>
	<tr><td><b>Fenêtre DOS</b></td><td>Comme sous OS/2, la session DOS s'exécute dans une <b>fenêtre de Presentation Manager</b>, à côté des programmes OS/2 : PMVIOP.DLL (bouclier VIO) relit l'écran de la session et y dessine les lignes changées et le curseur ; les touches de la fenêtre vont au clavier de la machine (le code « traduit » de PM, Ctrl+F9 = 66h par exemple, redevient le code matériel de la touche, avec Maj, Ctrl et Alt du message WM_CHAR) et la souris va au pilote INT 33h de la machine (position en cellules, boutons ; KrnSesCtl 21). Un programme qui passe en <b>mode graphique</b> fait passer la session en plein écran ; elle revient dans sa fenêtre quand il retourne au mode texte. Les raccourcis du système (Alt+F4, Alt+F5, Alt+F9, Alt+F10) restent à PM, comme sous OS/2 : on utilise alors les menus du programme. Depuis la demande 148, F10 et Alt seul vont au programme de la fenêtre et Alt+Espace ouvre le menu système (voir <a href="Presentation-Manager#bibliothèque-pmviopdll-et-fenêtres-os2">PMVIOP.DLL</a> ; essayé avec des programmes OS/2 en mode texte, pas encore avec une session DOS).</td></tr>
	<tr><td>Écran plein écran</td><td>Au premier plan, la session utilise directement la carte VGA : mode texte dans B8000h, <b>modes graphiques par le vrai BIOS</b> (appel en mode réel, BDA vidéo et tampons recopiés) et ports de la carte (3B0h à 3DFh) ; le haut-parleur (port 61h, canal 2 de la minuterie) aussi. À l'arrière-plan (Ctrl+Échap, Alt+Échap), un programme en mode texte continue dans le tampon de la session ; un programme en mode graphique est suspendu, ses plans, son mode et sa palette sont sauvés et rendus à son retour.</td></tr>
	<tr><td>XMS 3.0, EMS 4.0, DPMI 0.9</td><td>Mémoire étendue XMS (INT 2Fh 4300h/4310h, blocs pris dans la mémoire physique), mémoire paginée EMS (INT 67h, cadre en E000h projeté par la table de pages de la session), serveur <b>DPMI</b> (INT 2Fh 1687h, client 16 ou 32 bits en anneau 3, services de l'INT 31h, extensions MS-DOS) : les programmes de Borland Pascal en mode protégé (RTM.EXE, DPMI16BI.OVL) comme <b>TPX.EXE</b> fonctionnent.</td></tr>
	<tr><td>Disquette A:</td><td>Lecteur A: (contrôleur 765, DMA, IRQ 6) en <b>FAT12</b> (et FAT16), en lecture, vu par toutes les API de fichiers du noyau (CMD et sessions DOS) ; un changement de disquette est détecté (DSKCHG).</td></tr>
	<tr><td><b>TESTVDM.EXE</b> (DLL/TESTVDM.PAS)</td><td>Programme MS-DOS 16 bits compilé par <b>OS2PC -CD</b> : 36 vérifications (version, fichiers, recherche, mémoire, BIOS, souris, XMS, EMS, DPMI).</td></tr>
</table>

<b>Turbo Pascal 7</b> s'installe depuis ses quatre disquettes : <i>qemu-system-i386 ... -fda Disk01.img</i>, puis <b>A:</b> et <b>INSTALL</b> dans une fenêtre DOS ou l'invite de commandes ; on change de disquette dans le moniteur de QEMU (<i>change floppy0 Disk02.img</i>) quand l'installateur la demande. L'EDI (<b>TURBO</b>) fonctionne entièrement, dans sa fenêtre du bureau comme en plein écran : édition, menus au clavier et à la souris, compilation et exécution (Ctrl+F9), écran utilisateur (Alt+F5 en plein écran, menu Debug - User screen dans une fenêtre) ; le compilateur <b>TPC</b>, les programmes graphiques comme <b>BGIDEMO</b> (VGA 640 x 480, pilote EGAVGA.BGI) et l'EDI en mode protégé <b>TPX</b> (DPMI, plus de 34 Mo de mémoire protégée libre).

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOS_TURBO.png" width="400" alt="EDI de Turbo Pascal 7 dans une fenêtre DOS"><br><i>L'EDI de Turbo Pascal 7 dans une fenêtre DOS du bureau</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOS_SORTIE.png" width="400" alt="Programme compilé et exécuté"><br><i>Le programme compilé et exécuté (Ctrl+F9) : écran utilisateur</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOS_SOURIS.png" width="400" alt="Souris dans la fenêtre DOS"><br><i>Menu Edit ouvert à la souris, dans la fenêtre</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOS_TPX.png" width="400" alt="TPX.EXE dans une fenêtre DOS"><br><i>TPX.EXE (DPMI) dans une fenêtre : 34 Mo de mémoire protégée libre</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOS_INSTALL.png" width="400" alt="Installation de Turbo Pascal 7"><br><i>INSTALL.EXE depuis la disquette A:, dans une fenêtre</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOS_BGIDEMO.png" width="400" alt="BGIDEMO"><br><i>BGIDEMO (VGA 640x480 16 couleurs) : le mode graphique passe en plein écran</i></td>
	</tr>
</table>

Limites : une seule session DOS à la fois ; les modes graphiques s'affichent en plein écran seulement (pas dans une fenêtre) ; la disquette est en lecture seule ; pas de carte son émulée pour la machine (le haut-parleur seulement) ; pas de modes VESA pour les programmes DOS ; la zone haute (HMA) n'est pas disponible ; seuls des clients DPMI 16 bits (Borland Pascal) ont été essayés.

<b>.EXE sans en-tête MZ et clavier après une bascule.</b> Comme MS-DOS, la machine charge comme un .COM un fichier .EXE qui ne commence pas par <b>MZ</b> : des jeux des années 1980 sont des images .COM renommées en .EXE (un module OS/2 nu, LX, LE, NE ou PE, n'en est pas un ; <b>DosQueryAppType</b> rend alors « programme DOS »). Les jeux CGA de cette époque (mode 4, 320 x 200 en 4 couleurs, palette par le port 3D9h, haut-parleur par les ports 42h, 43h et 61h, cadence par INT 1Ah) fonctionnent dans la session plein écran. Le noyau vide en outre le contrôleur 8042 après chaque appel du BIOS en mode réel : KERNEL/BIOSCALL.ASM réinitialise les 8259 autour de l'appel, et une touche relâchée pendant ce temps (Alt+Échap vers une session DOS graphique, dont le mode est remis par le BIOS) perdait son interruption, ce qui bloquait le clavier et la souris.

## Paramètres DOS d'un objet programme (comme OS/2 Warp 3)


<b>Nouveau.</b> Comme sous OS/2 Warp 3, un objet programme du bureau (un .EXE ou un .COM d'un dossier, <b>Fenêtre DOS</b>, <b>DOS plein écran</b>, <b>DOS à partir de A:</b>) a un carnet <b>Paramètres</b> (menu contextuel -&gt; <b>Propriétés</b>) avec trois onglets :

<ul>
<li><b>Programme</b> : chemin et nom du fichier, paramètres, répertoire de travail ;</li>
<li><b>Session</b> : OS/2 plein écran, Fenêtre OS/2, DOS plein écran, Fenêtre DOS ou Presentation Manager (selon le genre du programme), « Fermer la fenêtre à la fin » et, pour un programme DOS, le bouton <b>Paramètres DOS...</b> ;</li>
<li><b>Général</b> : titre de l'objet (et de sa session).</li>
</ul>

<b>Paramètres DOS...</b> ouvre d'abord, comme Warp 3, la boîte des <b>catégories</b> (Clavier, Mémoire, Souris et écran tactile, Imprimante, Affichage, Autres paramètres DOS, Tous les paramètres DOS), puis la boîte des paramètres : la liste à gauche, la valeur (Activé/Désactivé, nombre avec + et -, liste de choix, texte ou liste de lignes) et une description à droite, qui dit aussi ce qu'OS2-Zero fait du paramètre (« appliqué » ou « pas encore appliqué »). Les boutons : <b>Enregistrer</b>, <b>Par défaut</b>, <b>Annuler</b>, <b>Imprimer...</b> (la liste dans un fichier texte NOM=VALEUR, par défaut PARAMDOS.TXT), <b>Charger...</b> (relit un tel fichier) et <b>Aide</b>. La boîte connaît les <b>52 paramètres DOS de Warp 3</b> (sans les WIN_* de WIN-OS/2), avec leurs valeurs par défaut et leurs bornes. <b>Nouveau (demande 221)</b> : elle connaît en plus <b>DOS_LFN</b> (catégorie Autres paramètres DOS), qui n'existe pas dans Warp 3.

Les valeurs différentes du défaut sont gardées dans <b>OS2.INI</b> (application PMSHELL_PGM, clé « objet nom »). Au lancement, le bureau les passe dans le bloc d'environnement de <b>DosExecPgm</b> (lignes NOM=VALEUR) ; le noyau les retire de l'environnement (CreateProcessA, VsTake) et les applique à la machine virtuelle DOS (LoadDosProgram, VsLoad), après les <code>SET DOS_RMSIZE=...</code> du système (CONFIG.SYS ou invite de commandes), qui valent pour toutes les sessions DOS.

<table>
	<tr><th>Appliqués par la machine virtuelle (22, plus DOS_LFN)</th><td>KBD_CTRL_BYPASS, DOS_RMSIZE, DOS_HIGH (en partie, voir plus bas), DOS_UMB, DPMI_DOS_API, DPMI_MEMORY_LIMIT, EMS_FRAME_LOCATION, EMS_MEMORY_LIMIT, XMS_HANDLES, XMS_MEMORY_LIMIT, XMS_MINIMUM_HMA, DOS_AUTOEXEC, DOS_BACKGROUND_EXECUTION, DOS_BREAK, DOS_FILES, DOS_LASTDRIVE, DOS_SHELL, DOS_STARTUP_DRIVE, DOS_VERSION, HW_NOSOUND, IDLE_SECONDS, IDLE_SENSITIVITY ; <b>nouveau (demande 221)</b> : DOS_LFN, propre à OS2-Zero (voir <a href="#noms-longs-dans-les-sessions-dos--dos_lfn-int-21h-fonction-71h">Noms longs dans les sessions DOS</a>)</td></tr>
	<tr><th>Gardés avec l'objet, pas encore appliqués (30)</th><td>KBD_ALTHOME_BYPASS, KBD_BUFFER_EXTEND, KBD_RATE_LOCK, DPMI_NETWORK_BUFF_SIZE, EMS_HIGH_OS_MAP_REGION, EMS_LOW_OS_MAP_REGION, MEM_EXCLUDE_REGIONS, MEM_INCLUDE_REGIONS, MOUSE_EXCLUSIVE_ACCESS, TOUCH_EXCLUSIVE_ACCESS, PRINT_SEPARATE_OUTPUT, PRINT_TIMEOUT, VIDEO_8514A_XGA_IOTRAP, VIDEO_FASTPASTE, VIDEO_MODE_RESTRICTION, VIDEO_ONDEMAND_MEMORY, VIDEO_RETRACE_EMULATION, VIDEO_ROM_EMULATION, VIDEO_SWITCH_NOTIFICATION, VIDEO_WINDOW_REFRESH, COM_DIRECT_ACCESS, COM_HOLD, COM_RECEIVE_BUFFER_FLUSH, COM_SELECT, DOS_DEVICE, DOS_FCBS, DOS_FCBS_KEEP, HW_ROM_TO_RAM, HW_TIMER, INT_DURING_IO</td></tr>
</table>

Essai dans QEMU : DOS_RMSIZE ramené de 640 à 512 Ko (bouton - huit fois, Enregistrer), puis DOS plein écran et <b>MEM</b> : 524 288 octets de mémoire conventionnelle et 517 472 disponibles (655 360 et 648 544 avec la valeur par défaut). La commande MEM de l'interpréteur intégré affiche maintenant la vraie taille de la mémoire conventionnelle (DOS_RMSIZE) au lieu d'un 655 360 fixe.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSSET_PROGRAMME.png" width="400" alt="Carnet Paramètres, onglet Programme"><br><i>Paramètres de « DOS plein écran » : onglet Programme</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSSET_SESSION.png" width="400" alt="Onglet Session"><br><i>Onglet Session et bouton Paramètres DOS...</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSSET_CATEGORIES.png" width="400" alt="Catégories des paramètres DOS"><br><i>Les catégories, comme dans OS/2 Warp 3</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSSET_TOUS.png" width="400" alt="Tous les paramètres DOS"><br><i>Tous les paramètres DOS : valeur et description</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSSET_RMSIZE.png" width="400" alt="DOS_RMSIZE à 512"><br><i>DOS_RMSIZE ramené à 512 Ko (valeur modifiée)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSSET_MEM.png" width="400" alt="MEM dans la session DOS"><br><i>MEM dans la session lancée ensuite : 524 288 octets</i></td>
	</tr>
</table>

Limites : les paramètres de la seconde ligne du tableau sont gardés et transmis à la session, mais la machine virtuelle ne s'en sert pas encore ; la conservation des valeurs après un redémarrage n'a pas encore été vérifiée. (<b>Corrigé</b> : DOS_HIGH, DOS_UMB et DPMI_DOS_API, autrefois dans cette ligne, sont maintenant appliqués ; voir ci-dessous.)

<b>Nouveau : DOS_HIGH, DOS_UMB et DPMI_DOS_API appliqués.</b>

<ul>
	<li><b>DOS_HIGH</b> (ON/OFF, défaut OFF) : à ON, INT 21h 3306h signale DOS en HMA (DH bit 4), le pilote XMS dit la HMA présente mais occupée (fonction 00h : DX=1 ; 01h : erreur 91h) et MEM affiche « MS-DOS reside dans la zone de memoire haute (HMA) ». XMS_MINIMUM_HMA garde son effet à OFF (erreur 92h pour une demande plus petite). Le DOS intégré d'OS2-Zero est écrit dans le noyau et n'occupe que 512 octets en 0600h : il n'y a rien à déplacer, et la mémoire conventionnelle libre (environ 648 Ko) est la même à ON et à OFF ; elle vaut déjà mieux que Warp avec DOS=HIGH,UMB. La HMA elle-même reste au noyau, lié à 1 Mo.</li>
	<li><b>DOS_UMB</b> (ON/OFF, défaut OFF) : la mémoire libre de la machine entre C800h et EFFFh, sans le cadre EMS, forme les blocs de mémoire supérieure (96 Ko avec le cadre en E000h, 160 Ko sans EMS ; deux zones si le cadre est au milieu, par exemple D000h). À ON, le DOS les gère comme MS-DOS 5 avec DOS=UMB : chaîne de MCB (blocs « SC » du système pour l'écran, la ROM et le cadre EMS), INT 21h 5802h/5803h (lien), stratégies 5801h 40h/80h, <code>LOADHIGH</code>/<code>LH</code> (le programme et son environnement vont dans la plus grande UMB s'ils y tiennent). MEM affiche la mémoire supérieure, et MEM /C, /D et /F montrent les blocs sous « -- memoire superieure (UMB) -- ». Le pilote XMS refuse alors ses fonctions 10h à 12h (B1h, B2h), comme HIMEM+EMM386. À OFF, ce sont les programmes qui obtiennent ces zones par XMS (10h demande, 11h libère, 12h change la taille) et MEM affiche ce qui reste libre pour XMS. DEVICEHIGH n'existe pas (le DOS intégré n'a pas de CONFIG.SYS) ; les options /L et /S de LOADHIGH sont acceptées sans effet. Avec DOS_STARTUP_DRIVE, le DOS démarré obtient ces zones par XMS 10h.</li>
	<li><b>DPMI_DOS_API</b> (AUTO, ENABLED, DISABLED ; défaut AUTO) : AUTO traduit l'INT 21h faite en mode protégé par un programme DPMI (pointeurs sélecteur:décalage, décalages 32 bits d'un client 32 bits, tampons au-dessus de 1 Mo, extensions MS-DOS) et renvoie les interruptions du BIOS telles quelles en mode réel. ENABLED traduit en plus les services du BIOS qui prennent un tampon (INT 10h 1002h, 1009h, 1012h, 1017h, 1130h, 13h et 1Bh ; INT 15h C0h), quand aucun programme en mode réel n'a détourné leur vecteur. DISABLED ne traduit rien : l'INT 21h part en mode réel avec ses seuls registres (sauf la fin du programme, 4Ch), l'API « MS-DOS » (INT 2Fh 168Ah) n'existe pas, et le programme doit utiliser l'appel 0300h. <b>Corrigé</b> en même temps : INT 21h 1Bh et 1Ch appelées en mode protégé rendent DS en sélecteur (elles rendaient un segment).</li>
</ul>

Essais dans QEMU, avec de petits programmes d'essai non livrés : MEM par défaut (648 544 octets disponibles, 98 304 octets de mémoire supérieure libres pour XMS) ; DOS_HIGH=ON (3306h DX=1000h, XMS 00h DX=1, 01h erreur 91h) ; DOS_UMB=ON (5803h puis 5802h AL=1, allocation 48h avec la stratégie 80h en C801h, XMS 10h refusé par B1h ; <code>LH C:\TSRT.COM</code> : programme résident en C80Ch au lieu de 01BDh ; MEM /C) ; cadre EMS en D000h (MEM /D : deux zones) ; DPMI_DOS_API (AUTO : fichier écrit et relu depuis un tampon au-dessus de 1 Mo ; ENABLED : en plus INT 10h 13h affiche ce tampon ; DISABLED : 168Ah absent, 3Ch échoue comme prévu, 4Ch termine) ; TESTVDM : 36 essais réussis sur 36 avec les valeurs par défaut et avec DOS_UMB=ON et DOS_HIGH=ON ; réglage de DOS_UMB par le carnet de l'objet « Fenêtre DOS ». Pas essayé : un client DPMI 32 bits (DOS4GW, DJGPP), XMS 12h, les autres services ENABLED que 13h et 1130h.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSSET_UMB_DLG.png" width="400" alt="Paramètre DOS_UMB"><br><i>DOS_UMB dans la boîte des paramètres : « appliqué »</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSSET_UMB.png" width="400" alt="LOADHIGH et MEM /C"><br><i>LOADHIGH et MEM /C avec DOS_UMB=ON</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSSET_UMB_EMS.png" width="400" alt="MEM /D, cadre EMS en D000h"><br><i>MEM /D, cadre EMS en D000h : deux zones de mémoire supérieure</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSSET_HIGH.png" width="400" alt="DOS_HIGH=ON"><br><i>DOS_HIGH=ON : MEM, 3306h et XMS</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSSET_DPMI.png" width="400" alt="DPMI_DOS_API=ENABLED"><br><i>DPMI_DOS_API=ENABLED : appels DOS et BIOS depuis le mode protégé</i></td>
		<td></td>
	</tr>
</table>

## Noms longs dans les sessions DOS : DOS_LFN (INT 21h fonction 71h)


<b>Nouveau (demande 221).</b> Le paramètre DOS <b>DOS_LFN</b> (ON/OFF, <b>défaut ON</b>, catégorie « Autres paramètres DOS », propre à OS2-Zero) donne aux programmes DOS les services de <b>noms longs</b> (LFN, Long File Names) de Windows 95 : la fonction <b>71h</b> de l'INT 21h. Un programme DOS qui sait s'en servir (programmes DJGPP, Free Pascal go32v2, gestionnaires de fichiers, archiveurs, éditeurs de l'époque de Windows 95...) voit alors et crée les vrais noms des volumes HPFS, NTFS et FAT32 (VFAT), avec leurs majuscules et minuscules, leurs espaces et leurs 255 caractères. À <b>OFF</b>, la machine se comporte comme un DOS sans noms longs : toute fonction 71h rend <b>AX=7100h et CF=1</b>, ce que les programmes testent pour se replier sur les fonctions 8.3.

Chaque nom long a un <b>alias 8.3</b>, calculé comme Windows 95 : caractères interdits remplacés par « _ », espaces et points enlevés, six caractères, « ~ », un numéro, trois caractères d'extension (<code>Fichier au nom long.texte</code> → <code>FICHIE~1.TEX</code>, <code>Mon Repertoire Long</code> → <code>MONREP~1</code>) ; les numéros suivent l'ordre du répertoire et sautent les noms 8.3 déjà pris. Avec DOS_LFN=ON, les fonctions classiques du DOS acceptent ces alias partout (3Dh, 3Ch, 41h, 43h, 4Eh, 56h, 39h, 3Bh, 6Ch...), 4Eh/4Fh rendent l'alias d'un nom long, 47h rend le répertoire courant en 8.3, et la commande <b>DIR</b> du COMMAND.COM intégré affiche, comme Windows 95, l'alias à gauche et le nom long au bout de la ligne. Un volume qui n'a que des noms 8.3 (disque virtuel du CD, disquette, CD-ROM) rend ses noms tels quels (71A0h : BX=4000h).

<table>
	<tr><th>AX</th><th>Service</th><th>Ce que fait OS2-Zero</th></tr>
	<tr><td>710Dh</td><td>Réinitialiser le lecteur</td><td>Vide le cache des alias ; CF=0.</td></tr>
	<tr><td>7139h</td><td>Créer un répertoire</td><td>DS:DX = nom long ; erreur 3 (chemin) ou 5 (existe déjà).</td></tr>
	<tr><td>713Ah</td><td>Supprimer un répertoire</td><td>Comme 3Ah, avec nom long ou alias.</td></tr>
	<tr><td>713Bh</td><td>Changer de répertoire courant</td><td>Le répertoire courant est gardé en 8.3 pour 47h ; 7147h le rend en long.</td></tr>
	<tr><td>7141h</td><td>Supprimer un fichier</td><td>SI=0 : un fichier ; SI=1 : caractères génériques permis, CL/CH = attributs permis et demandés.</td></tr>
	<tr><td>7143h</td><td>Attributs d'un fichier</td><td>BL=0/1 attributs ; 2 taille sur le disque ; 3/4 date et heure d'écriture ; 6 date du dernier accès ; 8 date de création (5 et 7 acceptés sans effet : le système ne garde qu'une date).</td></tr>
	<tr><td>7147h</td><td>Obtenir le répertoire courant</td><td>DS:SI reçoit le chemin long, sans unité ni « \ » de tête.</td></tr>
	<tr><td>714Eh</td><td>Rechercher le premier fichier</td><td>ES:DI = WIN32_FIND_DATA de 318 octets (attributs, trois FILETIME ou dates DOS si SI=1, taille, nom long en +2Ch, alias en +130h s'il diffère) ; AX = poignée ; CL/CH = attributs permis et demandés ; 16 recherches ouvertes au plus.</td></tr>
	<tr><td>714Fh</td><td>Rechercher le fichier suivant</td><td>BX = poignée ; fin : erreur 18 (12h).</td></tr>
	<tr><td>7156h</td><td>Renommer ou déplacer</td><td>DS:DX ancien nom, ES:DI nouveau.</td></tr>
	<tr><td>7160h</td><td>Nom canonique, court ou long</td><td>CL=0 chemin complet, 1 chemin court (8.3), 2 chemin long ; le chemin rendu garde la lettre de l'unité SUBST (CH n'est pas lu).</td></tr>
	<tr><td>716Ch</td><td>Créer ou ouvrir un fichier</td><td>Comme 6Ch (BX mode, DX action) avec un nom long ; CX = 1 ouvert, 2 créé, 3 remplacé.</td></tr>
	<tr><td>71A0h</td><td>Informations du volume</td><td>ES:DI = nom du système de fichiers (HPFS, NTFS, FAT32...) ; BX=4002h (noms longs, casse gardée) ou 4000h ; CX=255 ; DX=260.</td></tr>
	<tr><td>71A1h</td><td>Terminer une recherche</td><td>BX = poignée ; une poignée fermée rend l'erreur 6.</td></tr>
	<tr><td>71A6h</td><td>Informations d'un fichier par son handle</td><td>DS:DX = BY_HANDLE_FILE_INFORMATION de 52 octets (attributs, dates, numéro de série du volume, taille, liens, index).</td></tr>
	<tr><td>71A7h</td><td>Convertir date et heure</td><td>BL=0 FILETIME → date et heure DOS (BH = centièmes) ; BL=1 l'inverse (depuis 1601, sans fuseau horaire).</td></tr>
	<tr><td>71A8h</td><td>Générer un nom court</td><td>DH=0 forme du répertoire (11 caractères), DH=1 forme « NOM~1.EXT ».</td></tr>
	<tr><td>71A9h</td><td>Créer ou ouvrir côté serveur</td><td>Comme 716Ch (le handle est global à la machine).</td></tr>
	<tr><td>71AAh</td><td>Lecteurs SUBST</td><td>BH=0 créer (BL = unité, DS:DX = chemin), 1 supprimer, 2 lire le chemin ; même table que la commande SUBST d'OS2-Zero.</td></tr>
</table>

Fonctionnement : les noms longs viennent des FSD (HPFS.IFS, NTFS.IFS, FAT32.IFS...) par la couche Win32 du noyau (<code>FindFirstFileA</code>) ; les alias ne sont pas écrits sur le disque, ils sont calculés par répertoire (deux passes : noms 8.3 déjà pris, puis numérotation) et gardés trois secondes dans un petit cache, vidé à chaque création, suppression ou changement de nom. Sur FAT32, l'alias calculé est le même que le nom court VFAT écrit par FAT32.IFS (Linux <code>mdir</code> montre <code>FICHIE~1 TXT ... Fichier laisse par LFNTEST.txt</code> pour un fichier créé par 716Ch dans la session DOS), et un nom court VFAT écrit par un autre système est reconnu. Le réglage passe par le carnet de l'objet (Propriétés → Session → Paramètres DOS...) ou, pour toutes les sessions, par <code>SET DOS_LFN=OFF</code> avant de lancer le programme.

Essais dans QEMU, avec un programme d'essai DOS 16 bits non livré qui vérifie les 19 sous-fonctions et leurs erreurs (48 points) : volume HPFS (disque virtuel E:) <b>48 réussis sur 48</b> ; volume <b>FAT32</b> (disque IDE préparé sous Linux par mtools, avec un répertoire et un fichier aux noms longs) <b>49 sur 49</b> (avec l'écriture d'un fichier relu ensuite sous Linux) ; noms longs créés sous Linux lus par DIR, CD et TYPE avec leurs alias (<code>CD DOSSIE~1</code>, <code>TYPE DOCUME~1.TXT</code>) ; DOS_LFN=OFF par le carnet de « DOS plein écran » : 71A0h et 7139h rendent AX=7100h et CF=1, DIR n'affiche plus que les noms courts ; même résultat avec <code>SET DOS_LFN=OFF</code>. Pas essayé : un vrai programme DJGPP ou Free Pascal go32v2 (pas de tel compilateur sur la machine d'essai), un volume NTFS.

Limites : 256 noms longs au plus par répertoire pour le calcul des alias (au-delà, les noms suivants n'ont pas d'alias pour les fonctions 8.3 ; 714Eh les rend quand même) ; chemins de 255 caractères au plus ; le motif de 714Eh est comparé aux noms longs seulement ; 716Ch ignore les attributs de CX ; les dates n'ont pas de fuseau horaire (heure locale prise pour UTC) ; un alias calculé peut différer du nom court qu'un autre système aurait choisi pour un même nom sur un volume FAT32 créé ailleurs (le nom court réel est alors aussi accepté).

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOS_LFN.png" width="400" alt="Paramètre DOS_LFN"><br><i>DOS_LFN dans les Paramètres DOS de « DOS plein écran » : « appliqué », défaut ON</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOS_LFN_DIR.png" width="400" alt="DIR avec noms longs"><br><i>DIR, CD et TYPE sur un volume FAT32 : alias à gauche, nom long au bout de la ligne</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOS_LFN_TEST1.png" width="400" alt="Programme d'essai, début"><br><i>Programme d'essai sur HPFS : 71A0h, 7139h, 716Ch, 714Eh/714Fh</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOS_LFN_TEST2.png" width="400" alt="Programme d'essai, fin"><br><i>Fin de l'essai : 71A8h, 7156h, 71AAh (SUBST), 7141h, 713Ah ; 48 réussis</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOS_LFN_OFF.png" width="400" alt="DOS_LFN=OFF"><br><i>DOS_LFN=OFF : AX=7100h, CF=1, DIR en 8.3 seulement</i></td>
		<td></td>
	</tr>
</table>

## DOS à partir de A: (DOS_STARTUP_DRIVE)


<b>Nouveau.</b> Le dossier Système OS2-Zero a l'objet <b>DOS à partir de A:</b> (une disquette devant une invite A&gt;), comme OS/2 Warp 3 : une session DOS plein écran dont le paramètre <b>DOS_STARTUP_DRIVE</b> vaut <b>A:</b>. Au lieu du DOS intégré, la machine virtuelle lit le secteur d'amorce de la disquette, le place en 0000:7C00 et l'exécute : un vrai DOS (MS-DOS, PC DOS, FreeDOS...) démarre dans la session, à côté d'OS/2. L'INT 13h de la machine lit et écrit la disquette ; l'INT 21h n'est plus servie par le noyau mais par le DOS démarré ; un redémarrage (INT 19h) termine la session. DOS_STARTUP_DRIVE peut aussi nommer une <b>image</b> (ex. <code>C:\DOS\DOS622.IMG</code>) : jusqu'à 2,88 Mo une disquette (unité 00h), au-delà un disque dur (unité 80h). Sans disquette ou sans secteur d'amorce, la session l'indique et attend une touche.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSA_OBJET.png" width="400" alt="Objet DOS à partir de A:"><br><i>L'objet « DOS à partir de A: » dans Système OS2-Zero</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSA_PARAM.png" width="400" alt="DOS_STARTUP_DRIVE"><br><i>Le paramètre DOS_STARTUP_DRIVE de l'objet (A:)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSA_DISQUETTE.png" width="400" alt="DOS démarré de la disquette"><br><i>Une disquette de démarrage DOS (essai) : invite A:\&gt;, VER et DIR</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DOSA_SANS.png" width="400" alt="Sans disquette"><br><i>Sans disquette dans A: : message de la session</i></td>
	</tr>
</table>

Limites : une seule machine DOS à la fois (fermer la session DOS de A: avant d'ouvrir Fenêtre DOS ou DOS plein écran : l'objet ne s'ouvre pas tant qu'elle tourne) ; la souris et DPMI sous un DOS démarré de A:, les images de disque dur, DOS_AUTOEXEC et KBD_CTRL_BYPASS dans cette session n'ont pas encore été essayés.

## Programmes d'OS/2 2.x (LX) et d'OS/2 1.x (NE 16 bits)


Pour exécuter les vrais programmes d'OS/2 (pas seulement ceux compilés par OS2PC), le noyau charge aussi les deux formats d'exécutables d'IBM :

<table>
	<tr><th>Format</th><th>Chargement</th></tr>
	<tr><td><b>LX</b> (OS/2 2.x, 32 bits ; partie 13c du noyau)</td><td>Objets et pages (normales, itérées EXEPACK 1 et EXEPACK 2), corrections internes et importations (par ordinal ou par nom), table des points d'entrée, ressources ; programme dans la fenêtre du processus (00400000h), DLL dans la région des DLL (_DLL_InitTerm appelée). Le HMODULE est un en-tête PE synthétique (exportations et ressources), si bien que DosQueryProcAddr, DosGetResource et WinLoadString fonctionnent tels quels ; TIB et PIB par FS, convention _System. Une importation inconnue reçoit une souche qui l'écrit dans le journal du noyau.</td></tr>
	<tr><td><b>NE</b> (OS/2 1.x, 16 bits ; partie 13d du noyau et <b>DLL/API16.PAS</b>)</td><td>Comme OS/2 2.x, OS/2-0 exécute les programmes 16 bits d'OS/2 1.x : segments (normaux et itérés) dans la fenêtre du processus, un sélecteur de la LDT (16 bits, anneau 3) par segment, corrections internes et importations (DOSHUGEINCR et DOSHUGESHIFT sont des constantes). Le programme s'exécute à l'<b>anneau 3</b> (pile de l'anneau 0 par fil dans la TSS) ; chaque fonction du système qu'il importe reçoit une souche 16 bits (<code>mov ax,n ; call far porte:0 ; retf taille</code>) et une <b>porte d'appel</b> de la LDT mène au noyau, qui appelle la fonction de <b>API16.DLL</b> : arguments lus sur la pile 16 bits (convention Pascal), pointeurs 16:16 convertis (KrnTaskCtl 30), structures de 16 bits traduites (FILESTATUS, FILEFINDBUF...), puis appel des fonctions 32 bits de DOSCALLS, VIOCALLS, KBDCALLS, NLS et MSG. DosAllocSeg, DosReallocSeg, DosFreeSeg, DosCreateThread (fils 16 bits, DS et ES du créateur) et DosExit sont faits par le noyau ; sémaphores en mémoire (DosSemSet, DosSemClear, DosSemWait), fichiers (DosOpen2, DosRead, DosWrite, DosChgFilePtr, DosFindFirst2, DosQPathInfo, DosSetFileInfo...), messages liés au programme (DosGetMessage avec segment de messages), écran et clavier VIO. Environ 50 fonctions sont fournies ; une fonction absente est signalée dans le journal du noyau.</td></tr>
</table>

## Programmes Windows 3.x (NE) : WIN-OS/2

<b>Nouveau.</b> Les programmes écrits pour <b>Windows 3.0 et 3.1</b> (exécutables NE dont le système cible est Windows) s'exécutent dans <b>WIN-OS/2</b> (<code>APPS/WINOS2.PAS</code>, objets « WIN-OS/2 plein écran » et « WIN-OS/2 en fenêtre » du dossier Système OS2-Zero, décrits dans [Programmes du dossier Système](Programmes-Système#système-os2-zero--win-os2-appswinos2pas)). Comme sous Windows 3.0 et 3.1 dans OS/2 Warp, chaque session WIN-OS/2 est isolée : c'est un processus <code>WINOS2.EXE</code>, avec sa fenêtre de mémoire et ses sélecteurs.

<ul>
	<li><b>Chargement</b> : <code>LoadProgram</code> reconnaît un NE de Windows (<code>W16IsWin</code>) et le confie à <code>WINOS2.EXE</code> (<code>W16Launch</code>, partie 13g du noyau) : à la session commune si elle est ouverte, sinon à une nouvelle session. Un NE d'OS/2 1.x continue d'aller à API16.DLL (section précédente).</li>
	<li><b>Mécanisme du noyau</b> (<code>KrnTaskCtl</code> 220 à 227) : 220 portes d'appel et souches de la LDT, 221 à 223 sélecteurs (allouer, libérer, régler la base et la limite), 224 appel de code 16 bits à l'anneau 3, 225 et 226 marque et déroulement pour les rappels imbriqués, 227 session commune (inscrire, confier, prendre). Les appels du programme Windows passent par une porte d'appel vers les modules KERNEL, USER, GDI... écrits en Pascal dans <code>WINOS2.EXE</code> ; une faute de l'anneau 3 est renvoyée à WINOS2, qui n'arrête que la tâche fautive.</li>
	<li><b>Plein écran</b> : la session a l'écran (mode VESA 640 × 480 × 8 à mémoire linéaire, sinon VGA 12h), la souris (<code>KrnMouRead</code>) et le clavier (<code>KrnKbdRead</code>) du noyau. <b>Corrigé</b> (<code>DLL/MOUCALLS.PAS</code>) : la file de la souris du noyau est commune à toutes les sessions et Presentation Manager la lisait encore en arrière-plan, ce qui faisait perdre des déplacements au programme plein écran ; un programme de la session de PM ne la lit plus quand une autre session a l'écran. <b>Corrigé</b> aussi : sous VirtualBox ou VMware avec la souris intégrée, la position absolue est lue par VBOXGST.DLL ou VMWTOOLS.DLL (le pointeur restait immobile).</li>
</ul>

## Programmes Linux (ELF) : couche ELFRUN (nouveau)

<b>Nouveau (demande 230).</b> OS2-Zero exécute maintenant les programmes <b>Linux</b> liés statiquement : exécutables <b>ELF 64 bits pour x86-64</b> (par exemple les commandes du dossier <code>BINLINUX</code> du dépôt <a href="https://github.com/gladir/DEV-COOLS">DEV-COOLS</a>, produites par Free Pascal, ou un programme C lié statiquement avec glibc) et <b>ELF 32 bits pour i386</b> (appels système par <code>INT 80h</code>). C'est la couche Linux <b>ELFRUN.EXE</b> (<a href="https://github.com/gladir/OS2-0/blob/main/ELFRUN.PAS">ELFRUN.PAS</a>, un seul source Pascal qui se compile aussi avec Free Pascal pour comparer, sous Linux, sa sortie à celle du programme natif).

<ul>
	<li><b>Lancement</b> : <code>LoadProgram</code> (partie 13 du noyau) reconnaît la signature <code>7Fh 'ELF'</code> d'un fichier et le confie à <code>ELFRUN.EXE</code> (<code>ElfLaunch</code>, partie 13h : <code>ELFRUN programme arguments</code>, ELFRUN cherché comme un programme). Tout lanceur exécute donc un programme Linux sans rien en savoir : <code>DosExecPgm</code>, <code>CreateProcess</code>, CMD.EXE, Bash, North Commander, l'Explorateur OS2-Zero et les dossiers du bureau. Un programme Linux n'a pas d'extension : CMD.EXE le trouve sous son nom exact (répertoire courant puis <code>PATH</code>) ; <code>IsDosFile</code> ne le prend plus pour un programme DOS.</li>
	<li><b>Processeur</b> : le noyau d'OS2-Zero est en 32 bits et <code>qemu-system-i386</code> n'a pas de mode long : le code x86-64 est <b>interprété</b>. ELFRUN est un processeur x86-64 écrit en Pascal (mode utilisateur) : instructions entières avec préfixes REX, adressage relatif à RIP, chaînes, multiplications et divisions sur 128 bits, CMOVcc, BT*, SHLD/SHRD, CPUID, RDTSC ; <b>SSE</b> et <b>SSE2</b> (calcul scalaire et par paires, opérations entières courantes) ; <b>x87</b> complet (Free Pascal calcule le type Extended sur la pile x87 ; les fonctions difficiles — FSIN, FPATAN, FYL2X, F2XM1... — sont faites par le x87 du processeur hôte, les résultats sont ceux d'un vrai processeur). Indicateurs calculés à la demande et tables de décodage : environ <b>1,7 million d'instructions par seconde</b> dans QEMU (sans KVM).</li>
	<li><b>Mémoire</b> : segments <code>PT_LOAD</code> à leur adresse (400000h pour Free Pascal), tas <code>brk</code> après le dernier segment, <code>mmap</code> à partir de 40000000h, pile de 8 Mo sous 7FFF0000h ; table de pages à deux niveaux, pages prises à la première utilisation.</li>
	<li><b>Appels système de Linux</b> traduits vers les fonctions de fichiers du noyau : read, write, readv, writev, open, openat, close, lseek, stat, fstat, newfstatat, statx, access, getdents64, mkdir, rmdir, unlink, rename, chdir, getcwd, readlink (<code>/proc/self/exe</code>), dup, dup2, fcntl, ioctl (TCGETS, TIOCGWINSZ), mmap, munmap, mremap, mprotect, brk, clock_gettime, gettimeofday, nanosleep, uname, getrandom, arch_prctl (TLS par FS), exit_group... ; <code>/proc/self/cmdline</code> se lit. <code>fork</code>, <code>vfork</code> et <code>clone</code> (CLONE_VFORK) sont imités à la manière de vfork : le « fils » tourne jusqu'à son <code>execve</code>, qui lance le programme demandé et attend sa fin (<code>wait4</code> rend son code).</li>
	<li><b>Signaux</b> : <code>rt_sigaction</code> range le gestionnaire du programme ; une division entière par zéro, une exception x87 ou SSE non masquée (SIGFPE, avec les drapeaux d'exception que lit le runtime) et un accès hors des zones (SIGSEGV) appellent ce gestionnaire avec une trame <code>rt_sigframe</code> de Linux ; <code>rt_sigreturn</code> reprend. Les exceptions de Free Pascal (EDivByZero, EInvalidOp, EAccessViolation) et ses messages « Runtime error » avec la pile d'appels sont donc les mêmes que sous Linux ; <code>abort</code> de glibc (tgkill de SIGABRT) termine avec le code 134.</li>
	<li><b>Entrée et sortie</b> : l'entrée, la sortie et l'erreur standard sont celles du processus : redirections (<code>&gt;</code>, <code>&gt;&gt;</code>, <code>&lt;</code>) et tubes (<code>|</code>) de CMD.EXE et de Bash marchent. Vers l'écran, LF devient CR LF et le texte UTF-8 est converti en page de code 850 (les octets qui ne forment pas une suite UTF-8, comme les accents en page 850 des commandes de DEV-COOLS, passent tels quels) ; <code>isatty</code> répond selon la redirection (<code>KrnTaskCtl</code> 133 du noyau, nouveau : bit 0 entrée redirigée, bit 1 sortie redirigée).</li>
	<li><b>Chemins</b> : <code>/</code> et <code>\</code> sont acceptés ; <code>/x/y</code> désigne <code>x\y</code> de l'unité courante, <code>/C:/x</code> et <code>C:/x</code> désignent <code>C:\x</code> ; <code>/dev/null</code> devient NUL.</li>
	<li><b>Ligne de commande</b> : découpée comme le font les bibliothèques C (guillemets ; <code>\"</code> pour un guillemet dans un argument). Bash écrit ainsi les arguments d'un programme Linux : <code>./AWK '{ print "total" }'</code> arrive en un seul argument.</li>
	<li><b>Refusés avec un message clair</b> : un programme lié dynamiquement (<code>PT_INTERP</code>, ex. <code>/bin/ls</code> qui demande <code>/lib64/ld-linux-x86-64.so.2</code> : « programme Linux lié dynamiquement... il faut une version liée statiquement », code 126), un autre processeur (ARM, RISC-V...), un fichier qui n'est pas un exécutable ELF. Code de sortie : celui du programme ; 126 non exécutable, 127 introuvable, 132 instruction inconnue (avec son adresse et ses octets), 216 accès mémoire.</li>
	<li><b>Options</b> : <code>ELFRUN /INFO programme</code> décrit le fichier (classe, processeur, segments, interprète) ; <code>ELFRUN /TRACE programme</code> affiche chaque appel système puis le nombre d'instructions ; <code>ELFRUN /TEST</code> fait les essais du processeur et des appels système (sortie sur COM1) ; <code>ELFRUN /?</code> l'aide.</li>
</ul>

<table>
	<tr>
		<td align="center"><img width="400" height="300" alt="Programmes Linux dans une Fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ELF_CMD.png" /><br><i>Fenêtre OS/2 : ADA2C, ASC2C avec redirection, HEXDUMP (commandes Linux de DEV-COOLS)</i></td>
		<td align="center"><img width="400" height="300" alt="Programmes Linux dans Bash" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ELF_BASH.png" /><br><i>Bash : <code>./ASC2C ... | head</code>, programme i386 (code de sortie), boucle, arguments entre guillemets</i></td>
	</tr>
	<tr>
		<td align="center"><img width="400" height="300" alt="North Commander : Entrée sur un programme Linux" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ELF_NC.png" /><br><i>North Commander : Entrée sur ASM68 (programme Linux, en blanc comme les programmes)</i></td>
		<td align="center"><img width="400" height="300" alt="Explorateur OS2-Zero : programmes Linux" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ELF_EXPLORER.png" /><br><i>Explorateur OS2-Zero : type « Linux (ELF) », icône de programme ; un double clic l'exécute</i></td>
	</tr>
</table>

<img width="640" height="480" alt="Explorateur OS2-Zero : ADA2C exécuté par un double clic" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ELF_EXPLORER2.png" />

<i>Double clic sur ADA2C dans l'Explorateur : le programme Linux tourne dans une fenêtre OS/2 qui reste ouverte à la fin (« Presse une touche pour continuer... »).</i>

<b>Essais</b> (QEMU, <code>qemu-system-i386 -m 256</code>, sans KVM ; même sortie et même code de sortie que le programme natif sous Linux) :

<table>
	<tr><th>Programme (DEV-COOLS\BINLINUX sauf mention)</th><th>Commande</th><th>Durée dans QEMU</th></tr>
	<tr><td>ASM68 (assembleur 68000)</td><td><code>ASM68 TEST.ASM -l TEST.LST</code> (315 542 instructions)</td><td>0,5 s</td></tr>
	<tr><td>ASM8080, 8080Z80</td><td><code>ASM8080 T8080.ASM -L -B -O</code>, <code>8080Z80 T8080.ASM Z.ASM</code></td><td>0,2 s, 0,3 s</td></tr>
	<tr><td>ADA2C, ASC2C, BIN2C, PAS2C, ROT13PAS</td><td>transpilateurs et filtres (fichiers et tubes)</td><td>0,2 à 0,3 s</td></tr>
	<tr><td>HEXDUMP, CSV2SQL</td><td><code>HEXDUMP TEST.ASM /FORMAT:PASCAL</code>, <code>CSV2SQL T.CSV</code></td><td>0,3 à 0,4 s</td></tr>
	<tr><td>CC8086, PC8086, PYTHON86, LISP86</td><td>compilateurs vers l'assembleur 8086</td><td>0,3 à 0,6 s</td></tr>
	<tr><td>TPCW32 (compilateur Pascal vers Win32)</td><td><code>TPCW32 T.PAS</code> (27 millions d'instructions ; écrit T.EXE)</td><td>16 s</td></tr>
	<tr><td>Programme Free Pascal d'essai</td><td>réels, Int64, chaînes, TStringList, 20 Mo de tas, fichiers, FindFirst, exceptions, Halt(3)</td><td>114 s (≈ 200 millions d'instructions)</td></tr>
	<tr><td>Programme C lié statiquement (glibc)</td><td>printf, sin/log/sqrt, qsort, malloc de 10 Mo, fichiers, stat</td><td>0,4 s</td></tr>
	<tr><td>Programme ELF 32 bits i386</td><td>INT 80h : write, exit (code 43)</td><td>0,1 s</td></tr>
	<tr><td>LOGO (lié dynamiquement)</td><td>message « lié dynamiquement », code 126</td><td>0,1 s</td></tr>
</table>

Limites : pas de bibliothèques partagées (programmes liés statiquement seulement), pas de fils d'exécution (<code>clone</code> d'un fil, pthread), pas de <code>pipe</code> ni de sockets (ENOSYS) ; signaux pour les programmes 64 bits seulement ; pas d'AVX ni de BMI (CPUID ne les annonce pas) ; les indicateurs que le processeur laisse indéfinis peuvent différer d'un vrai processeur ; le clavier n'est pas converti de la page 850 vers UTF-8 ; l'interprétation est bien plus lente que le code natif : les petites commandes répondent en moins d'une seconde, un long calcul prend des minutes.

<b>Nouveau (demande 237) : produire des programmes Linux sous OS2-Zero.</b> Le compilateur C++ <a href="Programmes-Developer-Kit#cppc-compilateur-c-cppcpas">CPPC</a> écrit maintenant des exécutables ELF liés statiquement pour Linux 32 bits (<code>/T:LINUX32</code>) et Linux 64 bits (<code>/T:LINUX64</code>), choisis aussi dans Zero Turbo C++ et C++ Developer : ELFRUN les exécute sous OS2-Zero (Ctrl+F9 de ces EDI), et le même fichier tourne tel quel sur un vrai Linux.

<b>Nouveau (demande 238).</b> OS2PC produit maintenant lui-même des programmes Linux (<code>-CLINUX32</code> : ELF 32 bits i386, <code>-CLINUX64</code> : ELF 64 bits x86-64, voir <a href="Construction#os2pc--cibles-linux-32-et-64-bits-nouveau-demande-238">OS2PC : cibles Linux 32 et 64 bits</a>, et Compiler → Cible de Boréal Pascal et de Zero Turbo Pascal) : ELFRUN les exécute comme les autres, depuis CMD.EXE ou par Ctrl+F9 dans l'EDI. Pour eux, ELFRUN interprète aussi <code>PUSHAD</code> et <code>POPAD</code> en mode 32 bits, et il suit le <b>mode caractère</b> du terminal : quand le programme retire <code>ICANON</code> par <code>TCSETS</code> (ReadKey de l'unité Crt), chaque touche est lue par <code>ReadConsoleInputA</code>, sans attendre Entrée, et une touche spéciale devient la séquence d'un terminal de Linux (flèches <code>ESC [ A</code> à <code>D</code>, F1 à F4 <code>ESC O P</code> à <code>S</code>, Pg.suiv. <code>ESC [ 6 ~</code>...) ; <code>FIONREAD</code> dit alors si une touche attend (KeyPressed). Compilé par Free Pascal sous Linux pour les essais, ELFRUN passe <code>TCGETS</code>, <code>TCSETS</code> et <code>FIONREAD</code> au vrai terminal.

Le schéma 28 (« Application Linux (ELF) », menu Applications) de l'application <a href="Architecture#système-os2-zero--architecture-appsarchitecpas">Architecture</a> le montre, et la commande est décrite dans la Référence des commandes (<code>HELP ELFRUN</code>, page ELFRUN de CMDREF.INF).

## IBM Works sous OS/2-0


<b>IBM Works</b> (Footprint Works, disquettes WORKS01 à WORKS05), la suite bureautique livrée avec OS/2 Warp 3, sert d'essai grandeur nature pour les vrais programmes d'OS/2. Ses archives <code>.@</code> se décompressent sous OS/2-0 avec son propre décompresseur <b>FPWTUPCK.EXE</b> — un programme <b>16 bits</b> d'OS/2 1.x avec trois fils et des sémaphores — puis son gestionnaire d'informations personnelles <b>FPWPIM.EXE</b> (LX, Presentation Manager, avec ses DLL FEN20PDE, FPWPIMR...) s'exécute sur le bureau d'OS/2-0, dans ses cinq modes : carnet de rendez-vous (<code>-M</code>), bottin (<code>-P</code>), bloc-notes (<code>-N</code>), agenda (<code>-G</code>) et liste des tâches (<code>-T</code>).

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/IBMWORKS_RDV.png" width="400" alt="IBM Works : carnet de rendez-vous"><br><i>FPWPIM -M : carnet de rendez-vous de la semaine</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/IBMWORKS_AGENDA.png" width="400" alt="IBM Works : agenda"><br><i>FPWPIM -G : agenda du mois (alarmes, tâches, lancements)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/IBMWORKS_TACHES.png" width="400" alt="IBM Works : liste des tâches"><br><i>FPWPIM -T : liste des tâches</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/IBMWORKS_BOTTIN.png" width="400" alt="IBM Works : bottin"><br><i>FPWPIM -P : bottin (carnet d'adresses)</i></td>
	</tr>
</table>

Pour y arriver, OS/2-0 a reçu : les programmes NE 16 bits (ci-dessus) et <b>API16.DLL</b> (dont DosGetMessage avec les segments de messages MSGBIND), les tables d'aide à 8 octets de <b>HELPMGR.DLL</b>, les tables de couleurs logiques (GpiCreateLogColorTable) dans PMWIN, <b>PMWP.DLL</b> (objets du Workplace Shell : WinCreateObject, WinSetObjectData, WinQueryObject, WinOpenObject, WinLoadFileIcon..., objets conservés dans OS2.INI), <b>PMCTLS.DLL</b> (dialogues standard WinFileDlg et WinFontDlg), SplQueryQueue et SplEnumQueue dans PMSPL, <code>LIBPATH=.;C:\;</code> dans CONFIG.SYS, les fichiers de commandes de CMD.EXE et la copie avec * et ?. L'installation (<b>INSTALL.EXE</b>) démarre depuis la disquette A:, décompresse ses fichiers et lance <b>FPWIDLDS.EXE</b>, qui demande encore les objets <b>16:16</b> des programmes LX (DosFlatToSel, DosSelToFlat) ; le traitement de texte et le tableur d'IBM Works (FPWWP, FPWSS) demandent en plus les classes SOM du Workplace Shell. Le travail continue ; chaque étape franchie est vérifiée par la régression.

## Virtualisation (APPS/VIRTUAL.PAS) : machines de VirtualBox par AMD-V, Intel VT-x ou mode V86


Le dossier <b>Système OS2-Zero</b> contient <b>Virtualisation</b> (VIRTUAL.EXE, icône de deux écrans : la machine invitée dans l'hôte), un gestionnaire de machines virtuelles à la façon de <b>VirtualBox</b>, avec la barre de menus, les boutons et l'apparence d'OS/2 Warp 3, écrit en un seul fichier source compilé par OS2PC. Il exécute les machines au <b>format de VirtualBox</b> : le fichier de machine <b>.vbox</b> (XML de VirtualBox 1.16 : nom, type de système, mémoire vive, ordre d'amorçage, contrôleur IDE et disquette, registre des supports), les disques <b>VHD</b> fixes ou dynamiques (allocation des blocs de 2 Mo à l'écriture, pied de page et table des blocs tenus à jour, image tronquée lue par la copie du pied de page), <b>VDI</b> fixes ou dynamiques, <b>VMDK</b> plats et images brutes (.IMG), et les disquettes de 360 Ko à 2,88 Mo.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALISATION.png" width="400" alt="Virtualisation : gestionnaire des machines"><br><i>Le gestionnaire : liste des machines, détails par sections (Général, Système, Stockage, Fichier) et boutons, comme VirtualBox</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALISATION_DOS.png" width="400" alt="Virtualisation : MS-DOS 6.22"><br><i>Le VHD de MS-DOS 6.22 de VirtualBox démarré dans une fenêtre d'OS/2 : VER et DIR (ici en mode virtuel 8086 sous QEMU, F5 au démarrage)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALISATION_INFO.png" width="400" alt="Information de virtualisation"><br><i>Machine &gt; Information de virtualisation : méthode, processeur, structures et compteurs des sorties de l'invité</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALISATION_CONFIG.png" width="400" alt="Configuration d'une machine"><br><i>Configuration d'une machine : nom, type, mémoire, disques (création d'un VHD dynamique), disquette, CD-ROM, ordre d'amorçage (ici MSDOS-0 choisi : nom, disque neuf et amorçage par le CD-ROM remplis)</i></td>
	</tr>
</table>

### Supports amovibles : menu Périphériques et barre d'état


Comme dans VirtualBox, la fenêtre de la machine a un menu <b>Périphériques</b> (Alt+P) et sa barre d'état montre à droite trois icônes : le disque dur (témoin vert après une lecture ou une écriture), le <b>CD-ROM</b> (disque argenté, ou contour gris s'il est vide) et la <b>disquette</b>. Un clic (bouton 1 ou 2) sur la partie « disque » de la barre d'état ou sur ces icônes ouvre le menu des supports : le CD-ROM inséré, <b>Choisir une image de CD-ROM...</b>, <b>Éjecter le CD-ROM</b>, la disquette, <b>Choisir une image de disquette...</b>, <b>Éjecter la disquette</b> et <b>Informations sur les disques...</b> (pour chaque unité : fichier, format, taille, géométrie CHS, lectures et écritures, lecture seule ; pour le CD-ROM : secteurs de 2048 octets, amorce El Torito et émulation active). La boîte de choix liste les images trouvées (.ISO ; .IMG, .IMA, .VFD) dans le dossier des machines et à la racine de C: et D:, avec un champ pour un autre fichier. Le changement est fait par la tâche de la machine entre deux sorties de l'invité, noté dans le .vbox ; le lecteur de CD-ROM ATAPI reste présent sans disque (NOT READY, MEDIUM NOT PRESENT) et signale le changement (UNIT ATTENTION), la disquette le signale par INT 13h AH=16h.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALISATION_SUPPORTS.png" width="400" alt="Menu des supports"><br><i>Clic sur la partie disque de la barre d'état : menu des supports (CD-ROM inséré, disquette vide)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALISATION_CHOIX_CD.png" width="400" alt="Choisir une image de CD-ROM"><br><i>Choisir une image de CD-ROM : images trouvées et fichier</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALISATION_DISQUES.png" width="400" alt="Informations sur les disques"><br><i>Informations sur les disques de la machine en fonction</i></td>
		<td></td>
	</tr>
</table>

### Installer un système à partir de GitHub


Dans <b>Nouvelle machine virtuelle</b>, le champ <b>Type (OSType)</b> est une liste déroulante :

<table>
	<tr><th>Type</th><th>Image d'installation</th><th>Machine proposée</th></tr>
	<tr><td><b>MSDOS-0</b> (télécharger à partir de GitHub)</td><td><code>gladir/MSDOS-0</code>, <code>IMAGE/INSTALLCD.ISO</code> (5 Mo, El Torito : disquette de 2,88 Mo émulée)</td><td>32 Mo, VHD de 64 Mo, OSType DOS</td></tr>
	<tr><td><b>UNIX-0</b> (télécharger à partir de GitHub)</td><td><code>gladir/UNIX-0</code>, <code>IMAGES/UNIX0-CD.ISO</code> (8 Mo, El Torito : disque dur émulé)</td><td>16 Mo, VHD de 64 Mo, OSType Other</td></tr>
	<tr><td><b>OS2-Zero</b> (télécharger à partir de GitHub)</td><td><code>gladir/OS2-0</code>, <code>IMAGE/OS2INST.ISO</code> (46 Mo, El Torito sans émulation)</td><td>64 Mo, VHD de 512 Mo, OSType OS2Warp3</td></tr>
	<tr><td><b>Pasdows95</b> (télécharger à partir de GitHub)</td><td><code>gladir/Pasdows95</code>, <code>IMAGE/INSTALL.ISO</code> (22 Mo, El Torito sans émulation)</td><td>64 Mo, VHD de 512 Mo, OSType Windows95</td></tr>
	<tr><td><b>DOS</b>, <b>Windows</b>, <b>Linux</b>, <b>Autre</b> (fourni par vous localement)</td><td>disques et image de CD-ROM choisis par vous (champs Disque dur 0 et 1, Disquette, CD-ROM)</td><td>OSType DOS, Windows95, Linux ou Other</td></tr>
</table>

Choisir un système de GitHub remplit le nom, la mémoire, la case <b>Nouveau disque dynamique (VHD)</b> et sa taille, et coche <b>Amorcer d'abord le CD-ROM</b>. Avec OK, le VHD neuf est créé dans le dossier de la machine (C:\VMS\nom), puis l'image ISO est <b>téléchargée</b> de <code>https://raw.githubusercontent.com/gladir/<i>dépôt</i>/main/<i>chemin</i></code> dans ce même dossier : fenêtre de progression (Mo reçus sur la taille annoncée, pourcentage, vitesse, bouton Annuler), en https:// par TLS32.DLL et TCPIP32.DLL dans un fil d'exécution à part (le gestionnaire reste actif), avec le proxy de <code>SET HTTP_PROXY=hôte:port</code> (tunnel CONNECT), les redirections et les réponses « chunked » ; le fichier est écrit en .TMP puis renommé, et l'espace libre est vérifié avant. Quand l'image est complète, la machine est enregistrée (.vbox avec le lecteur DVD sur le port IDE secondaire et l'ordre d'amorçage DVD, disque dur, disquette ; un attribut <code>distribution</code> que VirtualBox ignore garde le nom du système) et <b>démarre aussitôt sur le CD-ROM</b> : l'installateur du système s'ouvre dans la fenêtre de la machine. Une image déjà présente dans le dossier n'est pas retéléchargée ; en cas d'échec ou d'annulation, le message donne la cause (hôte introuvable, proxy, TLS, erreur HTTP, disque plein, coupure) et le VHD neuf est effacé.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALISATION_NOUVELLE.png" width="400" alt="Nouvelle machine : type"><br><i>Nouvelle machine virtuelle : la liste des types, systèmes de GitHub et systèmes fournis localement</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALISATION_TELECHARGEMENT.png" width="400" alt="Téléchargement de l'image"><br><i>Téléchargement de l'image d'installation de MSDOS-0 à partir de GitHub</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALISATION_MSDOS0.png" width="400" alt="Installation de MSDOS-0"><br><i>La machine démarre sur le CD-ROM téléchargé : installation de MSDOS-0 (mode virtuel 8086)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALISATION_PASDOWS.png" width="400" alt="Installation de Pasdows 95"><br><i>L'installateur de Pasdows 95 en VGA 640 × 480 en 16 couleurs (modes planaires émulés) dans la fenêtre de la machine</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALISATION_PASDOWS_FIN.png" width="400" alt="Installation de Pasdows 95 terminée"><br><i>Écran de l'invité : installation de Pasdows 95 terminée sur le VHD (mode virtuel 8086)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALISATION_PASDOWS_BUREAU.png" width="400" alt="Bureau de Pasdows 95"><br><i>La machine démarre du VHD installé : bureau de Pasdows 95 dans Virtualisation</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIRTUALISATION_OS2ZERO_BOCHS.png" width="400" alt="OS2-Zero dans la machine"><br><i>Sous Bochs avec AMD-V : l'installation d'OS2-Zero commence à se dessiner dans la machine (Presentation Manager en VGA planaire émulé, chaque accès passant par une sortie NPF ; les textes n'étaient pas encore dessinés à la fin de l'essai, Bochs étant très lent)</i></td>
		<td></td>
	</tr>
</table>

Ce qui a été vérifié sous QEMU (mode virtuel 8086) : les quatre images téléchargées de GitHub par le proxy du conteneur (tailles et CRC32 identiques à ceux des dépôts) ; <b>MSDOS-0</b> s'installe entièrement sur un VHD neuf (partition, formatage, copie des fichiers) puis la machine démarre de ce disque dur jusqu'à <code>C:\&gt;</code> ; <b>UNIX-0</b> démarre de son CD-ROM (connexion <code>install</code>), s'installe sur un VHD neuf (UFS1 et zone de va-et-vient, 165 fichiers) puis démarre de ce disque dur jusqu'à <code>login:</code> ; l'installateur graphique de <b>Pasdows 95</b> (VGA planaire émulé : plus de deux millions d'instructions émulées) va jusqu'au bout (partition, formatage, copie des fichiers) puis la machine démarre de son VHD jusqu'au bureau de Pasdows 95 (interface VGA 16 couleurs d'IO.SYS, le noyau VMM32 en mode protégé demandant AMD-V ou VT-x). <b>OS2-Zero</b> passe en mode protégé dès son chargeur : sous Bochs avec AMD-V (SVM et NPT), son noyau démarre dans la machine, lit le CD-ROM par l'<b>ATAPI émulé</b> (INS/OUTS en adresses 32 bits) et charge DOSCALLS, HPFS.IFS, NTFS.IFS et Presentation Manager, dont la fenêtre d'installation commence à se dessiner en VGA planaire émulé (mode protégé 32 bits, sorties NPF) ; en mode V86, Virtualisation dit que le système exige AMD-V ou VT-x au lieu de s'arrêter sur une sortie inconnue.

L'invité s'exécute <b>directement sur le processeur</b> : c'est de la <b>virtualisation</b> et non de l'émulation (comme l'émulateur DOS de DEVENV.PAS) ; les instructions de l'invité ne sont pas interprétées, seules les entrées et sorties et quelques instructions privilégiées reviennent à l'application. Le noyau choisit, dans cet ordre :

<table>
	<tr><th>Méthode</th><th>Matériel</th><th>Fonctionnement</th></tr>
	<tr><td><b>AMD-V (SVM)</b></td><td>Athlon 64, Phenom, Opteron, Ryzen, EPYC (CPUID 8000_0001h ECX bit 2, tables imbriquées NPT, VM_CR.SVMDIS à 0)</td><td>EFER.SVME, zone de sauvegarde de l'hôte (VM_HSAVE_PA), bloc de contrôle <b>VMCB</b> de 4 Ko (interceptions : INTR, NMI, CPUID, INVD, HLT, toutes les E/S par l'IOPM, les MSR par le MSRPM, arrêt, VMRUN à SKINIT), <b>tables NPT</b> à deux niveaux qui projettent l'adresse physique 0 de l'invité sur sa mémoire, ASID 1 ; VMSAVE/VMLOAD autour de <b>VMRUN</b> (FS, GS, TR et LDTR de l'hôte), GIF fermé pendant les échanges ; interruptions injectées par EVENTINJ, sortie VINTR quand l'invité masque les interruptions.</td></tr>
	<tr><td><b>Intel VT-x (VMX)</b></td><td>Core 2 et suivants avec <b>EPT</b> et <b>invité sans restriction</b> (Westmere et suivants ; IA32_FEATURE_CONTROL non verrouillé à 0)</td><td>CR4.VMXE, CR0 et CR4 aux bits fixés par les MSR 486h à 489h, région <b>VMXON</b>, structure <b>VMCS</b> (VMCLEAR, VMPTRLD, VMREAD, VMWRITE), contrôles ajustés par les MSR « true » 48Dh à 490h, <b>tables EPT</b> à quatre niveaux (pages de 4 Ko en écriture différée), état de l'hôte (GDTR, IDTR, TR, CR3), VMLAUNCH puis VMRESUME ; sorties : interruptions externes, NMI, HLT, E/S, MSR, CPUID, MOV CR3/CR4 ; injection par le champ d'entrée et la fenêtre d'interruption ; INVEPT quand les tables changent.</td></tr>
	<tr><td><b>Mode virtuel 8086</b> (plan B)</td><td>tout 80386 et suivant</td><td>comme les sessions DOS d'OS/2 2.x : l'invité s'exécute en mode V86 à l'anneau 3 dans la tâche de l'application, ses 256 premières pages sont sa mémoire ; les instructions sensibles (IN, OUT, INT, IRET, PUSHF, POPF, CLI, STI, HLT) provoquent une faute de protection générale que le moniteur du noyau traite, IF est virtuel ; la minuterie de l'hôte détourne l'invité vers un HLT en F000:FF00 pour rendre la main à l'application. Pas de mode protégé dans l'invité ni de zone haute (HMA) : HIMEM.SYS et DOS=HIGH exigent AMD-V ou VT-x (au démarrage de MS-DOS, F5 saute CONFIG.SYS). Un invité qui passe en mode protégé (LGDT, LIDT, LMSW, MOV CR0) ou qui touche la mémoire au-dessus de 1 Mo est arrêté avec ce message. La fenêtre VGA est retirée par les pages de l'invité : les modes planaires sont émulés aussi en V86.</td></tr>
</table>

Sans aucune méthode, Virtualisation refuse de démarrer. Le menu <b>Machine &gt; Information de virtualisation</b> (et le bouton du même nom) ouvre une boîte qui donne la méthode utilisée et tous les détails techniques : fabricant et nom du processeur (CPUID), famille, modèle et révision ; AMD-V : présence, révision SVM, nombre d'ASID, NPT, NRIP, verrou, désactivation par le BIOS ; Intel VT-x : révision de la VMCS, EPT (écriture différée ou non), invité sans restriction, VPID ; pour la machine en fonction : mémoire de l'invité et son adresse physique, VMCB ou VMCS, racine des tables NPT ou EPT, IOPM et MSRPM, interceptions, mode d'injection, compteurs des sorties de l'invité (E/S, HLT, interruptions de l'hôte, CPUID, MSR), services du BIOS, interruptions injectées, géométrie et activité du disque.

Comme KVM, le noyau ne fait que le processeur (<b>KrnVirt</b>, partie 13e d'OS2KRNL, exportée par DOSCALLS) : <code>KrnVirt(0)</code> information, <code>(1, taille, méthode)</code> création de la machine (bloc contigu au-delà de 16 Mo, vu par l'application à la même adresse), <code>(2, cadre)</code> exécution jusqu'à la sortie suivante (cadre de 160 octets : registres, segments et leurs bases, CR0, CR3, CR4, interruption à injecter, raison et détails de la sortie), <code>(3)</code> destruction, <code>(4)</code> police 8 × 16 du VGA, <code>(5)</code> compteurs, <code>(6, état)</code> <b>ligne A20</b> (les 16 pages de la zone HMA retombent sur 0-FFFFh quand elle est fermée, comme sur un PC), <code>(7, état)</code> <b>fenêtre VGA</b> A0000h-AFFFFh absente ou présente (pages de l'invité en mode V86, entrées NPT ou EPT, TLB vidé ou INVEPT) pour émuler les modes planaires ; le cadre donne aussi le bit D du segment de code (offset 136 : code 16 ou 32 bits, lu dans le VMCB ou la VMCS). CPUID (sans SVM ni VMX pour l'invité), RDMSR/WRMSR et les instructions de virtualisation de l'invité (#UD) sont traités dans le noyau. Un programme de PM n'étant pas préempté, la tâche de la machine cède le processeur aux autres tâches à la fin de sa tranche de 30 ms (après une sortie due à la minuterie de l'hôte). Le reste de la machine est dans VIRTUAL.EXE, en Pascal :

<table>
	<tr><th>Partie</th><th>Contenu</th></tr>
	<tr><td><b>BIOS</b></td><td>Talons des vecteurs en F000:1000h (STI, OUT 0EEh, RETF 2) servis par l'application à chaque sortie d'E/S ; gestionnaires INT 08h (compteur de 0040:006Ch, INT 1Ch, fin d'interruption) et INT 09h (INT 15h AH=4Fh pour KEYB, puis traduction des codes de balayage) en code 16 bits ; POST : vecteurs, données du BIOS, tables (configuration, disquette, disque dur), polices 8 × 8, 8 × 14 et 8 × 16, F000:FFF0h, date et modèle (AT) ; amorçage de la disquette ou du disque dur (ordre de la machine) ou du <b>CD-ROM</b> (<b>El Torito</b> : descripteur d'amorce au secteur 17, catalogue, entrée initiale ; sans émulation, les secteurs de l'image en segment:0000 avec DL = E0h ; émulation d'une disquette de 1,2, 1,44 ou 2,88 Mo, lecteur 00h, la vraie disquette passant en 01h ; émulation d'un disque dur, lecteur 80h, les disques passant en 81h et 82h, taille tirée de sa table des partitions).</td></tr>
	<tr><td><b>INT 10h</b></td><td>Modes texte 40 et 80 colonnes de 25 à 50 lignes, CGA 04h, 05h et 06h, VGA 13h (320 × 200 en 256 couleurs) ; curseur, pages, défilement, caractères, télétype, points, palette et DAC, polices utilisateur (11h : <b>DISPLAY.SYS</b> et pages de codes 863), informations (11h 30h, 12h, 1Ah) ; écritures directes de la police dans le plan 2 reprises au retour au mode texte ; <b>modes planaires 16 couleurs 0Dh, 0Eh, 10h et 12h</b> (tables de registres d'IBM, points, texte du BIOS et défilement dans les plans).</td></tr>
	<tr><td><b>VGA planaire</b></td><td>Dans les modes 16 couleurs, A0000h-AFFFFh n'est pas de la mémoire ordinaire : 4 plans de 64 Ko, verrous, modes d'écriture 0 à 3 (rotation, fonction logique, set/reset, masques de bits et de plans) et de lecture 0 et 1 (comparaison de couleur). Dès que les registres du séquenceur et du contrôleur graphique de l'invité désignent un mode planaire (par le BIOS ou directement par 3C4h/3CEh), la fenêtre est retirée à l'invité (KrnVirt 7) : chaque accès sort vers l'application, qui <b>émule l'instruction</b> fautive (préfixes de segment, 66h, 67h, REP ; MOV, MOVS de plan à plan par les verrous, STOS, LODS, CMPS, SCAS, opérations arithmétiques et logiques avec les drapeaux, TEST, XCHG, MOVZX/MOVSX, INC/DEC, NOT/NEG, décalages et rotations ; adresses 16 et 32 bits) puis reprend l'invité ; une répétition REP est traitée en une seule sortie. L'image est rendue selon le CRTC (largeur, hauteur affichée, départ, largeur de ligne, division d'écran), les registres de palette et le DAC, y compris le 256 couleurs non chaîné (mode X) ; la fenêtre de la machine passe à 350, 400 ou 480 lignes selon l'invité.</td></tr>
	<tr><td><b>INT 13h</b></td><td>Lecture, écriture, vérification en CHS (géométrie de la table des partitions : 128 têtes et 63 secteurs pour le VHD de MS-DOS 6.22 de VirtualBox), paramètres (08h, 15h), extensions LBA 41h, 42h, 43h, 44h et 48h ; disques 80h et 81h, disquette 00h ; <b>CD-ROM</b> E0h (extensions 41h, 42h en secteurs de 2048 octets, 48h ; 4Bh : état et fin de l'émulation El Torito) et lecteurs émulés par le CD-ROM.</td></tr>
	<tr><td><b>INT 11h à 1Ah</b></td><td>Équipement, mémoire (640 Ko), INT 15h (88h, 87h, E801h, E820h, C0h, 24xxh pour A20, 4Fh, 86h, <b>APM 1.2</b> 53xxh : installation, connexion du mode réel, version, activation, état de l'alimentation, et 5307h « hors tension » qui éteint la machine et ferme sa fenêtre, comme <code>POWER ADV:OFF</code> de MSDOS-0), clavier INT 16h (tampon de 0040:001Eh, attente d'une touche sans occuper le processeur), imprimante et ports série absents, horloge INT 1Ah (tops, heure et date de l'hôte).</td></tr>
	<tr><td><b>Périphériques</b></td><td>8259A maître et esclave (initialisation, masques, IRR/ISR, fin d'interruption simple et spécifique), 8254 (canaux 0 et 2, verrou, port 61h), 8042 (port 60h et 64h, octet de commande, A20, remise à zéro, commandes du clavier ED, F2, F4, FF...), horloge CMOS (70h, 71h : heure, date, mémoire, disquettes), VGA (CRTC, séquenceur, contrôleur graphique, attributs, DAC, 3DAh), port 92h, PCI absent, port E9h (journal de l'invité) ; <b>contrôleurs IDE</b> en PIO pour les invités en mode protégé : canal primaire 1F0h-1F7h/3F6h (disques 0 et 1 en <b>ATA</b> : IDENTIFY, READ/WRITE SECTORS et MULTIPLE, SET MULTIPLE, LBA 28 bits et CHS, READ NATIVE MAX, IRQ 14), canal secondaire 170h-177h/376h (<b>CD-ROM ATAPI</b> : IDENTIFY PACKET, paquets de 12 octets, READ(10) et READ(12) par blocs dans la limite d'octets de l'hôte, READ CAPACITY, READ TOC, INQUIRY, REQUEST SENSE, MODE SENSE, GET CONFIGURATION, TEST UNIT READY, IRQ 15), signature ATAPI, remise à zéro logicielle, nIEN.</td></tr>
	<tr><td><b>Fenêtres</b></td><td>Gestionnaire : liste des machines (C:\VMS et OS2.INI, application PM_Virtualisation), détails par sections (Général, Système, Stockage, Fichier), boutons Nouvelle, Configuration, Retirer, Démarrer, Information de virtualisation ; menus Fichier, Machine, Aide. Configuration : nom, type (liste déroulante : systèmes de GitHub ou fournis localement, enregistré comme OSType de VirtualBox), mémoire, disques 0 et 1, création d'un <b>VHD dynamique</b>, disquette, <b>CD-ROM (image ISO)</b>, amorcer d'abord la disquette ou le CD-ROM ; le .vbox est écrit dans C:\VMS\nom (D:\VMS si C: est en lecture seule). Téléchargement : fenêtre de progression, puis démarrage de la machine sur le CD-ROM. Fenêtre de la machine : écran de l'invité (image de 8 bits par point montrée par GpiDrawBits, seulement quand il change), clavier remis à l'invité en codes de balayage (KEYB CF de l'invité garde sa disposition ; Alt+M, Alt+P et Alt+A ouvrent les menus de la fenêtre), barre d'état (méthode, sorties, disque, icônes du disque dur, du CD-ROM et de la disquette ; clic : menu des supports) ; menu Périphériques (choisir ou éjecter le CD-ROM et la disquette, informations sur les disques) ; menu Machine (Pause, Réinitialiser, Envoyer Ctrl+Alt+Suppr, Information de virtualisation, Éteindre la machine). La machine tourne dans sa propre tâche (DosCreateThread).</td></tr>
</table>

Pour démarrer une machine de VirtualBox, copier son dossier (fichier .vbox et disques) ou seulement son disque (.vhd, .vdi) dans <b>C:\VMS</b> : Virtualisation la trouve au démarrage (ou par Machine &gt; Actualiser) et écrit un .vbox à côté d'un disque seul. Dans VirtualBox, OS/2-0 profite d'AMD-V ou de VT-x si la case <b>Activer VT-x/AMD-V imbriqué</b> de la machine d'OS/2-0 est cochée (Système &gt; Processeur) ; sinon le plan B (V86) s'applique. Sous QEMU, le mode réel de l'invité avec NPT n'est pas traduit par la version 8.2 (les essais d'AMD-V et de VT-x se font sous Bochs).

<code>VIRTUAL /TEST</code> fait les essais sans fenêtre (résultat sur COM1) : création d'un VHD dynamique et écriture d'un secteur d'amorce (allocation d'un bloc), .vbox écrit puis relu, amorçage d'un invité d'essai (INT 10h, lecture CHS et écriture LBA par INT 13h, minuterie avec HLT, touche par le 8042, mode 13h, INT 15h 88h), Information de virtualisation, secteur écrit par l'invité relu dans le VHD. <code>VIRTUAL /BOOTTEST:disque /WAIT:n /KEYS:texte</code> démarre un disque sans fenêtre, tape le texte (| : Entrée) après n secondes et écrit l'écran sur COM1 ; <code>/TRACE</code> journalise chaque sortie ; <code>/ADD:fichier</code> ajoute une machine (.vbox) ou un disque ; <code>/START:nom</code> démarre une machine et <code>/KEYS:texte</code> tape ce texte à son démarrage (<code>#</code> : F5, qui fait sauter CONFIG.SYS et AUTOEXEC.BAT à MS-DOS). <code>/BOOTTEST:image.ISO</code> amorce un CD-ROM, avec <code>/HD:disque.vhd</code> (créé par <code>/HDMB:n</code> s'il n'existe pas), <code>/MEM:n</code> (Mo), <code>/RUN:n</code> (secondes après les touches) ; dans <code>/KEYS:</code>, <code>^</code> est aussi Entrée (la barre verticale est un tube pour CMD.EXE). <code>/ADD:image.ISO</code> crée une machine amorcée par ce CD-ROM, <code>/NEW</code> ouvre Nouvelle machine virtuelle et <code>/VMS:dossier</code> choisit le dossier des machines ; <code>/SHOT:COM</code> (avec /BOOTTEST) écrit l'image de l'invité sur COM1 à la fin de l'essai, <code>/SHOT:fichier.BMP</code> dans un fichier BMP.

## Émulateur PC (APPS/EMULPC.PAS) : processeur 8086, 80386 ou Pentium Pro émulé en Pascal

Le dossier <b>Système OS2-Zero</b> contient, à côté de Virtualisation, l'<b>Émulateur PC</b> (EMULPC.EXE, source [APPS/EMULPC.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/EMULPC.PAS), icône d'une puce de processeur dont le centre montre un écran). Il est identique à [Virtualisation](#virtualisation-appsvirtualpas--machines-de-virtualbox-par-amd-v-intel-vt-x-ou-mode-v86) : mêmes menus OS/2 (Fichier, Machine, Aide ; Machine, Périphériques, Aide dans la fenêtre de la machine), même gestionnaire de machines, mêmes fichiers <code>.vbox</code>, disques VHD/VDI/IMG, CD-ROM ISO (El Torito), BIOS et périphériques, même téléchargement des images MSDOS-0, UNIX-0, OS2-Zero et Pasdows95 à partir de GitHub. La seule différence : il <b>émule</b> le processeur au lieu de le virtualiser. L'invite est exécutée instruction par instruction par un émulateur écrit en Pascal, venu de la Virtualisation de [Pasdows95](https://github.com/gladir/Pasdows95) (<code>TOOLS/X86</code> : état, ALU, mode protégé, exécution, x87), au lieu de KrnVirt (AMD-V, VT-x ou V86). Il ne demande ni AMD-V ni VT-x et tourne sur tout processeur qui fait tourner OS2-Zero ; il est en revanche beaucoup plus lent (de 0,2 à 1 million d'instructions par seconde sous QEMU). L'émulation tourne dans un fil séparé, préempté : le bureau, les menus et le pointeur restent disponibles pendant que la machine tourne.

Le processeur se choisit pour chaque machine (Nouvelle machine ou Configuration, groupe « Système », liste « Processeur ») ; le type de système en propose un (MSDOS-0, UNIX-0 et DOS : 8086 ; OS2-Zero, Pasdows95 et Linux : Pentium Pro ; sinon 80386) :

<ul>
<li><b>Intel 8086</b> (et 8087) : 1 Mo d'adresses avec repli (640 Ko), pas de mode protégé ; comme le vrai 8086 n'a pas d'interruption 6, les codes du 80186 et des suivants se comportent comme sur la puce d'origine (60h-6Fh = sauts 70h-7Fh, 0Fh = POP CS, C0h/C1h = C2h/C3h, 64h-67h ne sont pas des préfixes) ; PUSH SP empile SP-2, PUSHF met les bits 12 à 15 à 1, les décalages ne sont pas réduits modulo 32 ; le BIOS ne donne pas de mémoire étendue (INT 15h 87h/88h/E8h : CF=1). Idéal pour MSDOS-0, UNIX-0 ou FreeDOS.</li>
<li><b>Intel 80386</b> (et 80387) : mode réel, mode protégé 16 et 32 bits, V86, pagination, niveaux de privilège, portes, exceptions (CR2), x87 ; les instructions du 486 et des suivants (CPUID, BSWAP, CMPXCHG, XADD, INVLPG, CMOV, RDTSC, CR4...) déclenchent l'interruption 6, AC et ID restent à 0.</li>
<li><b>Intel Pentium Pro</b> : le moteur complet, pour les systèmes qui demandent plus qu'un 80386. Le noyau d'OS2-Zero et Pasdows95 utilisent les pages de 4 Mo (CR4.PSE) : sur le 80386 strict, OS2-Zero s'arrête sur TRAP 0006 (MOV CR4), comme il le ferait sur un vrai 386.</li>
</ul>

Le choix est gardé dans le <code>.vbox</code> (attribut <code>emulateur="8086|80386|PentiumPro"</code> de l'élément <code>Description</code>, que Virtualisation et VirtualBox ignorent). Les machines de l'Émulateur PC sont rangées dans <b>C:\EMULPC</b> (D:\EMULPC si C: est en lecture seule), séparées de celles de Virtualisation (C:\VMS) ; ses réglages sont dans OS2.INI, application <code>PM_EmulateurPC</code>. La barre d'état de la fenêtre de la machine montre le processeur et la vitesse ; <b>Machine → Information de la machine</b> détaille le processeur émulé, le mode courant, CS:EIP, CR0/CR2/CR3, les instructions exécutées, les exceptions et les services du BIOS.

Paramètres : ceux de Virtualisation (<code>/TEST</code>, <code>/START:nom</code>, <code>/BOOTTEST:image</code>, <code>/HD:</code>, <code>/HDMB:</code>, <code>/MEM:</code>, <code>/WAIT:</code>, <code>/RUN:</code>, <code>/KEYS:</code>, <code>/ADD:</code>, <code>/NEW</code>, <code>/VMS:</code>, <code>/TRACE</code>, <code>/SHOT:</code>) et <code>/CPU:8086|80386|686</code> (processeur pour <code>/BOOTTEST</code> ; une image de la taille d'une disquette y démarre par A:). <code>EMULPC /TEST</code> fait 6 essais sur COM1 (VHD, .vbox avec le processeur, amorçage 80386 avec BIOS, minuterie, clavier, mode 13h, INT 15h et A20, Information, écriture dans le VHD, puis le 8086).

Essais faits dans QEMU : FreeDOS démarre sur le 8086 jusqu'à <code>A:\&gt;</code> (VER, DIR, un .COM lancé par DOS) ; MSDOS-0.ISO jusqu'à l'écran d'installation et UNIX-0.ISO jusqu'à <code>login:</code> sur le 8086 ; un programme d'essai passe en mode protégé, pagination, niveau 3, portes et V86 sur le 80386. OS2CD.ISO sur le Pentium Pro charge le noyau 32 bits, la pagination et les DLL jusqu'à PMWIN, mais n'atteint pas le bureau en huit minutes : à cette vitesse, OS2-Zero dans l'Émulateur PC reste une curiosité, à réserver à Virtualisation.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EMULPC_DOSSIER.png" width="400" alt="L'Émulateur PC dans le dossier Système OS2-Zero"><br><i>L'objet Émulateur PC dans le dossier Système OS2-Zero, à côté de Virtualisation.</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EMULPC_GESTIONNAIRE.png" width="400" alt="Gestionnaire de l'Émulateur PC"><br><i>Le gestionnaire : les machines et leur processeur émulé.</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EMULPC_NOUVELLE.png" width="400" alt="Nouvelle machine : choix du processeur"><br><i>Nouvelle machine : la liste Processeur (8086, 80386, Pentium Pro).</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EMULPC_TYPES.png" width="400" alt="Types de système"><br><i>Les types : images de MSDOS-0, UNIX-0, OS2-Zero et Pasdows95 téléchargées de GitHub, ou systèmes fournis localement.</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EMULPC_8086.png" width="400" alt="FreeDOS sur le 8086 émulé"><br><i>FreeDOS sur le 8086 émulé : VER et DIR.</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EMULPC_MENU.png" width="400" alt="Menu Machine pendant l'exécution"><br><i>Le menu Machine pendant que FreeDOS tourne.</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EMULPC_80386.png" width="400" alt="Essai du mode protégé sur le 80386 émulé"><br><i>Essai du mode protégé sur le 80386 émulé.</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EMULPC_INFO386.png" width="400" alt="Information de la machine (80386)"><br><i>Information de la machine : 80386 en mode protégé, pagination, CR0.</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EMULPC_INFO.png" width="400" alt="Information de la machine (8086)"><br><i>Information de la machine : le 8086.</i></td>
		<td></td>
	</tr>
</table>

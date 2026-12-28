Le réseau d'OS2-Zero repose sur **TCPIP32.DLL** : pile TCP/IP (IP, ARP, ICMP, UDP, TCP), DHCP, DNS et une interface de sockets ; **TLS32.DLL** y ajoute TLS 1.3 pour HTTPS, IMAPS et les autres protocoles chiffrés. Les pilotes des cartes réseau (Intel PRO/1000, AMD PCnet, ENA d'AWS Nitro, Xen netfront...) sont **scrutés**, sans interruption, par une seule entrée `NETREQUEST`. Les commandes réseau (PING, HOST, IFCONFIG, IPCONFIG, NET, WGET, CURL) sont dans [Commandes](Commandes), les clients dans [Outils réseau](Programmes-Outils-réseau) et les serveurs dans [Serveurs](Serveurs).

**Sur cette page :**

- [Pilotes réseau d'AWS EC2 : ENA (Nitro) et Xen (netfront)](#pilotes-réseau-daws-ec2--ena-nitro-et-xen-netfront)
- [Outils réseau : Configuration TCP/IP (TCPCFG.PAS)](#outils-réseau--configuration-tcpip-tcpcfgpas)
- [TCPIP32 : refus (RST) d'un port fermé, la carte lue pendant les attentes (corrigé)](#tcpip32--refus-rst-dun-port-fermé-la-carte-lue-pendant-les-attentes-corrigé)
- [TCPIP32 : bannière d'un serveur envoyée dès la connexion (corrigé, demande 217)](#tcpip32--bannière-dun-serveur-envoyée-dès-la-connexion-corrigé-demande-217)
- [Fichier HOSTS : C:\MPTN\ETC\HOSTS (nouveau, demande 327)](#fichier-hosts--cmptnetchosts-nouveau-demande-327)

## Pilotes réseau d'AWS EC2 : ENA (Nitro) et Xen (netfront)


Une instance EC2 n'a ni carte Intel PRO/1000 ni AMD PCnet : selon son type, sa carte réseau est l'<b>Elastic Network Adapter</b> d'Amazon (instances <b>Nitro</b> : t3, t3a, m5, c5, r5…) ou la carte <b>paravirtuelle de Xen</b> (anciennes instances HVM : t2, m4, c4…). OS/2-0 a un pilote pour chacune :
<ul>
	<li><b>ENA.DLL</b> (<code>DLL/ENA.PAS</code>) : protocole de l'ENA en entier, en mémoire de l'ordinateur (registres, lecture des registres par la carte, files d'administration et d'événements, files d'émission et de réception avec leurs files de complétion et leurs bits de phase) ;</li>
	<li><b>XENNET.DLL</b> (<code>DLL/XENNET.PAS</code>) : frontal « netfront » (xenstore, table d'autorisations, canal d'événements, anneaux), avec deux nouvelles opérations du noyau : <code>KrnVirt</code> 20 (détection de Xen par CPUID, page d'hypercalls installée par le MSR qu'il annonce) et 21 (hypercall, en anneau 0, comme l'exige Xen).</li>
</ul>
TCPIP32.DLL les essaie après E1000 et PCNET (<code>SET NETDRIVER=ENA</code> ou <code>XENNET</code> pour en forcer un) ; l'adresse vient du DHCP d'AWS. L'<b>Outil de migration</b> les copie avec le système (et avec le Serveur Web seul) quand la destination est AWS, le dit dans son journal, et ne reprend pas pour le nuage le pilote ni l'adresse fixe de l'ordinateur d'origine (<code>SET NETDRIVER=</code>, <code>SET IP_…</code>), qui y couperaient le réseau. L'AMI est enregistrée avec <code>EnaSupport=true</code>.

<b>Essais</b> : aucun émulateur n'imite ces cartes (QEMU n'a pas d'ENA, et son émulation de Xen exige KVM). Comme pour l'Outil de migration et le Serveur Bureau à distance, chaque source se compile aussi sous Linux avec Free Pascal (<code>fpc -Mtp DLL/ENA.PAS</code>, <code>fpc -Mtp DLL/XENNET.PAS</code>) : le même pilote y tourne devant un <b>simulateur</b> écrit d'après les mêmes interfaces publiques, qui vérifie ce que le pilote écrit (bits de phase, alignement des files, tailles des entrées, bit réservé à un des descripteurs de réception, lecture des registres exigée par la carte, autorisations en lecture seule ou en écriture, domaine du dorsal, clés du xenstore avant l'état Connected…) :
<ul>
	<li>ENA : 45 essais sur trois cartes simulées (lecture des registres par la carte ou directe ; carte qui exige le mode interruption) : adresse MAC, lien par AENQ (perdu, retrouvé), MTU 1500, 100 trames émises identiques (trois tours de l'anneau), 150 trames reçues une à une et par rafales, trame de 3 000 octets sur deux tampons jetée, aucune faute ;</li>
	<li>Xen : 24 essais (table d'autorisations dans la carte de la plate-forme ou dans une page à nous ; hors de Xen) : xenstore, connexion du dorsal, 300 trames émises (plus d'un tour de l'anneau de 256), 420 trames reçues (décalages 0 et 2, rafales), trame en plusieurs morceaux jetée, aucune faute ;</li>
	<li>dans OS/2-0 (QEMU) : sans carte réseau, TCPIP32 charge E1000, PCNET, ENA puis XENNET, qui refusent proprement (la sonde Xen par CPUID rend 0 hors de Xen) ; avec une e1000, rien ne change.</li>
</ul>
Ces pilotes n'ont pas encore été essayés sur une vraie instance EC2 : s'ils n'y fonctionnent pas, la <b>console série d'EC2</b> (types Nitro) permet de lire <code>IFCONFIG</code>, qui donne le motif (par exemple « Carte ENA : commande ENA 3 refusée : état 5 »), et le Gestionnaire de périphériques montre la carte.

## Outils réseau : Configuration TCP/IP (TCPCFG.PAS)


Dans le dossier <b>Outils réseau</b>, l'icône <b>TCP/IP</b> ouvre le carnet <b>Configuration TCP/IP</b> (TCPCFG.EXE), à la façon de celui d'OS/2 Warp 4 : reliure à spirale, onglets à droite, boutons Appliquer, Annuler, Par défaut et Aide, menus Fichier, Affichage et Aide. Sans lui, OS2-Zero ne connaît que le mode automatique (DHCP) ; le carnet permet d'en choisir un autre :

<ul>
	<li><b>Réseau</b> : interface lan0 (ou lo, la boucle locale), activer ou désactiver l'interface, adresse par DHCP ou fixe (adresse IP et masque, aussi écrit /24) ;</li>
	<li><b>Routage</b> : passerelle par défaut et table des routes en vigueur ;</li>
	<li><b>Noms d'hôtes</b> : nom de l'ordinateur, domaine local, serveurs DNS principal et secondaire, fichier HOSTS (noms locaux lus avant le DNS : <code>%ETC%\HOSTS</code>, puis <code>C:\MPTN\ETC\HOSTS</code>, <code>D:\MPTN\ETC\HOSTS</code>, et les anciens <code>C:\HOSTS</code> et <code>D:\HOSTS</code> ; voir [Fichier HOSTS](#fichier-hosts--cmptnetchosts-nouveau-demande-327), demande 327) ;</li>
	<li><b>Général</b> : pilote de la carte (détection automatique, E1000, PCNET, ENA, XENNET ou aucun) ;</li>
	<li><b>Démarrage</b> : Serveur Web, Serveur SSH, Bureau à distance et Serveur DNS lancés avec OS2-Zero (lignes RUN=) ;</li>
	<li><b>État</b> : carte, lien, adresse, passerelle, DNS, bail DHCP (bouton Renouveler le bail), trames et octets, mis à jour chaque seconde.</li>
</ul>

<b>Appliquer</b> vérifie les valeurs (adresse du réseau ou de diffusion, passerelle hors du sous-réseau, DNS secondaire sans principal, nom invalide), les écrit dans CONFIG.SYS (lignes SET IP_ADDRESS, IP_NETMASK, IP_GATEWAY, IP_DNS, IP_DNS2, IP_DOMAIN, HOSTNAME, IP_INTERFACE, NETDRIVER et RUN=, remplacées à leur place) et les met en service tout de suite, sans redémarrer (TCPIPRENEW dans un fil à part) : PING et IPCONFIG suivent aussitôt. En repassant au DHCP, le carnet demande si l'on garde la passerelle et les DNS fixes. Démarré du CD-ROM, OS2-Zero garde les réglages pour la session seulement. TCPIP32.DLL lit les nouvelles variables (IP_DNS2, IP_DOMAIN, HOSTNAME, IP_INTERFACE=OFF) et le fichier HOSTS ; <code>PING 127.0.0.1</code> et le PING de sa propre adresse répondent maintenant par la boucle locale. IPCONFIG /ALL montre le DNS secondaire et l'interface désactivée. <code>TCPCFG /PAGE:n</code> ouvre une page ; <code>TCPCFG /TEST</code> (et <code>/TEST /NET</code>) écrit 41 essais sur COM1.

Essais dans QEMU : DHCP 10.0.2.15, puis adresse fixe 10.0.2.20 et un nom dans HOSTS, Appliquer : IPCONFIG et PING suivent sans redémarrage ; sur un disque dur HPFS, l'adresse fixe reste en service après un redémarrage complet, et le retour au DHCP rend à CONFIG.SYS son contenu d'origine.

<img width="640" height="480" alt="OS2-Zero : Configuration TCP/IP, page Réseau en adresse fixe" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TCPCFG1.png" />
<img width="640" height="480" alt="OS2-Zero : Configuration TCP/IP, page État" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TCPCFG2.png" />
<img width="640" height="480" alt="OS2-Zero : IPCONFIG /ALL et PING d'un nom du fichier HOSTS après le passage en adresse fixe" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TCPCFG3.png" />
<img width="640" height="480" alt="OS2-Zero : Configuration TCP/IP, page Routage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TCPCFG6.png" />

<b>Nouveau (demande 330)</b> : la page <b>Démarrage</b> a une quatrième case, <b>Serveur DNS (DNSSRV.EXE /START /MIN)</b>, grisée si <code>C:\DNSSRV.EXE</code> n'est pas installé ; Appliquer écrit ou retire la ligne <code>RUN=C:\DNSSRV.EXE /START /MIN</code> de CONFIG.SYS (la même que l'option Démarrer avec OS/2 du [Serveur DNS](Serveurs#outils-réseau--serveur-dns-appsdnssrvpas-nouveau-demande-330)). Avec le Serveur DNS en marche, <code>IP_DNS=127.0.0.1</code> (page Noms d'hôtes) fait passer les noms cherchés par OS2-Zero (HOST, PING, navigateur...) par ses zones ; il relaie les autres vers le dernier serveur DNS amont connu.

<img width="640" height="480" alt="OS2-Zero : Configuration TCP/IP, page Démarrage avec la case Serveur DNS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TCPCFG_DNSSRV.png" />

## TCPIP32 : refus (RST) d'un port fermé, la carte lue pendant les attentes (corrigé)


<b>Corrigé</b> : une connexion vers un port fermé d'OS2-Zero (par exemple le port 445 après avoir quitté ZeroSMB) restait sans réponse : le client attendait jusqu'à son délai au lieu d'être refusé. TCPIP32.DLL savait répondre RST, mais les pilotes sont scrutés (sans interruption) et les trames reçues n'étaient lues que lorsqu'un programme appelait la pile (NetPoll) ; sans programme réseau en marche, personne ne les lisait.
<ul>
	<li><b>Noyau</b> : nouvelle opération <code>KrnTaskCtl 150</code>, qui inscrit une routine de scrutation du réseau ; la boucle d'attente du noyau (<code>Idle</code>, quand une tâche attend) l'appelle au plus toutes les 20 ms, sans y entrer deux fois (<code>NetIdle</code>).</li>
	<li><b>TCPIP32.DLL</b> : dès que l'interface est configurée avec une carte (premier usage du réseau), la DLL y inscrit <code>NetPoll</code>. Les DLL restent chargées : la pile répond ensuite tant que le système tourne, même quand plus aucun programme réseau n'est ouvert (RST d'un port fermé, réponses ARP, accusés de réception). NetPoll n'attend jamais (garde <code>InPoll</code> : la résolution ARP ne patiente pas pendant la lecture des trames).</li>
	<li>Juste après le démarrage, tant qu'aucun programme n'a utilisé le réseau, TCPIP32 n'est pas chargée et rien ne répond, comme sous OS/2 quand TCP/IP n'est pas démarré.</li>
</ul>
Essais dans QEMU (e1000, ports 445 et 139 redirigés vers l'hôte) : avant, connexion depuis l'hôte vers un port fermé : délai dépassé (8 s) ; pendant un PING seulement, le refus arrivait. Après, une fois PING terminé et aucun programme réseau ouvert : refus en 0,02 s sur les deux ports.

## TCPIP32 : bannière d'un serveur envoyée dès la connexion (corrigé, demande 217)

<b>Corrigé (demande 217).</b> Un serveur qui parle le premier (FTP, SMTP, POP3, SSH, BBS Telnet...) écrit sa bannière dès qu'il accepte la connexion. Côté client, cette bannière pouvait ne jamais arriver : le programme attendait jusqu'à son délai (60 s pour <code>recv</code>), puis la bannière n'apparaissait qu'à la fermeture du socket.
<ul>
	<li><b>Cause prouvée</b> : quand l'ACK final de la poignée de main (le troisième segment, envoyé par TCPIP32 en réponse au SYN+ACK) n'atteint pas le serveur, celui-ci reste dans l'état SYN_RCVD et réémet son SYN+ACK. TCPIP32, déjà en ESTABLISHED, ignorait ce SYN+ACK répété sans y répondre (la RFC 793 demande de reconfirmer un segment en double par un ACK). Le serveur restait donc en SYN_RCVD et n'envoyait jamais ses données ; seul un segment de données du client (qui porte l'ACK) débloquait la connexion. Dans le réseau « user » de QEMU (slirp, l'hôte en 10.0.2.2), slirp ne lit même pas ce que le serveur de l'hôte a écrit tant que la poignée de main n'est pas terminée.</li>
	<li><b>Preuve</b> (QEMU, carte e1000, serveur Python sur l'hôte qui écrit une ligne dès l'acceptation, client d'essai sur COM1, capture <code>filter-dump</code>) : avec une TCPIP32 d'essai qui ne transmet pas cet ACK, la capture montre le SYN+ACK de slirp réémis après 6 s puis toutes les 12 s, chaque fois ignoré ; <code>recv</code> rend une erreur au bout de 60 s sans aucun octet, et la ligne du serveur ne part qu'avec le FIN du client. Avec la correction et le même ACK perdu, le premier SYN+ACK réémis est reconfirmé et la bannière arrive (en 6 s, le délai de réémission de slirp), trois fois sur trois ; 200 000 octets envoyés d'emblée arrivent aussi entiers.</li>
	<li><b>Correction</b> (<code>TcpIn</code>) : un SYN ou un SYN+ACK reçu sur une connexion déjà ouverte reçoit maintenant un ACK. De plus, des données (ou un FIN) transportées par le SYN+ACK lui-même, permises par la RFC 793, sont gardées et confirmées au lieu d'être jetées.</li>
	<li>Sans perte de paquet, la bannière immédiate arrivait déjà : 147 connexions de suite dans QEMU (bannière d'une ligne, deux envois rapprochés « IAC WILL ECHO, WILL SGA » puis un menu de 276 octets avec 49 combinaisons de délais de 0 à 50 ms, réception par <code>recv</code> bloquant ou par <code>select</code> puis <code>recv</code>, réponses Telnet envoyées pendant la réception), avec E1000 comme avec PCNET, et Zero TeleMate affiche le menu du BBS d'essai. L'absence du menu observée une fois pendant l'écriture de Zero TeleMate n'a pas été reproduite ; la perte de l'ACK de la poignée de main est le seul chemin trouvé dans la pile par lequel une bannière immédiate n'est jamais vue par le programme.</li>
</ul>
Essais après correction (QEMU, e1000) : bannière immédiate reçue entière 4 fois sur 4 ; 200 000 octets écrits dès l'acceptation reçus entiers (somme vérifiée) ; 19 connexions au BBS d'essai avec négociation Telnet, et Zero TeleMate (composition de <code>TELNET:10.0.2.2:2323</code>) affiche son menu ; serveur côté OS2-Zero : la bannière <code>220</code> de FTPSRV reçue 5 fois sur 5 depuis l'hôte (port redirigé) et 3 fois sur 3 par la boucle locale (127.0.0.1).

## Fichier HOSTS : C:\MPTN\ETC\HOSTS (nouveau, demande 327)

<b>Nouveau (demande 327).</b> OS2-Zero n'avait pas de fichier HOSTS à sa place d'OS/2 Warp, <code>C:\MPTN\ETC\HOSTS</code>. Il en a un maintenant, avec au moins la ligne de <code>localhost</code>, et TCPIP32.DLL le lit avant tout le reste :
<pre>
# HOSTS d'OS2-Zero (C:\MPTN\ETC\HOSTS) : noms locaux, lus par TCPIP32.DLL
# avant le DNS. Format : adresse nom [alias...] ; # commentaire.
127.0.0.1       localhost
</pre>
<ul>
	<li><b>Système installé</b> : l'installation (INSTALL.EXE) et l'Outil de migration (MIGTOOLS) créent <code>C:\MPTN\ETC\HOSTS</code> et écrivent <code>SET ETC=C:\MPTN\ETC</code> dans CONFIG.SYS, comme OS/2 Warp. Un HOSTS déjà présent (réinstallation, ou dossier <code>MPTN</code> du système d'origine pour l'Outil de migration) est gardé.</li>
	<li><b>CD-ROM en direct</b> : les répertoires du CD sont en lecture seule et l'ISO n'a qu'un niveau de répertoires ; le CONFIG.SYS du CD a donc <code>SET ETC=D:\MPTN\ETC</code>, sur le disque virtuel D:. Le fichier y est créé au premier usage du réseau.</li>
	<li><b>TCPIP32.DLL</b> cherche le fichier dans cet ordre : <code>%ETC%\HOSTS</code>, <code>C:\MPTN\ETC\HOSTS</code>, <code>D:\MPTN\ETC\HOSTS</code>, puis les anciens <code>C:\HOSTS</code> et <code>D:\HOSTS</code> (systèmes installés avant). S'il n'en trouve aucun, il crée le fichier par défaut à la première mise en service du réseau (dans <code>%ETC%</code>, sinon <code>C:\MPTN\ETC</code>, sinon <code>D:\MPTN\ETC</code>, répertoires créés au besoin) ; il ne remplace jamais un fichier présent.</li>
	<li><b>Le fichier passe en premier</b> : <code>gethostbyname</code> (PING, CURL, WGET, le Navigateur Web, les clients...) le consulte avant les noms connus d'avance. <code>localhost</code> (127.0.0.1) et le nom de l'ordinateur (<code>HOSTNAME</code>, son adresse) ne servent plus que de repli quand le fichier ne les donne pas, puis vient le DNS. Le fichier est relu à chaque recherche : une ligne ajoutée compte tout de suite, sans redémarrer.</li>
	<li><b>Configuration TCP/IP</b> (page Noms d'hôtes) lit et enregistre ce même fichier : <code>%ETC%\HOSTS</code>, sinon <code>C:\MPTN\ETC\HOSTS</code>, ou <code>D:\MPTN\ETC\HOSTS</code> si C: est en lecture seule ; le chemin s'affiche sous la liste.</li>
	<li>Bash suit aussi la variable ETC : <code>getent hosts</code> affiche ce fichier.</li>
</ul>

<img width="640" height="480" alt="Configuration TCP/IP, page Noms d'hôtes : fichier D:\MPTN\ETC\HOSTS du CD-ROM en direct, avec localhost et deux lignes ajoutées" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TCPCFG_HOSTS_MPTN.png" />

<b>Essais</b> (QEMU) :
<ul>
	<li>CD-ROM en direct : <code>SET ETC</code> donne <code>D:\MPTN\ETC</code> ; après le premier <code>PING localhost</code> (127.0.0.1, 4 réponses), <code>TYPE D:\MPTN\ETC\HOSTS</code> montre le fichier ci-dessus. <code>ECHO 10.0.2.2 passerelle gw &gt;&gt; D:\MPTN\ETC\HOSTS</code>, puis <code>PING passerelle</code> et <code>PING gw</code> : 10.0.2.2, 4 réponses chacun. Une ligne <code>10.0.2.2 os2-0</code> ajoutée : <code>PING os2-0</code> donne 10.0.2.2 (le fichier passe avant le nom intégré, qui donnait 10.0.2.15). <code>BASH -c "getent hosts"</code> liste les trois lignes. Configuration TCP/IP, page 3 : les quatre noms et le chemin <code>D:\MPTN\ETC\HOSTS</code> (capture).</li>
	<li>Disque dur fait par l'Outil de migration (compilé pour Linux, <code>/CONTENT:SYSTEM</code>), démarré dans QEMU : <code>SET ETC=C:\MPTN\ETC</code>, <code>TYPE C:\MPTN\ETC\HOSTS</code> montre le fichier, <code>PING localhost</code> répond.</li>
	<li>Non refait dans QEMU : une installation complète par INSTALL.EXE (même fichier et même ligne <code>SET ETC</code> que l'Outil de migration, code compilé).</li>
</ul>

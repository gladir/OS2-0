Le réseau d'OS2-Zero repose sur **TCPIP32.DLL** : pile TCP/IP (IP, ARP, ICMP, UDP, TCP), DHCP, DNS et une interface de sockets ; **TLS32.DLL** y ajoute TLS 1.3 pour HTTPS, IMAPS et les autres protocoles chiffrés. Les pilotes des cartes réseau (Intel PRO/1000, AMD PCnet, ENA d'AWS Nitro, Xen netfront...) sont **scrutés**, sans interruption, par une seule entrée `NETREQUEST`. Les commandes réseau (PING, HOST, IFCONFIG, IPCONFIG, NET, WGET, CURL) sont dans [Commandes](Commandes), les clients dans [Outils réseau](Programmes-Outils-réseau) et les serveurs dans [Serveurs](Serveurs).

**Sur cette page :**

- [Pilotes réseau d'AWS EC2 : ENA (Nitro) et Xen (netfront)](#pilotes-réseau-daws-ec2--ena-nitro-et-xen-netfront)
- [Outils réseau : Configuration TCP/IP (TCPCFG.PAS)](#outils-réseau--configuration-tcpip-tcpcfgpas)
- [TCPIP32 : refus (RST) d'un port fermé, la carte lue pendant les attentes (corrigé)](#tcpip32--refus-rst-dun-port-fermé-la-carte-lue-pendant-les-attentes-corrigé)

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
	<li><b>Noms d'hôtes</b> : nom de l'ordinateur, domaine local, serveurs DNS principal et secondaire, fichier HOSTS (noms locaux lus avant le DNS : <code>%ETC%\HOSTS</code>, puis <code>C:\HOSTS</code>, puis <code>D:\HOSTS</code>) ;</li>
	<li><b>Général</b> : pilote de la carte (détection automatique, E1000, PCNET, ENA, XENNET ou aucun) ;</li>
	<li><b>Démarrage</b> : Serveur Web, Serveur SSH et Bureau à distance lancés avec OS2-Zero (lignes RUN=) ;</li>
	<li><b>État</b> : carte, lien, adresse, passerelle, DNS, bail DHCP (bouton Renouveler le bail), trames et octets, mis à jour chaque seconde.</li>
</ul>

<b>Appliquer</b> vérifie les valeurs (adresse du réseau ou de diffusion, passerelle hors du sous-réseau, DNS secondaire sans principal, nom invalide), les écrit dans CONFIG.SYS (lignes SET IP_ADDRESS, IP_NETMASK, IP_GATEWAY, IP_DNS, IP_DNS2, IP_DOMAIN, HOSTNAME, IP_INTERFACE, NETDRIVER et RUN=, remplacées à leur place) et les met en service tout de suite, sans redémarrer (TCPIPRENEW dans un fil à part) : PING et IPCONFIG suivent aussitôt. En repassant au DHCP, le carnet demande si l'on garde la passerelle et les DNS fixes. Démarré du CD-ROM, OS2-Zero garde les réglages pour la session seulement. TCPIP32.DLL lit les nouvelles variables (IP_DNS2, IP_DOMAIN, HOSTNAME, IP_INTERFACE=OFF) et le fichier HOSTS ; <code>PING 127.0.0.1</code> et le PING de sa propre adresse répondent maintenant par la boucle locale. IPCONFIG /ALL montre le DNS secondaire et l'interface désactivée. <code>TCPCFG /PAGE:n</code> ouvre une page ; <code>TCPCFG /TEST</code> (et <code>/TEST /NET</code>) écrit 41 essais sur COM1.

Essais dans QEMU : DHCP 10.0.2.15, puis adresse fixe 10.0.2.20 et un nom dans HOSTS, Appliquer : IPCONFIG et PING suivent sans redémarrage ; sur un disque dur HPFS, l'adresse fixe reste en service après un redémarrage complet, et le retour au DHCP rend à CONFIG.SYS son contenu d'origine.

<img width="640" height="480" alt="OS2-Zero : Configuration TCP/IP, page Réseau en adresse fixe" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TCPCFG1.png" />
<img width="640" height="480" alt="OS2-Zero : Configuration TCP/IP, page État" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TCPCFG2.png" />
<img width="640" height="480" alt="OS2-Zero : IPCONFIG /ALL et PING d'un nom du fichier HOSTS après le passage en adresse fixe" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TCPCFG3.png" />
<img width="640" height="480" alt="OS2-Zero : Configuration TCP/IP, page Routage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TCPCFG6.png" />

## TCPIP32 : refus (RST) d'un port fermé, la carte lue pendant les attentes (corrigé)


<b>Corrigé</b> : une connexion vers un port fermé d'OS2-Zero (par exemple le port 445 après avoir quitté ZeroSMB) restait sans réponse : le client attendait jusqu'à son délai au lieu d'être refusé. TCPIP32.DLL savait répondre RST, mais les pilotes sont scrutés (sans interruption) et les trames reçues n'étaient lues que lorsqu'un programme appelait la pile (NetPoll) ; sans programme réseau en marche, personne ne les lisait.
<ul>
	<li><b>Noyau</b> : nouvelle opération <code>KrnTaskCtl 150</code>, qui inscrit une routine de scrutation du réseau ; la boucle d'attente du noyau (<code>Idle</code>, quand une tâche attend) l'appelle au plus toutes les 20 ms, sans y entrer deux fois (<code>NetIdle</code>).</li>
	<li><b>TCPIP32.DLL</b> : dès que l'interface est configurée avec une carte (premier usage du réseau), la DLL y inscrit <code>NetPoll</code>. Les DLL restent chargées : la pile répond ensuite tant que le système tourne, même quand plus aucun programme réseau n'est ouvert (RST d'un port fermé, réponses ARP, accusés de réception). NetPoll n'attend jamais (garde <code>InPoll</code> : la résolution ARP ne patiente pas pendant la lecture des trames).</li>
	<li>Juste après le démarrage, tant qu'aucun programme n'a utilisé le réseau, TCPIP32 n'est pas chargée et rien ne répond, comme sous OS/2 quand TCP/IP n'est pas démarré.</li>
</ul>
Essais dans QEMU (e1000, ports 445 et 139 redirigés vers l'hôte) : avant, connexion depuis l'hôte vers un port fermé : délai dépassé (8 s) ; pendant un PING seulement, le refus arrivait. Après, une fois PING terminé et aucun programme réseau ouvert : refus en 0,02 s sur les deux ports.

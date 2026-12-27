Le dossier **Outils réseau** du bureau regroupe les clients réseau. Ils utilisent la pile TCP/IP décrite dans [Réseau](Réseau) ; les serveurs du même dossier ont leur page : [Serveurs](Serveurs).

**Sur cette page :**

- [Outils réseau : Client FTP (APPS/FTPCLI.PAS)](#outils-réseau--client-ftp-appsftpclipas)
- [Outils réseau : Client SSH (APPS/SSHCLI.PAS)](#outils-réseau--client-ssh-appssshclipas)
- [Outils réseau : Connexion Bureau à distance (APPS/MSTSC.PAS)](#outils-réseau--connexion-bureau-à-distance-appsmstscpas)
- [Outils réseau : Client GitHub (APPS/GITCLI.PAS)](#outils-réseau--client-github-appsgitclipas)
- [Outils réseau : Client SVN (APPS/SVNCLI.PAS)](#outils-réseau--client-svn-appssvnclipas)
- [Outils réseau : Client IRC (APPS/IRCCLI.PAS)](#outils-réseau--client-irc-appsircclipas)
- [Outils réseau : Client Usenet (APPS/NNTPCLI.PAS)](#outils-réseau--client-usenet-appsnntpclipas)
- [Outils réseau : Client Gopher (APPS/GOPHERCL.PAS)](#outils-réseau--client-gopher-appsgopherclpas)
- [Outils réseau : Messagerie Telegram (APPS/TELEGRAM.PAS)](#outils-réseau--messagerie-telegram-appstelegrampas)
- [Outils réseau : Client Torrent (APPS/TORRENT.PAS) (nouveau)](#outils-réseau--client-torrent-appstorrentpas-nouveau)
- [Outils réseau : Client SourceForge (APPS/SFCLIENT.PAS) (nouveau)](#outils-réseau--client-sourceforge-appssfclientpas-nouveau)
- [Outils réseau : Bluetooth (APPS/BLUETOOT.PAS) (nouveau)](#outils-réseau--bluetooth-appsbluetootpas-nouveau)
- [Outils réseau : WiFi (APPS/WIFI.PAS) (nouveau)](#outils-réseau--wifi-appswifipas-nouveau)
- [Outils réseau : CMS Administration (APPS/CMSADMIN.PAS) (nouveau)](#outils-réseau--cms-administration-appscmsadminpas-nouveau)
- [Outils réseau : JURON Administration (APPS/JURADMIN.PAS) (nouveau)](#outils-réseau--juron-administration-appsjuradminpas-nouveau)
- [Outils réseau : Serveur Git (APPS/GITSRV.PAS) (nouveau)](#outils-réseau--serveur-git-appsgitsrvpas-nouveau)
- [Outils réseau : Zero TeleMate (TM.PAS) (nouveau)](#outils-réseau--zero-telemate-tmpas-nouveau)
- [Outils réseau : Migration de VCS (APPS/VCSMIG.PAS) (nouveau)](#outils-réseau--migration-de-vcs-appsvcsmigpas-nouveau)

## Outils réseau : Client FTP (APPS/FTPCLI.PAS)


Le dossier <b>Outils réseau</b> du bureau contient le <b>Client FTP</b> (FTPCLI.EXE), dans le genre de FileZilla : celui de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a>, porté de l'API Win32 vers celle d'OS/2 (PMWIN, PMGPI, DOSCALLS, TCPIP32) et compilé par OS2PC en un seul fichier source. Toutes ses fonctions sont reprises :

<ul>
	<li><b>FTP</b> : EPSV/PASV, FEAT, UTF-8, MLSD ou LIST (Unix et MS-DOS) ; <b>SFTP v3</b> sur SSH-2 : curve25519-sha256, clés d'hôte ssh-ed25519 et rsa-sha2-512/256 vérifiées, aes128-ctr, hmac-sha2-256, kex strict, mot de passe ou clavier interactif ; clé d'hôte inconnue présentée avec son empreinte SHA-256, puis mémorisée dans <code>knownhosts.txt</code> (commun avec le Client SSH).</li>
	<li>Barre d'outils, <b>connexion rapide</b> avec historique (<code>recentservers.xml</code>), journal en couleurs, panneaux <b>Site local</b> et <b>Site distant</b> (colonnes triables, sélection multiple, glisser-déposer).</li>
	<li><b>File d'attente</b> avec progression, onglets <i>Fichiers en attente</i>, <i>Transferts échoués</i> et <i>Transferts réussis</i> ; dossiers envoyés et téléchargés avec tout leur contenu ; transferts dans un fil de travail (<code>DosCreateThread</code>, sémaphore).</li>
	<li>Menus déroulants et contextuels : envoyer, télécharger, créer un dossier, supprimer, renommer, copier l'URL, <b>droits d'accès</b> (chmod), commande personnalisée, fichiers masqués, fichier existant (remplacer, reprendre, renommer, ignorer).</li>
	<li><b>Gestionnaire de sites</b> : <code>sitemanager.xml</code> au format de FileZilla 3 (dossiers, protocole, type d'ouverture de session, mot de passe en base64), importation et exportation.</li>
	<li>Les fichiers de configuration sont dans <code>C:\RESEAU\</code> (ou <code>D:\RESEAU\</code> au démarrage du CD-ROM).</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Client FTP, session SFTP, site local D:, transferts réussis" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_FTP_SFTP.png" />
<img width="640" height="480" alt="OS/2-0 : Client FTP, Gestionnaire de sites (site SFTP)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_FTP_SITES.png" />
<img width="640" height="480" alt="OS/2-0 : Client FTP, clé d'hôte SSH inconnue et son empreinte SHA-256" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_FTP_HOTE.png" />
<img width="640" height="480" alt="OS/2-0 : Client FTP, droits d'accès d'un fichier distant (chmod)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_FTP_DROITS.png" />
<img width="640" height="480" alt="OS/2-0 : Client FTP, session FTP" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_FTP.png" />
<img width="640" height="480" alt="OS/2-0 : Client FTP, menu contextuel du site distant" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_FTP_MENU.png" />

Écarts avec l'original : <i>Importer</i> et <i>Exporter</i> du Gestionnaire de sites demandent le chemin dans une boîte de saisie (la boîte standard de fichiers n'existe pas encore) ; <i>Ouvrir</i> un fichier local choisit l'application d'après l'extension, comme l'Explorateur OS2-Zero.

<b>Nouveau (Serveur FTP)</b> : le Client FTP se connecte aussi au <a href="Serveurs#outils-réseau--serveur-ftp-appsftpsrvpas">Serveur FTP d'OS2-Zero</a> (FTPSRV), y compris sur le même ordinateur par <code>127.0.0.1</code> : essayé dans QEMU, liste MLSD, téléchargement de 1,5 Mo (même MD5) et envoi d'un fichier.

<img width="640" height="480" alt="OS2-Zero : le Client FTP connecté au Serveur FTP du même ordinateur (127.0.0.1)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FTPSRV_FTPCLI.png" />

## Outils réseau : Client SSH (APPS/SSHCLI.PAS)


Le dossier <b>Outils réseau</b> contient aussi le <b>Client SSH</b> (SSHCLI.EXE), dans le genre de MobaXterm : celui de Pasdows 95, porté de Win32 vers Presentation Manager, DOSCALLS et TCPIP32, et compilé par OS2PC en un seul fichier source. Toutes ses fonctions sont reprises :

<ul>
	<li><b>SSH-2</b> : curve25519-sha256, clés d'hôte ssh-ed25519 et rsa-sha2-512/256 vérifiées (<code>knownhosts.txt</code>, commun avec le Client FTP), aes128-ctr, hmac-sha2-256, kex strict, mot de passe ou clavier interactif ; canal session, pty-req, shell ou exec, maintien de la connexion, code de sortie (« Session terminée (code de sortie 3) »).</li>
	<li><b>Terminal xterm</b> : couleurs 16, 256 et RVB, région de défilement, écran alternatif (<code>top</code>, <code>vi</code>), UTF-8 affiché en page de codes, graphismes DEC, historique, sélection, copier, coller, changement de taille (window-change).</li>
	<li>Barre d'outils à grandes icônes, menus Terminal, Sessions, Affichage, Outils, Paramètres, Macros et ?, barre d'état ; <b>onglets des sessions</b> (accueil, jusqu'à 8 sessions, menu contextuel), <b>MultiExec</b> (la frappe va à toutes les sessions), reconnexion.</li>
	<li>Panneau de gauche : <b>connexion rapide</b> (<code>utilisateur@serveur:port</code>) et quatre onglets : <b>Sessions</b> (arbre à dossiers, <code>sessions.xml</code>, mot de passe facultatif en base64), <b>Outils</b> (programmes d'OS/2-0 : Invite de commandes, Gestionnaire des tâches, Gestionnaire de périphériques, Explorateur OS2-Zero, Bloc-notes, Calculatrice, Client FTP, Navigateur Web ; table ASCII, générateur de mots de passe), <b>Macros</b> (enregistrement des frappes, <code>macros.xml</code>) et <b>SFTP</b> (navigateur de la session active : télécharger, envoyer, créer, renommer, supprimer).</li>
	<li>Une tâche par session (<code>DosCreateThread</code>) qui attend le réseau par <b>select</b> ; un contexte SSH par tâche, échangé sous un sémaphore d'exclusion. Pour cela, <b>TCPIP32.DLL</b> exporte maintenant <code>select</code> (ordinal 12, select d'OS/2 : tableau de sockets, délai en millisecondes) et <code>bsdselect</code> (ordinal 32, select de BSD : <code>fd_set</code> et <code>timeval</code>).</li>
	<li>Les fichiers <code>sessions.xml</code>, <code>macros.xml</code>, <code>settings.xml</code> et <code>knownhosts.txt</code> sont dans <code>C:\RESEAU\</code> (ou <code>D:\RESEAU\</code> si C: est en lecture seule).</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Client SSH, session vers un serveur Linux : ls, couleurs 16, 256 et RVB, UTF-8, graphismes DEC" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_SSH.png" />
<img width="640" height="480" alt="OS/2-0 : Client SSH, top dans l'écran alternatif" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_SSH_TOP.png" />
<img width="640" height="480" alt="OS/2-0 : Client SSH, onglet SFTP du panneau de gauche" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_SSH_SFTP.png" />
<img width="640" height="480" alt="OS/2-0 : Client SSH, nouvelle session" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_SSH_SESSION.png" />
<img width="640" height="480" alt="OS/2-0 : Client SSH, clé d'hôte inconnue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_SSH_CLE_HOTE.png" />
<img width="640" height="480" alt="OS/2-0 : Client SSH, onglet Outils" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_SSH_OUTILS.png" />

<b>Corrigé (demandes 248 et 248B) : boîtes « Nouvelle session SSH » et « Configuration du Client SSH » toutes grises.</b> Dans les deux boîtes, seuls l'en-tête, les titres des cadres (« Paramètres SSH de base », « Paramètres avancés », « Terminal », « SSH et SFTP »), le champ Commentaire et les boutons OK et Annuler apparaissaient : les champs de saisie, les étiquettes, les cases et les boutons radio des cadres restaient invisibles, sur un fond gris uni. Le Client SSH crée ses contrôles avec <code>HWND_BOTTOM</code> (l'ordre de création donne l'ordre de la touche Tab, comme les gabarits de dialogue d'OS/2) : le cadre de groupe, créé avant les champs qu'il entoure, est donc <b>au-dessus</b> d'eux dans l'ordre de superposition. Depuis l'affichage sans éclairs de PMWIN (demande 119 : le dessin d'une fenêtre exclut les fenêtres placées au-dessus d'elle), le dessin de chaque champ excluait tout le rectangle du cadre, et rien n'était dessiné. La correction est dans <b>PMWIN.DLL</b> : un cadre de groupe (<code>SS_GROUPBOX</code>) et les cadres creux (<code>SS_FGNDFRAME</code>, <code>SS_BKGNDFRAME</code>, <code>SS_HALFTONEFRAME</code>), qui ne peignent pas leur intérieur, ne découpent plus le dessin des contrôles placés sous eux (comme dans PM, où les contrôles sœurs sans <code>WS_CLIPSIBLINGS</code> ne se découpent pas) ; ils ne prennent pas non plus les clics : un clic dans un champ du cadre lui donne le focus (avant, il allait au cadre). Toutes les boîtes construites de la même façon (gabarits <code>WinLoadDlg</code> / <code>WinCreateDlg</code>, qui créent aussi leurs contrôles avec <code>HWND_BOTTOM</code>) en profitent. Vérifié dans QEMU : les deux boîtes s'affichent entières, et un clic dans les champs Utilisateur et Nom y place bien le curseur.

<img width="640" height="480" alt="OS2-Zero : Client SSH, boîte Nouvelle session SSH corrigée (demande 248)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SSHCLI_NOUVELLE_SESSION.png" />
<img width="640" height="480" alt="OS2-Zero : Client SSH, boîte Configuration du Client SSH corrigée (demande 248B)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SSHCLI_CONFIGURATION.png" />

## Outils réseau : Connexion Bureau à distance (APPS/MSTSC.PAS)


Le dossier <b>Outils réseau</b> contient aussi la <b>Connexion Bureau à distance</b> (MSTSC.EXE, icône d'un écran distant relié à un ordinateur) : le client <b>RDP</b> (Remote Desktop Protocol) de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a>, porté de Win32 vers Presentation Manager, DOSCALLS et TCPIP32, avec l'apparence d'OS/2 Warp 3, et compilé par OS2PC en un seul fichier source. Il ouvre une session sur <b>Windows Server 2008 à 2022</b> (dont Windows Server 2019), Windows 7 à 11, xrdp ou FreeRDP.

<ul>
	<li><b>Boîte de connexion</b> grise de PM (contrôles natifs) : <b>ordinateur</b> (nom ou adresse, <i>serveur:port</i> si le port n'est pas 3389), <b>nom d'utilisateur</b> (<i>DOMAINE\nom</i> ou <i>nom</i>), <b>mot de passe</b> (masqué), <b>domaine</b> et <b>taille de l'écran</b> (liste déroulante : 640 x 480, 800 x 600, 1024 x 768 ou plein écran) ; menus Connexion et Aide ; Tab et Maj+Tab, Entrée = Connexion, Échap = Quitter. Le dernier ordinateur, l'utilisateur de chaque serveur, le domaine et la taille sont gardés dans OS2.INI (application <code>PM_RemoteDesktop</code>) ; le mot de passe n'est jamais enregistré.</li>
	<li><b>Sécurité</b> : <b>TLS 1.2</b> (ECDHE x25519, AES-128-GCM, SHA-256) et l'authentification au niveau du réseau (<b>NLA</b>) de Windows Server 2019 : <b>CredSSP</b> version 6, NTLMv2 avec signature et scellement RC4, clé publique du serveur liée par SHA-256 avec un nonce, TSCredentials.</li>
	<li><b>Connexion</b> : X.224 (négociation de la sécurité), MCS et GCC, Erect Domain, Attach User, Channel Join, Client Info (ouverture de session automatique), licences, Demand Active / Confirm Active, Synchronize, Control, Font List ; messages d'erreur du serveur en français (mauvais mot de passe, compte désactivé…).</li>
	<li><b>Affichage</b> : mises à jour par le chemin rapide (fast-path, fragments réassemblés) ou classiques, bitmaps non compressés ou compressés en RLE entrelacé (8, 15, 16 et 24 bits), palette ; l'écran distant est gardé dans une image de 24 bits dessinée par <code>GpiDrawBits</code> dans une fenêtre de PM avec barres de défilement, ou en <b>plein écran</b> sans cadre (Ctrl+Alt+Pause ou Ctrl+Alt+Entrée).</li>
	<li><b>Entrées</b> : clavier par codes de balayage, souris (trois boutons) et <b>molette</b> par le chemin rapide ; menu <b>Session</b> : Envoyer Ctrl+Alt+Suppr (aussi Ctrl+Alt+Fin), Plein écran, Déconnecter (avec confirmation, retour à la boîte de connexion).</li>
	<li>La réception tourne dans une tâche (<code>DosCreateThread</code>) qui attend le réseau par <code>select</code> et parle à la fenêtre par <code>WinPostMsg</code> ; l'image de l'écran et les envois sont protégés par des sémaphores d'exclusion (<code>DosRequestMutexSem</code>).</li>
	<li><b>Molette de la souris</b> : ce travail l'a ajoutée à OS/2-0. Le noyau reconnaît la souris PS/2 IntelliMouse (paquets de 4 octets, message « Souris PS/2 a molette (IntelliMouse). » au démarrage), MOUCALLS.DLL produit les événements de molette ($0100 vers le haut, $0200 vers le bas, si le masque des événements les demande) et PMWIN.DLL envoie <code>WM_VSCROLL</code> (SB_LINEUP, SB_LINEDOWN) à la fenêtre sous le pointeur : les listes, les dossiers et les programmes avec une barre de défilement défilent à la molette (pas le bureau).</li>
</ul>

Essayé avec le serveur <b>FreeRDP</b> (shadow, NLA et NTLMv2 obligatoires, 800 x 600) et <b>xrdp</b> (TLS seul) : ouverture de session, affichage, frappe dans un terminal, souris, sélection et collage, molette, défilement, plein écran, mauvais mot de passe, déconnexion. Avec QEMU (<code>-nic user,model=e1000</code>), le serveur de l'hôte est <b>10.0.2.2</b>.

<img width="640" height="480" alt="OS/2-0 : Connexion Bureau à distance, boîte de connexion" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_DISTANCE.png" />
<img width="640" height="480" alt="OS/2-0 : Connexion Bureau à distance, session de 800 x 600 dans une fenêtre (serveur FreeRDP avec NLA)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_DISTANCE_SESSION.png" />
<img width="640" height="480" alt="OS/2-0 : Connexion Bureau à distance en plein écran" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_DISTANCE_PLEIN_ECRAN.png" />

<b>Nouveau : banderole rouge de la mémoire saturée.</b> Sur une machine qui a peu de mémoire (32 ou 64 Mo), surtout avec une définition de <b>1280 x 1024 en 32 bits de couleurs</b> en plein écran (l'image de l'écran distant à elle seule prend alors près de 4 Mo, en plus des 4 Mo du tampon de réassemblage et des 4 Mo du tampon de décompression), le client pouvait donner l'impression de marcher à moitié : image noire ou en morceaux, sans explication. Il affiche maintenant une <b>banderole rouge</b> dans le bas de la fenêtre (ou de l'écran en plein écran), en lettres blanches :

<ul>
	<li>« <b>Mémoire saturée à 108 % : application instable, image incomplète. Installez de la mémoire sur cette machine (il manque environ 4 Mo).</b> » ; dans une fenêtre plus étroite, un texte plus court (« Mémoire saturée à 103 % : application instable, installez de la mémoire. ») ;</li>
	<li>elle apparaît quand une allocation de mémoire du client a été refusée (<code>DosAllocMem</code>), quand une mise à jour de l'écran a dû être abandonnée faute de tampon, ou quand il reste moins de 1 Mo de libre dans le système ;</li>
	<li>le <b>taux de saturation</b> = (mémoire occupée + mémoire demandée et refusée) / mémoire totale, d'après <code>DosQuerySysInfo</code> (QSV_TOTPHYSMEM et QSV_TOTAVAILMEM) ; il dépasse 100 % quand le client a demandé plus que ce qui restait. La quantité qui manque (« il manque environ N Mo ») est la mémoire refusée, plus ce qu'il faut pour revenir à 1 Mo de libre ;</li>
	<li>une minuterie d'une seconde recalcule le taux et redessine la banderole ; elle disparaît d'elle-même quand de la mémoire se libère (aucune allocation refusée et plus de 1 Mo de libre) ;</li>
	<li>à la connexion, les tampons manquants sont redemandés ; si même ceux d'envoi et de réception ne peuvent être obtenus, la connexion n'est pas tentée et une boîte le dit : « Mémoire saturée à N % : la connexion est impossible. Fermez des applications ou installez de la mémoire sur cette machine. »</li>
</ul>

<b>Corrigé</b> : quand le serveur change la taille de l'écran (nouveau Demand Active), l'ancienne image de l'écran est rendue au système (<code>DosFreeMem</code>) au lieu d'être perdue ; et quand le tampon de l'image, de réassemblage ou de décompression manque, la mise à jour est ignorée (et comptée) au lieu d'être écrite à l'adresse 0.

Essayé dans QEMU contre xrdp : avec <b>32 Mo</b> (9,4 Mo de libre), session de 1280 x 1024 en 32 bits en plein écran : l'image de l'écran ne peut être allouée, la banderole indique 108 % et qu'il manque environ 4 Mo ; session de 1024 x 768 dans une fenêtre sur un bureau de 640 x 480 : 103 %. Avec <b>64 Mo</b> (42 Mo de libre), la même session de 1280 x 1024 en 32 bits s'affiche entièrement, sans banderole.

<img width="640" height="480" alt="OS2-Zero : Connexion Bureau à distance avec 32 Mo, banderole rouge de la mémoire saturée (session de 1024 x 768 dans une fenêtre)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_DISTANCE_MEMOIRE.png" />
<img width="640" height="512" alt="OS2-Zero : Connexion Bureau à distance en plein écran à 1280 x 1024 en 32 bits avec 32 Mo, banderole rouge de la mémoire saturée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_DISTANCE_MEMOIRE_1280.png" />

## Outils réseau : Client GitHub (APPS/GITCLI.PAS)


Les dossiers <b>Outils réseau</b> et <b>Developer Kit</b> contiennent aussi le <b>Client GitHub</b> (deux objets, le même programme GITCLI.EXE, icône du disque noir de GitHub et d'un graphe de branches), dans le genre de GitHub Desktop : celui de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a>, porté de Win32 vers Presentation Manager, DOSCALLS, TCPIP32 et TLS32 en un seul fichier source compilé par OS2PC (aucune API d'OS/2 n'a manqué).

<ul>
	<li><b>Git en Pascal</b> : SHA-1, zlib (inflate et deflate), objets libres, <b>packs</b> et index v2, deltas OFS_DELTA et REF_DELTA, index DIRC, .gitignore, statut, <b>fusion à trois voies</b> avec conflits (marqueurs, MERGE_HEAD) et résolution, différences.</li>
	<li><b>Réseau</b> : protocole intelligent en <b>http://</b>, <b>https://</b> (TLS32) et <b>git://</b> : <b>cloner</b>, récupérer, <b>tirer</b>, <b>pousser</b>, publier ; API de GitHub.com avec un jeton (liste des dépôts, publication) ; WININET n'existant pas sous OS/2, un client HTTP/1.1 sur TCPIP32 (Content-Length, « chunked », redirections) ; proxy des Options ou de <code>SET HTTP_PROXY</code> (tunnel CONNECT).</li>
	<li><b>Fenêtre</b> : onglets <b>Modifications</b> (cases à cocher, résumé, description, Valider) et <b>Historique</b>, différences en couleurs, branches (nouvelle, renommer, supprimer, extraire une branche distante), liste des dépôts, boîtes Cloner, Options (jeton, identité, proxy), paramètres du dépôt et « Parcourir » (au lieu de SHBrowseForFolder) ; menus et menus contextuels de PM, contrôles natifs (MLE pour la description) ; fil réseau DosCreateThread ; Explorateur, Invite de commandes et Navigateur Web lancés par DosExecPgm ; réglages dans C:\RESEAU\GITCLI.INI (D:\RESEAU quand C: est en lecture seule).</li>
	<li><b>Corrigé</b> par rapport à Pasdows : le compteur d'avance et de retard (un retard de trop dans un long historique), la touche Tab de la fenêtre principale, le clavier qui ne revenait pas après la fermeture d'une boîte.</li>
	<li><b>Paramètres</b> : <code>GITCLI chemin</code>, <code>/CLONE:url /DIR:chemin</code>, <code>/TEST [/URL:url]... [/RO:url]...</code> : 23 essais (SHA-1, zlib, objets, packs et deltas, statut, diff, historique, branches, fusion et conflit, puis clonage, validation, push et pull sur des serveurs git://, http:// et https://, et clonages de dépôts publics de GitHub.com) ; <code>/INDEX:pack /DIR:chemin</code> indexe un pack reçu dans un dépôt neuf et mesure le temps sur COM1.</li>
	<li><b>Gros dépôts</b> : le noyau d'OS/2-0 ne préempte pas un programme de PM ; pendant un clonage, le fil réseau calculait donc sans rendre la main, et tout le système (pointeur de la souris compris) restait figé pendant la reconstitution des gros fichiers. Cloner OS2-0 lui-même montre bien le problème : 193 versions des images ISO de 26 à 48 Mo, plus de 5 Go à reconstituer et à hacher. Le fil cède maintenant le processeur toutes les 30 ms (DosSleep(0)) dans les longs calculs (inflate, deltas, SHA-1, lectures et écritures). La compression SHA-1 est en assembleur 386 déroulé : elle prenait la moitié du temps. Les objets reconstitués de 2 Mo au plus restent en mémoire (8 Mo en tout) pour les chaînes de deltas : un README.md de 50 versions n'est plus reconstitué depuis la racine de sa chaîne pour chaque version. La barre d'état avance à chaque gros objet. Le Client SVN cède aussi le processeur (MD5, svndiff, fichiers).</li>
	<li><b>OS2PC</b> : en écrivant ce SHA-1 en assembleur, des instructions disparaissaient du binaire sans message. Le lexeur lisait <code>6ED9EBA1h</code> comme le réel 6E9 suivi de <code>D9EBA1h</code>, et <code>08F1BBCDCh</code> comme 8 suivi d'un identificateur. Dans les blocs asm des programmes, <code>db</code>, <code>dw</code>, <code>bswap</code>, <code>jecxz</code>, <code>cli</code> et <code>sti</code> n'étaient pas assemblés. Les constantes hexadécimales à suffixe h sont maintenant lues comme telles pour toutes les cibles, et les blocs asm passent par l'assembleur du noyau (instructions système, <code>db/dw/dd</code>, <code>bswap</code>, <code>jecxz</code>). Une instruction qui ne produit aucun octet est maintenant une erreur de compilation, avec son numéro de ligne. Les PUSH, POP et MOV de registres de segment, sans objet en modèle plat, sont ignorés expressément. Effets sur les binaires : RDTSC (<code>db 0Fh, 31h</code>) est maintenant réellement exécuté dans TLS32.DLL, FTPCLI et MSTSC, au lieu de rendre le contenu d'EAX (une meilleure source d'aléa pour TLS). Do16CLI et Do16STI de PMMERGE.DLL masquent et autorisent vraiment les interruptions. DOSKEY garde son code résident DOS (INT 21h) pour Turbo Pascal seulement : sous OS/2-0, <code>DOSKEY</code> explique que ce mode n'existe pas et <code>DOSKEY /SHELL</code> lance l'interpréteur. Les autres binaires sont identiques octet pour octet, noyau compris.</li>
</ul>

<img width="800" height="600" alt="OS/2-0 : Client GitHub, modifications et différences" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_GITHUB.png" />
<img width="800" height="600" alt="OS/2-0 : Client GitHub, historique" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_GITHUB_HISTORIQUE.png" />
<img width="800" height="600" alt="OS/2-0 : Client GitHub, branches" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_GITHUB_BRANCHES.png" />
<img width="800" height="600" alt="OS/2-0 : Client GitHub, cloner un dépôt" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_GITHUB_CLONER.png" />

## Outils réseau : Client SVN (APPS/SVNCLI.PAS)


Les dossiers <b>Outils réseau</b> et <b>Developer Kit</b> contiennent aussi le <b>Client SVN</b> (deux objets, le même programme SVNCLI.EXE, icône d'un dossier de copie de travail et des branches d'un dépôt) : le client <b>Subversion</b> de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a>, dans le genre du Client GitHub, porté de Win32 vers Presentation Manager, DOSCALLS, TCPIP32 et TLS32 en un seul fichier source compilé par OS2PC (aucune API d'OS/2 n'a manqué).

<ul>
	<li><b>Copie de travail</b> (.pasvn) : statut, <b>extraction</b>, <b>mise à jour</b> avec fusion à trois voies (conflits <i>.mine</i> et <i>.rN</i>, résolution), <b>validation</b> (ajouts, dossiers, suppressions, <b>svn:ignore</b>), annulation, <b>branches</b> (création, changement, retour), <b>historique</b> et <b>différences</b> en couleurs lues sur le serveur.</li>
	<li><b>Protocoles</b> : <b>svn://</b> (ra_svn, ANONYMOUS et CRAM-MD5, svndiff0) et WebDAV / HTTP v2 de mod_dav_svn en <b>http://</b> et <b>https://</b> : WININET n'existant pas sous OS/2, un client HTTP/1.1 sur TCPIP32 (connexion gardée, corps « chunked », réponses 100) et TLS32 pour https ; proxy des Options ou de <code>HTTP_PROXY</code> (tunnel CONNECT).</li>
	<li><b>Pour OS/2</b> : fenêtre de PM aux menus, onglets et boîtes de l'original (contrôles PM, MLE pour la description), fil réseau DosCreateThread avec verrou DosCreateMutexSem, réglages dans OS2.INI au lieu de SVNCLI.INI, boîte « Choisir un dossier » (lecteurs et sous-dossiers) au lieu de SHBrowseForFolder, DosExecPgm au lieu de ShellExecute.</li>
	<li><b>Paramètres</b> : <code>SVNCLI dossier</code> ouvre une copie de travail, <code>SVNCLI url dossier</code> en extrait une, <code>/CHECKOUT url dossier</code> extrait sans fenêtre, <code>/USER:</code> et <code>/PASS:</code>, <code>/TEST [urls]</code> : 45 essais (MD5, HMAC-MD5, svndiff, différences, fusions, protocoles, puis extraction, validation, fusion, conflit, annulation, suppression, historique et branches sur un serveur svn://, http:// et https://).</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Client SVN, copie de travail" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_SVN.png" />
<img width="640" height="480" alt="OS/2-0 : Client SVN, historique et différences" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_SVN_HISTORIQUE.png" />
<img width="640" height="480" alt="OS/2-0 : Client SVN, extraire une copie de travail" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLIENT_SVN_EXTRAIRE.png" />

## Outils réseau : Client IRC (APPS/IRCCLI.PAS)


Le dossier <b>Outils réseau</b> contient le <b>Client IRC</b> (IRCCLI.EXE, icône d'une bulle blanche portant le <b>#</b> d'un canal et d'une bulle jaune de réponse) : un client <b>Internet Relay Chat</b> complet, écrit pour OS2-Zero en un seul fichier source compilé par OS2PC, avec l'apparence d'OS/2 Warp (menus déroulants à mnémoniques, barre d'outils à icônes dessinées, boîtes de dialogue grises) et les seules API d'OS/2 : PMWIN, PMGPI, PMMERGE, DOSCALLS, TCPIP32 et TLS32.

<ul>
	<li><b>Protocole</b> (RFC 1459, RFC 2812 et IRCv3 courant) : connexion TCP (port 6667) ou chiffrée par <b>TLS</b> (port 6697, TLS 1.3 ou 1.2 par TLS32.DLL), mot de passe du serveur (PASS), capacités <b>CAP LS 302</b> (multi-prefix, away-notify, sasl), authentification <b>SASL PLAIN</b>, pseudo de rechange (433), ISUPPORT (PREFIX, CHANTYPES, NETWORK, CASEMAPPING), canaux rejoints automatiquement, PING/PONG et mesure de la latence, reconnexion automatique avec retour dans les canaux, contrôle du débit des envois (anti-inondation), CTCP (ACTION, VERSION, PING, TIME, CLIENTINFO...), textes en UTF-8 ou Latin-1 convertis vers la page de codes 850.</li>
	<li><b>Fenêtre</b> : barre de menus Fichier, Édition, Affichage, Canal, Utilisateur, Options, Fenêtre, Aide ; onglets (état du serveur, canaux, conversations privées, liste des canaux, aide) colorés selon l'activité (message, mention de votre pseudo) ; ligne du sujet et des modes ; zone des messages dessinée par GPI avec horodatage, couleur de chaque pseudo, retrait des lignes suivantes d'un long message, <b>couleurs et mise en forme de mIRC</b> (gras, 16 couleurs, inverse, souligné) ; liste des utilisateurs triée par rang (~ &amp; @ % +) avec menu contextuel (Whois, opérateur, parole, expulser, bannir, ignorer, CTCP) ; barre d'état (pseudo et modes, serveur et chiffrement, latence, nombre d'utilisateurs).</li>
	<li><b>Saisie</b> : historique, complétion des pseudos, des canaux et des commandes par Tab, Alt+1 à Alt+9 pour changer de fenêtre, Pg.Préc / Pg.Suiv ; sélection de lignes à la souris copiées dans le presse-papiers ; double clic sur une adresse http(s):// (Navigateur Web) ou sur un #canal (rejoindre).</li>
	<li><b>Commandes</b> : /join /part /msg /query /me /notice /nick /topic /kick /ban /op /voice /mode /whois /who /away /list /names /invite /ctcp /ignore /raw /server /quit /help et une trentaine d'autres (fenêtre d'aide par /help).</li>
	<li><b>Boîte Connexion</b> : réseaux favoris (Libera.Chat, OFTC, EFnet, IRCnet, Undernet, DALnet, QuakeNet, Rizon, Snoonet ou serveur personnalisé), pseudo et pseudo de rechange, compte SASL ; réglages dans OS2.INI ; les mots de passe ne sont jamais enregistrés. Journaux (si l'option est cochée) dans C:\RESEAU\IRC\.</li>
	<li><b>Pour OS2-Zero</b> : un fil réseau (DosCreateThread) et deux files d'octets protégées par un sémaphore (DosCreateMutexSem) ; l'interface n'attend jamais le réseau. TLS32.DLL a reçu un septième point d'entrée, <b>TLSPENDING</b>, qui indique les enregistrements TLS déjà reçus que <code>select()</code> ne voit plus sur la socket.</li>
</ul>

Essais dans QEMU contre un serveur IRC d'essai : connexion en clair et en TLS 1.3 avec SASL, accueil et MOTD, canal avec ses robots (couleurs, /me, adresses, long message), envoi d'un message et réponse, liste des canaux, menus et boîtes.

<img width="640" height="480" alt="OS2-Zero : dossier Outils réseau avec le Client IRC" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/IRCCLI0.png" />
<img width="640" height="480" alt="OS2-Zero : Client IRC, boîte Connexion à un serveur IRC" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/IRCCLI1.png" />
<img width="640" height="480" alt="OS2-Zero : Client IRC, canal #os2zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/IRCCLI2.png" />
<img width="640" height="480" alt="OS2-Zero : Client IRC, liste des canaux" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/IRCCLI3.png" />

## Outils réseau : Client Usenet (APPS/NNTPCLI.PAS)


Le dossier <b>Outils réseau</b> contient aussi le <b>Client Usenet</b> (NNTPCLI.EXE, icône d'un journal plié devant le globe du réseau) : un lecteur de <b>nouvelles Usenet</b> complet, écrit pour OS2-Zero en un seul fichier source compilé par OS2PC, avec l'apparence d'OS/2 Warp (menus déroulants à mnémoniques, barre d'outils à icônes dessinées, volets à barre de titre, boîtes de dialogue grises) et les seules API d'OS/2 : PMWIN, PMGPI, PMMERGE, DOSCALLS, TCPIP32 et TLS32.

<ul>
	<li><b>Protocole</b> (NNTP, RFC 3977) : connexion TCP (port 119) ou chiffrée par <b>TLS</b> (port 563, TLS 1.3 ou 1.2 par TLS32.DLL), CAPABILITIES, MODE READER, <b>AUTHINFO USER/PASS</b> (aussi quand le serveur la demande en cours de route, code 480), LIST ACTIVE et LIST NEWSGROUPS (descriptions), GROUP, <b>OVER</b> (ou XOVER pour les serveurs anciens), ARTICLE par numéro ou par Message-ID, POST, DATE ; une commande à la fois dans une file ; reconnexion automatique à la commande suivante quand le serveur a fermé une connexion inactive, avec reprise du groupe ouvert.</li>
	<li><b>Fenêtre à trois volets</b> : à gauche les <b>groupes abonnés</b> et leur nombre d'articles non lus ; à droite la <b>liste des articles</b> (marque des non lus, sujet en <b>fils de discussion</b> avec retrait, auteur, date, lignes ; tri par un clic sur l'en-tête d'une colonne) et, dessous, l'<b>article</b> (en-têtes principaux ou tous les en-têtes, texte replié à la largeur du volet, citations <code>&gt; &gt;&gt; &gt;&gt;&gt;</code> en couleur, signature en gris, adresses soulignées). Les séparateurs se déplacent à la souris ; barre d'état (serveur et chiffrement, articles et non lus, activité).</li>
	<li><b>Lecture</b> : MIME (text/plain, format=flowed, quoted-printable, base64, multipart/mixed et alternative, HTML ramené à du texte), jeux de caractères UTF-8, ISO-8859-1/15 et Windows-1252 convertis vers la page de codes 850, en-têtes encodés (RFC 2047) ; <b>pièces jointes</b> MIME et <b>uuencode</b> enregistrées dans C:\RESEAU\NEWS\PJ\ ; double clic sur une adresse http(s):// (Navigateur Web) ou sur un &lt;Message-ID&gt; (l'article cité) ; source de l'article ; copier, rechercher, enregistrer.</li>
	<li><b>Navigation au clavier</b> : N ou Espace (non lu suivant, d'un groupe à l'autre), P, T (fil suivant), M (lu / non lu), K (fil lu), C (groupe lu), R (répondre), Ctrl+N, F5, Tab entre les volets ; marques de lecture gardées par serveur en plages au format des fichiers <b>.newsrc</b> (C:\RESEAU\NEWS\serveur.RC).</li>
	<li><b>Abonnements</b> : la liste de tous les groupes du serveur (des dizaines de milliers chez les grands serveurs) dessinée par le programme, filtre par partie du nom ou motif (<code>comp.os.*</code>), descriptions, groupes modérés, case à cocher par groupe.</li>
	<li><b>Rédaction</b> : nouvel article ou <b>réponse</b> avec texte cité et References, dans un éditeur de texte maison (retour à la ligne automatique à 72 colonnes, citations en couleur, coller, Ctrl+U pour enlever une citation) ; signature ; envoi en UTF-8 8 bits, sujet et nom encodés selon la RFC 2047 ; un article refusé est gardé comme brouillon ; <b>annulation</b> de son propre article (Control: cancel). Identité (nom, adresse, organisation, fuseau horaire, signature) et préférences dans OS2.INI ; le mot de passe n'est jamais enregistré.</li>
	<li><b>Serveurs proposés</b> : Eternal September, Gmane, Solani, serveur local ou personnalisé.</li>
</ul>

Essais dans QEMU contre un serveur NNTP d'essai : connexion en clair et en TLS 1.3, compte demandé par le serveur (480, AUTHINFO USER/PASS), liste des groupes et abonnements, vue d'ensemble d'un groupe en fils, articles en quoted-printable, base64, multipart avec pièce jointe et uuencode, réponse citée envoyée par POST et relue dans le groupe.

<img width="640" height="480" alt="OS2-Zero : dossier Outils réseau avec le Client Usenet" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NNTPCLI0.png" />
<img width="640" height="480" alt="OS2-Zero : Client Usenet, abonnements aux groupes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NNTPCLI1.png" />
<img width="640" height="480" alt="OS2-Zero : Client Usenet, articles en fils de discussion" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NNTPCLI2.png" />
<img width="640" height="480" alt="OS2-Zero : Client Usenet, rédaction d'une réponse" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NNTPCLI3.png" />

## Outils réseau : Client Gopher (APPS/GOPHERCL.PAS)


Le dossier <b>Outils réseau</b> contient aussi le <b>Client Gopher</b> (GOPHERCL.EXE, icône d'un menu Gopher devant le globe du réseau) : un navigateur de l'<b>espace Gopher</b>, le système de documents en réseau né en 1991 à l'Université du Minnesota et toujours vivant (Floodgap, SDF, Quux...). Il est écrit pour OS2-Zero en un seul fichier source compilé par OS2PC, avec l'apparence d'OS/2 Warp (menus déroulants à mnémoniques, barre d'outils à icônes dessinées, barre d'adresse, barre d'état, boîtes de dialogue grises) et les seules API d'OS/2 : PMWIN, PMGPI, PMMERGE, DOSCALLS et TCPIP32.

<ul>
	<li><b>Protocole</b> (Gopher, RFC 1436 ; adresses <code>gopher://hôte:port/Tsélecteur</code>, RFC 4266) : une connexion TCP par requête (port 70 par défaut), sélecteur suivi de CR LF (pour une recherche : sélecteur, tabulation et mots cherchés), réception jusqu'à la fermeture ; fin de menu et de texte par un point seul, points doublés retirés. Toute la connexion (résolution du nom, connexion, envoi, réception) vit dans une <b>tâche séparée</b> (DosCreateThread) qui passe les octets à l'interface par une file protégée par un sémaphore : la fenêtre n'est jamais bloquée et le document s'affiche au fil de l'arrivée ; bouton Arrêter.</li>
	<li><b>Menus</b> dessinés dans la fenêtre avec une <b>icône par type d'élément</b> : dossier (1), feuille (0), loupe (7 recherche), globe (h page Web), terminal (8 et T Telnet), image (g, I, p), son (s), disquette (9, 5 et autres binaires), cercle rouge (3 erreur) ; lignes d'information (i) en noir. Un clic ouvre le lien ; Haut, Bas, Page précédente et suivante, Entrée au clavier ; la barre d'état montre l'adresse du lien sous le pointeur.</li>
	<li><b>Documents texte</b> avec défilement et retour à la ligne automatique ; <b>UTF-8</b> ou <b>Latin-1</b> détecté automatiquement (ou choisi dans Affichage) et converti vers la page de codes 850 ; recherche dans la page, copie de la page ou d'une adresse dans le presse-papiers, enregistrement de la page.</li>
	<li><b>Recherches</b> (type 7) : boîte de saisie des mots cherchés ; les résultats sont un menu comme les autres.</li>
	<li><b>Téléchargements</b> : fichiers binaires, images, sons et documents enregistrés par défaut dans C:\RESEAU\GOPHER\ (boîte d'enregistrement ; phase de la connexion et taille reçue dans la barre d'état) ; les liens <code>h</code> vers une adresse http:// ou https:// s'ouvrent dans le <b>Navigateur Web</b> d'OS2-Zero.</li>
	<li><b>Navigation</b> : Précédent et Suivant (Alt+Gauche, Alt+Droite), Haut (menu parent), Accueil, Actualiser (F5), historique de 64 pages qui garde la position de lecture (Ctrl+H, page about:historique), <b>signets</b> gardés dans OS2.INI (Ctrl+D pour ajouter, Ctrl+B ou menu Signets, page about:signets ; Floodgap, Veronica-2, Gopherpedia, Quux.org et SDF au départ), page d'accueil réglable, aide (F1).</li>
	<li><b>Erreurs</b> présentées en page : sélecteur introuvable (élément de type 3), serveur qui ne répond pas, serveur introuvable (nom inconnu), avec des liens vers la page d'accueil, les signets et l'aide.</li>
</ul>

Essais dans QEMU contre un serveur Gopher d'essai (menus en UTF-8, document texte avec point doublé, texte en Latin-1, recherche de type 7, logithèque) : navigation par clic et au clavier, Précédent, recherche « gopher », téléchargement d'un fichier binaire de 293 Ko dans C:\RESEAU\GOPHER\, ajout d'un signet, pages des signets et de l'historique, sélecteur introuvable et port fermé.

<img width="640" height="480" alt="OS2-Zero : dossier Outils réseau avec le Client Gopher" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GOPHER0.png" />
<img width="640" height="480" alt="OS2-Zero : Client Gopher, menu d'un serveur Gopher" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GOPHER1.png" />
<img width="640" height="480" alt="OS2-Zero : Client Gopher, document texte" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GOPHER2.png" />
<img width="640" height="480" alt="OS2-Zero : Client Gopher, résultats d'une recherche" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GOPHER3.png" />
<img width="640" height="480" alt="OS2-Zero : Client Gopher, logithèque (fichiers à télécharger)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GOPHER4.png" />

<b>Nouveau</b> : OS2-Zero a aussi son propre <b>Serveur Gopher</b> (GOPHSRV.EXE, même dossier ; voir [Serveurs](Serveurs#outils-réseau--serveur-gopher-appsgophsrvpas-nouveau)). Son bouton <b>Client Gopher</b> ouvre le Client Gopher sur le serveur du poste (<code>gopher://adresse/</code>), qui en affiche les menus, enregistre ses fichiers et y fait des recherches.

## Outils réseau : Messagerie Telegram (APPS/TELEGRAM.PAS)


Le dossier <b>Outils réseau</b> contient la <b>Messagerie Telegram</b> (TELEGRAM.EXE, icône d'une bulle de conversation et d'un avion en papier) : un client <b>Telegram</b> qui se connecte à un <b>vrai compte</b> en parlant directement aux serveurs de Telegram, comme les applications officielles, avec menus déroulants et boîtes grises d'OS/2.

<ul>
	<li><b>Compte</b> : Telegram n'accepte que les programmes enregistrés. Chaque utilisateur crée sa propre application (gratuite) sur <code>https://my.telegram.org</code> (API development tools) et entre <b>api_id</b> et <b>api_hash</b> dans <b>Options → Paramètres de connexion</b> ; ils restent sur le poste (OS2.INI, application PM_Telegram), jamais dans le source. <b>Aide → Obtenir un api_id</b> donne la marche à suivre.</li>
	<li><b>Connexion</b> (Fichier → Connexion) : numéro de téléphone, code envoyé par Telegram (dans l'application des autres appareils ou par SMS), puis, si le compte en a un, mot de passe de la <b>validation en deux étapes</b> (SRP : PBKDF2-SHA512 à 100 000 tours, calcul modulaire de 2048 bits). La session chiffrée est gardée dans <code>C:\TELEGRAM\SESSION.DAT</code> ; Déconnexion du compte l'efface.</li>
	<li><b>Protocole MTProto 2.0</b> écrit en Pascal : SHA-1, SHA-256, SHA-512, HMAC, PBKDF2, AES-256 en mode IGE, RSA, Diffie-Hellman (multiplication de Montgomery en assembleur 386) pour créer la clé d'autorisation ; messages chiffrés, conteneurs, acquittements, sel du serveur, changements de centre de données (*_MIGRATE_X). Le schéma TL de la couche 237 est écrit dans le source par l'outil hôte <code>TOOLS/MKTL.PY</code> ; un décodeur générique lit chaque réponse en un arbre.</li>
	<li><b>Transports</b> : TCP (format « intermediate », port 443) ou HTTPS (POST <code>/apiw1</code> vers les serveurs web.telegram.org, par TLS32.DLL), avec un mandataire HTTP facultatif ; en mode automatique, TCP puis HTTPS. La tâche réseau tourne à part : la fenêtre n'est jamais bloquée.</li>
	<li><b>Conversations</b> : liste des conversations (personnes, groupes, canaux) à gauche, bulles des messages à droite (les miens à droite), ligne de saisie et bouton Envoyer ; nouveaux messages relevés toutes les 3 secondes (son à l'arrivée), messages plus anciens, recherche d'une conversation, marquer comme lue, enregistrer la conversation ; photos reçues dans une visionneuse ; envoi d'une image JPEG ou BMP.</li>
	<li><b>La caméra</b> (CAMERA.DLL, menu Caméra) : aperçu en direct, <b>photo</b> (encodeur JPEG de base 4:2:0 écrit dans le programme) envoyée dans la conversation, <b>message vidéo</b> de 10 secondes au plus (H.264 du profil de base en macroblocs I_PCM, 8 images par seconde, dans un fichier MP4) et <b>message vidéo rond</b> (240 × 240) comme dans les applications de Telegram ; voyant REC et secondes pendant l'enregistrement. Clavier de la fenêtre de la caméra : P photo, V vidéo, R vidéo ronde, Échap.</li>
	<li><b>Journal du protocole</b> (Options) : étapes de la connexion, transport, mandataire, décalage de l'heure du serveur, erreurs de Telegram.</li>
	<li><b>Limites</b> : pas d'appels vidéo en direct (le protocole VoIP de Telegram demande des codecs et un transport temps réel hors de portée d'une machine 640 × 480 en 16 couleurs) ; la caméra sert aux photos et aux messages vidéo. Pas de « conversations secrètes » (chiffrées de bout en bout), pas d'autocollants animés.</li>
	<li><code>TELEGRAM /TEST [mandataire]</code> écrit sur COM1 les essais du JPEG, du MP4, du calcul SRP et, avec un mandataire, une connexion à un centre de données (clé d'autorisation, help.getNearestDc, auth.sendCode).</li>
</ul>

Essais dans QEMU (carte e1000, caméra USB émulée) : la clé d'autorisation est créée avec un vrai centre de données de Telegram (DC2, par HTTPS à travers un mandataire), l'heure du serveur est lue et la boîte du numéro de téléphone s'ouvre ; un api_id inventé est refusé par Telegram (API_ID_INVALID) ; les photos JPEG et les vidéos MP4 produites par le programme ont été vérifiées par des décodeurs indépendants ; le calcul SRP donne le même résultat qu'une mise en œuvre de référence. La connexion à un compte réel demande l'api_id de l'utilisateur.

<img width="640" height="480" alt="OS2-Zero : dossier Outils réseau avec la Messagerie Telegram et TCP/IP" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TELEGRAM0.png" />
<img width="640" height="480" alt="OS2-Zero : Messagerie Telegram, fenêtre principale" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TELEGRAM1.png" />
<img width="640" height="480" alt="OS2-Zero : Messagerie Telegram, Paramètres de connexion" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TELEGRAM2.png" />
<img width="640" height="480" alt="OS2-Zero : Messagerie Telegram, connexion : numéro de téléphone" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TELEGRAM3.png" />
<img width="640" height="480" alt="OS2-Zero : Messagerie Telegram, journal du protocole" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TELEGRAM4.png" />
<img width="640" height="480" alt="OS2-Zero : Messagerie Telegram, caméra : enregistrement d'un message vidéo rond" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TELEGRAM5.png" />
<img width="640" height="480" alt="OS2-Zero : Messagerie Telegram, Aide : obtenir un api_id" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TELEGRAM6.png" />

## Outils réseau : Client Torrent (APPS/TORRENT.PAS) (nouveau)


Le dossier <b>Outils réseau</b> contient le <b>Client Torrent</b> (TORRENT.EXE, icône de trois pairs bleus reliés en triangle et d'une flèche verte qui descend vers un plateau). C'est un client <b>BitTorrent</b> écrit pour OS2-Zero en un seul fichier source compilé par OS2PC. Il a l'apparence d'OS/2 Warp : menus déroulants à mnémoniques, barre d'outils à icônes dessinées en GPI avec bulles d'aide, liste des torrents à colonnes, volet des détails en onglets, barre d'état et boîtes de dialogue grises. Il n'utilise que les API d'OS/2 : PMWIN, PMGPI, DOSCALLS, TCPIP32 et TLS32.

<ul>
	<li><b>Fichiers .torrent</b> : un fichier ou plusieurs (sous-dossiers, fichiers vides), avec <code>announce-list</code> (niveaux de trackers ; en cas d'échec, tracker suivant et attente croissante).</li>
	<li><b>Liens magnet</b> (Fichier → Ajouter un lien magnet, Ctrl+U) : info hash en hexadécimal ou en base32, <code>dn</code>, <code>tr</code>, <code>x.pe</code>. Les métadonnées arrivent des pairs (BEP 9 et BEP 10, ut_metadata) et le .torrent est enregistré. Le bouton « Coller » lit le presse-papiers en entier, pour les liens de plus de 255 caractères.</li>
	<li><b>Trackers</b> HTTP, HTTPS (par TLS32.DLL) et UDP (BEP 15) ; réponses compactes ou en liste ; événements started, completed et stopped.</li>
	<li><b>Protocole entre pairs</b> (BEP 3) : pièces rares d'abord, puis mode fin de partie avec annulations. Chaque pièce est contrôlée par <b>SHA-1</b> : une pièce fausse est rejetée et le pair fautif est écarté.</li>
	<li><b>Partage</b> : port d'écoute (6881 par défaut), 4 pairs débloqués plus 1 au hasard, arrêt à un ratio de partage, limites de débit en réception et en envoi (Options → Préférences).</li>
	<li><b>Reprise</b> : au démarrage, les données déjà présentes sont vérifiées pièce par pièce et seules les pièces manquantes ou fausses sont téléchargées (Torrent → Vérifier les données).</li>
	<li><b>Création d'un torrent</b> (Fichier → Créer un torrent, Ctrl+N) : un fichier ou un dossier, jusqu'à trois trackers, commentaire, taille des pièces (automatique ou choisie), torrent privé. Avec « Partager aussitôt », le torrent est partagé dès sa création.</li>
	<li><b>Volet des détails</b> (F6), en onglets : Général (hash, dossier, taille, pièces, reçu et envoyé, ratio), Fichiers (taille et avancement de chacun), Pairs (adresse, client, débits), Trackers (état de chaque annonce), Journal.</li>
	<li><b>Menus</b> : Fichier, Torrent (Démarrer, Suspendre, Vérifier les données, Supprimer de la liste, Supprimer avec les fichiers, Copier le lien magnet, Tout démarrer, Tout suspendre, Propriétés), Affichage (volet des détails, barre d'outils, filtres Tous, En cours, Terminés, Actifs), Options, Aide (Sommaire, Touches du clavier, Protocole BitTorrent, À propos). Un menu contextuel s'ouvre au bouton 2 de la souris.</li>
	<li><b>Fonctionnement</b> : le fil de PM ne touche jamais au réseau. Un fil réseau et six fils auxiliaires (connexions, annonces, vérification, création) lui parlent par une file de commandes protégée par un sémaphore : le bureau reste réactif pendant un téléchargement.</li>
	<li><b>Réglages</b> : TORRENT.INI dans C:\TORRENT\ (ou D:\TORRENT\ quand C: n'est pas accessible en écriture) garde la liste des torrents, les options et la position de la fenêtre. Les fichiers reçus vont par défaut dans C:\TORRENTS\ (ou D:\TORRENTS\).</li>
	<li><b>Ligne de commande</b> : <code>TORRENT [fichier.torrent | "magnet:?..."] [/DIR:dossier] [/PORT:n] [/SEED]</code> ; <code>/CREATE:chemin /TRACKER:url /OUT:fichier /COMMENT:texte /PRIVATE /PIECE:Ko</code> crée un torrent ; <code>/TEST</code> écrit la progression sur COM1 (lignes <code>TORRENT PROGRESSION</code>, <code>TORRENT TERMINE</code>, <code>TORRENT ERREUR</code>) et <code>/QUIT</code> ferme le programme une fois le travail fini.</li>
	<li><b>Free Pascal</b> : le même source se compile aussi en programme console Linux (<code>{$IFDEF OS2PC}</code>), avec en plus <code>/RATIO:</code>, <code>/TIMEOUT:</code>, <code>/PEERS:</code>, <code>/DLLIM:</code>, <code>/ULLIM:</code> et <code>/SELFTEST</code> (vecteurs SHA-1, bencode, magnet, adresses).</li>
	<li><b>Limites</b> : pas de DHT, de PEX, de chiffrement MSE, d'IPv6 ni de BitTorrent v2 ; 2 Go par torrent, 16 torrents et 40 connexions au plus.</li>
</ul>

<b>Essais.</b> Dans QEMU (carte e1000), le CD en direct a téléchargé un torrent de deux fichiers (2,8 Mo, 46 pièces) depuis aria2 1.37 sur l'hôte, annoncé par un tracker HTTP. Toutes les pièces ont été contrôlées par SHA-1, l'état est passé à « Partage » et COM1 a reçu <code>TORRENT TERMINE</code>. Le même dossier a ensuite été transformé en nouveau torrent par Fichier → Créer un torrent (92 pièces de 32 Ko), puis partagé. Sous Linux, la version Free Pascal a aussi été essayée : trackers HTTP et UDP, plusieurs fichiers, reprise après un octet corrompu, liens magnet en hexadécimal et en base32, création puis partage vers aria2, pair qui envoie des données fausses, envoi limité à 500 Ko/s vers Transmission 4.0.5. HTTPS n'existe que sous OS/2 et n'a pas encore été essayé contre un vrai tracker.

<img width="640" height="480" alt="OS2-Zero : dossier Outils réseau avec le Client Torrent" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TORRENT_DOSSIER.png" />
<img width="640" height="480" alt="OS2-Zero : Client Torrent, téléchargement terminé et partagé (onglet Général)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TORRENT.png" />
<img width="640" height="480" alt="OS2-Zero : Client Torrent, onglet Journal (tracker et pair aria2)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TORRENT_JOURNAL.png" />
<img width="640" height="480" alt="OS2-Zero : Client Torrent, boîte Créer un torrent" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TORRENT_CREER.png" />
<img width="640" height="480" alt="OS2-Zero : Client Torrent, torrent créé et partagé" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TORRENT_CREE.png" />

## Outils réseau : Client SourceForge (APPS/SFCLIENT.PAS) (nouveau)


Le dossier <b>Outils réseau</b> contient le <b>Client SourceForge</b> (SFCLIENT.EXE, source [APPS/SFCLIENT.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/SFCLIENT.PAS), icône d'un dépôt de trois disques et d'une enclume de forge) : il gère, dans le style d'un client SVN, les projets Subversion hébergés par SourceForge (<code>https://svn.code.sf.net/p/NOM/code</code>, ou <code>svn://…</code> en lecture seule), avec les menus et l'apparence d'OS/2 (Fichier, Projet, Dépôt, Copie de travail, Affichage, Aide ; barre d'outils, arbre des projets, carnet à six onglets : Dépôt, Copie, Historique, Différences, Projet, Journal). Le programme est écrit en un seul fichier source compilé par OS2PC (plus de 755 000 octets : compressé par MKZEXE) ; son moteur Subversion est celui de la commande <a href="Commandes">SVN</a>, ce qui permet d'utiliser une même copie de travail avec la commande <code>svn</code> et avec le Client SourceForge.

<ul>
	<li><b>Projets</b> : un arbre à gauche (projets et dossiers de leur dépôt) ; Ajouter un projet d'après son nom court (<code>sourceforge.net/p/NOM</code>), Modifier, Retirer, Créer la structure trunk/branches/tags, Importer un dossier. TortoiseSVN et Code::Blocks sont proposés au premier démarrage.</li>
	<li><b>Dépôt</b> : contenu d'un dossier (révision, auteur, taille, date), révision affichée, afficher un fichier, annoter (blame), historique, informations, propriétés, exporter, nouveau dossier, branche ou étiquette, renommer ou déplacer, supprimer.</li>
	<li><b>Copie de travail</b> : extraire (checkout), mettre à jour (aussi à une révision donnée), état avec les lettres de Subversion (M, A, D, ?, !, C) et des <b>cases à cocher</b> pour la validation (les fichiers <code>?</code> cochés sont ajoutés, les <code>!</code> supprimés), différences <b>en couleurs</b>, valider (commit), ajouter, supprimer, renommer, annuler, résoudre, propriétés (afficher, définir, supprimer), changer de branche (switch), nettoyer, informations, modifier un fichier avec le bloc-notes.</li>
	<li><b>Historique</b> : révisions (auteur, date, message), puis le détail et les chemins changés de celle qui est choisie.</li>
	<li><b>Projet</b> : les informations publiques de l'API REST de SourceForge (résumé, adresse, date de création, développeurs, langages, licence, outils, description, nombre de révisions) et les derniers fichiers publiés (section Files), rangés par dossier.</li>
	<li><b>Journal</b> : chaque commande et son résultat ; le mot de passe y paraît sous la forme <code>********</code>.</li>
	<li>Les opérations réseau se font dans un fil de travail : la barre d'état suit la progression et <b>Arrêter</b> (Échap) les interrompt sans bloquer le bureau.</li>
	<li><b>Compte</b> : la lecture est anonyme ; quand le serveur demande un compte, la boîte <i>Compte SourceForge</i> s'ouvre et l'opération reprend. Le mot de passe reste en mémoire seulement : il n'est jamais enregistré, ni écrit dans le journal, ni gardé dans un cache d'authentification.</li>
	<li><b>Options</b> : le serveur (<code>svn.code.sf.net</code>), le protocole (https, http ou svn), l'adresse de l'API et un mandataire HTTP peuvent être changés, par exemple pour un serveur Subversion d'essai organisé de la même façon (<code>/p/NOM/code</code>). Les réglages sont dans <code>C:\SFORGE\SFCLIENT.INI</code> (<code>D:\SFORGE</code> si C: n'est pas inscriptible) ; les copies de travail se placent par défaut sous <code>C:\SFORGE\NOM</code>.</li>
</ul>

Essais dans QEMU avec des serveurs svnserve et Apache (mod_dav_svn) organisés comme ceux de SourceForge : lecture du dépôt, historique, différences, extraction, état, validation (refus en anonyme, boîte Compte, puis révision validée), branche, nouveau dossier, renommer, importer, supprimer, mise à jour, annuler, propriétés, changer de branche, exporter, Arrêter sur un serveur qui ne répond pas. Le programme <b>n'a pas encore été essayé avec SourceForge lui-même</b> (ni Subversion ni l'API REST), ni avec un mandataire HTTP. Les messages d'erreur du moteur Subversion sont parfois en anglais, comme ceux de la commande SVN.

<img width="640" height="480" alt="OS2-Zero : Client SourceForge, l'objet Client SourceForge dans le dossier Outils réseau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_DOSSIER.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, contenu du dépôt" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_DEPOT.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, état de la copie de travail et cases à cocher" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_COPIE.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, historique et chemins changés" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_HISTORIQUE.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, différences en couleurs" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_DIFF.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, extraire (checkout)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_EXTRAIRE.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, validation (commit)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_VALIDER.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, boîte Compte SourceForge" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_COMPTE.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, journal (mot de passe masqué)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_JOURNAL_MDP.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, informations publiques du projet (API REST)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_PROJET.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, nouveau projet SourceForge" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_NOUVEAU_PROJET.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, options (serveur, protocole, API, mandataire)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_OPTIONS.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, menu Fichier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_MENU_FICHIER.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, menu Projet" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_MENU_PROJET.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, menu Dépôt" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_MENU_DEPOT.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, menu Copie de travail" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_MENU_COPIE.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, menu Aide" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_MENU_AIDE.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, aide" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_AIDE.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_A_PROPOS.png" />
<img width="640" height="480" alt="OS2-Zero : Client SourceForge, svn.code.sf.net inaccessible (QEMU sans réseau)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SFCLIENT_ERREUR.png" />

## Outils réseau : Bluetooth (APPS/BLUETOOT.PAS) (nouveau)


Le dossier <b>Outils réseau</b> contient l'application <b>Bluetooth</b> (BLUETOOT.EXE, source [APPS/BLUETOOT.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/BLUETOOT.PAS), icône de la rune Bluetooth blanche dans une capsule bleue, avec des ondes radio) : elle <b>détecte les périphériques Bluetooth</b> à portée, classiques (BR/EDR : téléphones, casques, claviers, ordinateurs...) et basse consommation (LE : montres, capteurs, balises...), montre leur nom, leur adresse, leur genre et la <b>force de leur signal</b>, en liste et en graphique. Elle a les menus et l'apparence d'OS/2 Warp 3 (Fichier, Recherche, Affichage, Aide, avec mnémoniques ; fenêtre grise de 640 × 480 en 16 couleurs) et est écrite en un seul fichier source compilé par OS2PC.

<ul>
	<li><b>Matériel</b> : un adaptateur Bluetooth <b>USB</b> (classe E0h, sous-classe 01h, protocole 01h : « HCI sur USB », comme presque toutes les clés Bluetooth), ou la partie Bluetooth d'une carte <b>PCI/PCIe ou M.2</b> combinée Wi-Fi + Bluetooth (Intel, Realtek, MediaTek, Qualcomm...) : sur ces cartes, le Bluetooth est un appareil USB branché sur un port USB interne de la carte mère ; l'application le trouve donc comme une clé. Quelques adaptateurs Broadcom (0A5Ch) et Apple (05ACh) annoncés en classe FFh/01h/01h sont aussi reconnus. La page Adaptateur liste en plus les contrôleurs PCI de la classe 0Dh (sans fil) et réseau 02h/80h, pour savoir ce que la machine contient.</li>
	<li><b>Pile USB</b> : celle de GAMEPAD.DLL (voir <a href="Matériel-et-multimédia#manettes-de-jeu-usb--gamepaddll-manette-de-jeu-et-casse-brique">Manettes de jeu USB</a>), scrutée, sur les contrôleurs UHCI, OHCI, EHCI et xHCI, ports racine seulement. Les commandes HCI partent par le point de contrôle (requête de classe 20h/00h), les événements arrivent par le point d'interruption, que GAMEPAD.DLL lit maintenant pour tout programme (<code>UsbIntOpen</code>, <code>UsbIntRead</code>, <code>UsbIntClose</code>) ; l'application recolle les événements découpés en paquets de 16 ou 64 octets.</li>
	<li><b>Commandes HCI</b> : à l'ouverture HCI_Reset, Read_Local_Version_Information, Read_BD_ADDR, Read_Local_Name, Set_Event_Mask, Read_Local_Supported_Features, puis Write_Inquiry_Mode (2 : résultats étendus avec RSSI et EIR, ou 1 : avec RSSI selon ce que la puce sait faire). La <b>recherche</b> lance l'interrogation classique (Inquiry, 10,24 s, code d'accès général 9E8B33h), en même temps le <b>balayage LE</b> actif (LE_Set_Scan_Parameters, LE_Set_Scan_Enable, relancé toutes les 2 s pour mettre à jour le signal), puis demande le nom des appareils classiques qui ne l'ont pas donné (Remote_Name_Request, le plus fort d'abord). En recherche continue, l'interrogation recommence sans fin ; Arrêter envoie Inquiry_Cancel et coupe le balayage LE. Une seule commande est en cours à la fois (attente de Command Complete ou Command Status, 3 s au plus).</li>
	<li><b>Liste des périphériques</b> : nom (UTF-8 converti en page de code 850), adresse BD_ADDR, type (BR, LE ou BR+LE), genre (d'après la classe de périphérique 24 bits, l'apparence LE ou les données du fabricant), signal en dBm avec des barres de couleur ; tri par ordre de découverte, par signal ou par nom ; un clic choisit l'appareil dont la courbe est épaissie, Entrée ou un double-clic ouvre ses <b>Détails</b> : classe décodée (classe majeure et mineure, services annoncés), apparence LE, fabricant (identifiants de la Bluetooth SIG), puissance d'émission et affaiblissement, signal minimum, maximum et moyen, nombre de réceptions, dernier type de publicité, indicateurs LE et les données EIR ou de publicité en hexadécimal.</li>
	<li><b>Graphique de la force du signal</b> : une courbe par appareil (moyenne de chaque seconde, de -30 à -100 dBm), sur 60 s ou 5 min (menu Affichage), dessinée dans une image en mémoire recopiée par <code>GpiDrawBits</code>, avec la légende de l'appareil choisi.</li>
	<li><b>Adaptateur</b> : panneau à droite du graphique et page complète (périphérique USB, contrôleur et port, état, nom local, adresse, versions HCI et LMP, fabricant de la puce, fonctions LMP, BR/EDR, RSSI, EIR, LE), contrôleurs USB et périphériques USB vus par GAMEPAD.DLL, contrôleurs PCI sans fil, et le <b>journal HCI</b> (chaque commande, son résultat et les événements notables).</li>
	<li><b>Fichier → Enregistrer la liste</b> écrit <code>C:\BLUETOOT.TXT</code> (liste, détails de chaque appareil, adaptateur, contrôleurs) ; <b>Aide</b> : Utilisation (F1), Classes de périphériques, À propos.</li>
	<li><b>Sans adaptateur</b>, l'application le dit clairement (« Aucun adaptateur Bluetooth trouvé ») et montre les contrôleurs et périphériques USB qu'elle voit, pour aider à comprendre ; Recherche → Relire les adaptateurs refait l'inventaire après le branchement d'une clé.</li>
	<li><b>Mode démonstration</b> (Recherche → Mode démonstration, ou <code>BLUETOOT /DEMO</code>) : sept appareils <b>simulés</b>, tous suffixés « (démo) », pour voir la liste et le graphique sans matériel ; le titre de la fenêtre devient « Bluetooth - Démonstration (données simulées) », la barre d'état et le panneau de l'adaptateur l'indiquent en couleur. Aucune donnée simulée n'est présentée comme réelle.</li>
	<li>Le travail se fait à la minuterie (25 ms pour les événements HCI, 1 s pour le graphique) : jamais de longue boucle, le bureau reste libre pendant la recherche.</li>
	<li><b>Essai automatique</b> : <code>BLUETOOT /TEST</code> écrit sur COM1 (<code>/CON</code> : sur la sortie standard) l'état de GAMEPAD.DLL, l'adaptateur, une recherche de 12 s, les appareils trouvés, leurs détails et le journal HCI ; <code>BLUETOOT /TEST /DEMO</code> fait de même en démonstration.</li>
	<li><b>Limites</b> : comme pour la Manette de jeu, une fois les contrôleurs USB pris par GAMEPAD.DLL, le clavier et la souris USB émulés par le BIOS ne répondent plus (le clavier et la souris PS/2 restent) ; les concentrateurs USB ne sont pas gérés ; l'application détecte les appareils, elle ne s'y connecte pas (pas d'appairage, pas de L2CAP). Les adaptateurs qui demandent un micrologiciel chargé par le système (Intel récents, Realtek, MediaTek) peuvent répondre de façon limitée ou pas du tout tant qu'il n'est pas chargé : la page Adaptateur le signale.</li>
</ul>

<b>Essais</b> : QEMU n'a pas d'adaptateur Bluetooth. L'application a été essayée dans QEMU sans adaptateur (message et liste des contrôleurs USB, recherche qui ne gèle pas le bureau), en mode démonstration, et avec un <b>adaptateur HCI émulé</b> : un petit programme d'essai sur l'hôte (hors du dépôt) se présente à QEMU par <code>usb-redir</code> comme une clé Bluetooth (classe E0h/01h/01h, VID:PID 1209:0001, « Adaptateur émulé ») et répond aux commandes HCI avec des appareils fictifs nommés « ... d'essai ». Le chemin complet (énumération par GAMEPAD.DLL, commandes, événements, Inquiry avec RSSI et EIR, Remote_Name_Request, balayage LE) a ainsi été vérifié sur les contrôleurs OHCI, UHCI et xHCI de QEMU. Il n'a pas encore été essayé avec un vrai adaptateur Bluetooth. Les captures ci-dessous montrant des appareils viennent de cet adaptateur émulé ou du mode démonstration, comme leur légende l'indique.

L'objet Bluetooth dans le dossier Outils réseau :

<img width="640" height="480" alt="OS2-Zero : Bluetooth, l'objet Bluetooth dans le dossier Outils réseau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BLUETOOTH_DOSSIER.png" />

Recherche en cours avec l'<b>adaptateur HCI émulé</b> (appareils fictifs « d'essai » ; données d'essai, pas de vrais appareils) : liste et graphique de la force du signal, téléphone choisi :

<img width="640" height="480" alt="OS2-Zero : Bluetooth, recherche avec l'adaptateur HCI émulé (appareils d'essai)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BLUETOOTH.png" />

Détails d'un appareil (adaptateur HCI émulé, appareil d'essai) :

<img width="640" height="480" alt="OS2-Zero : Bluetooth, détails d'un appareil (adaptateur HCI émulé)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BLUETOOTH_DETAILS.png" />

Page Adaptateur (adaptateur HCI émulé) :

<img width="640" height="480" alt="OS2-Zero : Bluetooth, page Adaptateur (adaptateur HCI émulé)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BLUETOOTH_ADAPTATEUR.png" />

Menu Recherche :

<img width="640" height="480" alt="OS2-Zero : Bluetooth, menu Recherche" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BLUETOOTH_MENU.png" />

<b>Mode démonstration</b> : données <b>simulées</b> (le titre, la barre d'état et le panneau de l'adaptateur l'indiquent) :

<img width="640" height="480" alt="OS2-Zero : Bluetooth, mode démonstration (données simulées)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BLUETOOTH_DEMO.png" />

Sans adaptateur Bluetooth (QEMU avec un contrôleur xHCI et une tablette USB) :

<img width="640" height="480" alt="OS2-Zero : Bluetooth, aucun adaptateur Bluetooth trouvé" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BLUETOOTH_AUCUN.png" />

Aide → Utilisation et Aide → À propos :

<img width="640" height="480" alt="OS2-Zero : Bluetooth, aide (Utilisation)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BLUETOOTH_AIDE.png" />
<img width="640" height="480" alt="OS2-Zero : Bluetooth, À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BLUETOOTH_A_PROPOS.png" />

## Outils réseau : WiFi (APPS/WIFI.PAS) (nouveau)


Le dossier <b>Outils réseau</b> contient l'application <b>WiFi</b> (WIFI.EXE, source [APPS/WIFI.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/WIFI.PAS), icône du symbole WiFi : un point et trois arcs bleus en éventail). Elle a les menus et l'apparence d'OS/2 Warp 3 (Fichier, Réseaux, Affichage, Options, Aide, avec mnémoniques ; fenêtre grise de 640 × 480 en 16 couleurs ; onglets de carnet ; boîte de connexion grise) et est écrite en un seul fichier source compilé par OS2PC.

<b>OS2-Zero n'a pas encore de pilote WiFi (802.11)</b> : le réseau passe par TCPIP32.DLL et les pilotes filaires (E1000, PCNET, ENA, XENNET). L'application le dit clairement et ne montre jamais de réseau sans fil inventé en dehors du <b>mode démonstration</b>. Ce qu'elle fait réellement :

<ul>
	<li><b>Détection des adaptateurs WiFi</b> : le bus PCI est lu (espace de configuration par CF8h/CFCh, rien n'est écrit) ; sont retenues les cartes de la classe 02h/80h (« autre réseau », où se rangent presque toutes les cartes WiFi), de la classe 0Dh (sans fil) et toute puce d'une <b>table de 176 identifiants</b> : Intel (PRO/Wireless, Centrino, 7260 à AX211 et BE200), Atheros et Qualcomm (ath5k, ath9k, ath10k, ath11k, ath12k), Broadcom (b43, brcmsmac, brcmfmac, wl), Realtek (rtl818x, rtlwifi, rtw88, rtw89), MediaTek (mt76), Ralink (rt2x00), Marvell et Intersil. Les <b>clés USB</b> sont reconnues par leur VID:PID (table de 88 modèles : Realtek RTL8187/8188/8192/8811/8812/8821/8822, Atheros AR9271, Ralink et MediaTek RT2870/RT3070/RT5370/MT7601U/MT7610U/MT7612U, Broadcom, Marvell, et des clés TP-Link, Netgear, ASUS, Edimax, D-Link) ; la partie Bluetooth USB d'une carte Intel combinée (8087h) est signalée comme indice, ainsi qu'une clé Realtek encore en mode disque (0BDA:1A2B).</li>
	<li>Pour chaque adaptateur : <b>nom de la puce</b>, bus et emplacement, identifiants, classe PCI, norme (802.11b/g à 802.11be, Wi-Fi 4 à 7), pilote de référence (celui de Linux, pour situer la puce) et le <b>micrologiciel exigé</b> (ex. <code>iwlwifi-cc-a0-*.ucode</code> pour l'AX200, <code>ath9k_htc/htc_9271-1.4.0.fw</code> pour l'AR9271), avec l'état « aucun pilote dans OS2-Zero ». Sans adaptateur, un message clair dit ce qui a été vu sur le bus PCI (cartes réseau et contrôleurs USB, lus sans y toucher) et sur l'USB.</li>
	<li><b>Recherche USB sur demande seulement</b> (Options → Chercher les clés USB WiFi, après une confirmation, ou <code>WIFI /USB</code>) : la pile USB de GAMEPAD.DLL prend alors les contrôleurs USB au BIOS, et un clavier ou une souris USB que le BIOS émulait en PS/2 peut cesser de répondre jusqu'au redémarrage. C'est pourquoi WiFi ne l'ouvre jamais d'elle-même ; les contrôleurs USB présents sont déjà listés à partir du bus PCI.</li>
	<li><b>Connexion actuelle</b> (onglet Connexion, et cadre en bas de l'onglet Réseaux) : l'état réel de l'interface lan0 lu par <code>TCPIPINFO</code> de TCPIP32.DLL : carte et pilote, adresse MAC, lien, adresse IP, masque, passerelle, DNS, DHCP (serveur, bail) ou adresse fixe, trames et octets reçus et envoyés. Comme TCPIPINFO peut attendre une configuration DHCP en cours, elle est appelée par un <b>fil de travail</b> (DosCreateThread) toutes les 2 s, jamais par le fil de la fenêtre.</li>
</ul>

<b>Mode démonstration</b> (Réseaux → Mode démonstration, F9, <code>WIFI /DEMO</code>, ou « Oui » à la proposition qui s'ouvre au démarrage quand il n'y a pas de pilote ; Options → Proposer la démonstration au démarrage la désactive) : douze réseaux <b>simulés</b> et fictifs (BSSID administrés localement, 02:5A:...), dont un masqué, un WEP, deux ouverts, un WPA3, un WPA2/WPA3 et un WPA2-Entreprise. Le titre devient « WiFi - Démonstration (données simulées) », la barre d'état porte une bande jaune « DÉMONSTRATION : données simulées » et chaque panneau le rappelle. Les signaux varient chaque seconde, un réseau (partage de connexion d'un téléphone) disparaît et revient.

<ul>
	<li><b>Réseaux</b> : liste avec SSID, BSSID, canal, bande 2,4/5 GHz, sécurité (Ouvert et WEP en rouge), signal en dBm et en barres de couleur ; un carré de couleur relie chaque ligne à sa courbe. Un clic sur un titre de colonne <b>trie</b> par cette colonne, un second clic inverse l'ordre (aussi par Affichage → Trier par) ; Options → Bande 2,4 GHz, Bande 5 GHz, Réseaux masqués filtrent la liste.</li>
	<li><b>Signal</b> : force du signal dans le temps (-100 à -30 dBm, 60 s ou 5 min), une courbe par réseau, en couleur, avec la légende ; la courbe du réseau choisi est épaisse.</li>
	<li><b>Canaux</b> : occupation des canaux 2,4 GHz (en MHz réels : chaque réseau est un trapèze de 20 ou 40 MHz, canaux 1 à 14) et 5 GHz (canaux 36 à 165 de 20 MHz côte à côte, blocs de 40 et 80 MHz, zone DFS des radars marquée) ; le <b>canal conseillé</b> est le moins encombré (1, 6 ou 11 en 2,4 GHz ; hors DFS d'abord en 5 GHz).</li>
	<li><b>Détails</b> : fréquence, largeur, canal secondaire, DFS, norme, débit maximal, sécurité et chiffrement (avec un avertissement pour Ouvert et WEP), signal actuel, minimum, maximum et moyen, qualité, rapport signal/bruit, voisins de canal, profil enregistré.</li>
	<li><b>Se connecter</b> (bouton, Entrée ou double-clic) : boîte de dialogue à l'OS/2 (réseau, sécurité, signal, <b>clé de sécurité masquée par des astérisques</b>, case « Mémoriser ce réseau (profil sans mot de passe) », boutons Se connecter, Annuler, Aide) ; la clé est vérifiée (WEP : 5 ou 13 caractères, ou 10 ou 26 chiffres hexadécimaux ; WPA2/WPA3 : 8 à 63 caractères) puis la connexion est <b>simulée</b> (association, échange en 4 temps WPA2 ou SAE WPA3, adresse DHCP simulée 192.168.1.x), sans émettre aucune trame, avec son journal dans l'onglet Connexion. La clé n'est jamais copiée dans une chaîne : seule sa longueur est gardée, le tampon et le champ sont effacés aussitôt ; elle n'est écrite ni dans un fichier, ni dans le journal, ni sur COM1. WPA2-Entreprise (802.1X) et les réseaux masqués ne sont pas simulés (message).</li>
	<li><b>Profils</b> : <code>C:\WIFI.INI</code> garde les réseaux mémorisés (SSID, sécurité, bande, nombre de connexions, dernière connexion, démonstration) et les options, <b>jamais de mot de passe</b> : il est redemandé à chaque connexion. Réseaux → Profils enregistrés les montre, Réseaux → Oublier ce réseau retire celui du réseau choisi.</li>
</ul>

<b>Fichier → Enregistrer la liste</b> écrit <code>C:\WIFI.TXT</code> (réseaux, détails, connexion, adaptateurs) ; Fichier → Quitter (F3). <b>Aide</b> : Index (F1), Sécurité WiFi, Canaux WiFi, À propos. Le dessin se fait dans une image en mémoire recopiée par <code>GpiDrawBits</code> (seule la partie changée), à la minuterie de 250 ms ; les minuteries sont arrêtées tant qu'une boîte est ouverte.

<b>Essai automatique</b> : <code>WIFI /TEST</code> écrit sur COM1 (<code>/CON</code> : sur la sortie standard) le bus PCI, les adaptateurs, l'état de TCPIP32, la vérification des tables (identifiants bien formés, aucun doublon) et l'identification de quelques puces de la table ; <code>/USB</code> y ajoute la recherche USB ; <code>WIFI /TEST /DEMO</code> ajoute 30 s de démonstration (liste, encombrement des canaux, conseil, tri) et une connexion simulée dont le profil, écrit dans <code>C:\WIFITEST.INI</code>, est relu pour vérifier qu'aucun mot de passe n'y figure.

<b>Essais</b> : dans QEMU (carte e1000, pas d'adaptateur WiFi : QEMU n'en émule aucun et aucun de ses périphériques PCI ou USB ne permet de choisir l'identifiant d'une puce WiFi). Vérifiés : <code>WIFI /TEST /DEMO</code> (6 fonctions PCI lues, l'e1000 reconnue comme carte filaire et non comme WiFi, tables sans erreur, état TCPIP32 réel : 10.0.2.15, masque, passerelle, DNS, DHCP ; connexion simulée et profil relu sans mot de passe) ; l'interface sans pilote (proposition de démonstration, onglets Connexion et Adaptateurs) ; la recherche USB avec <code>-usb -device usb-net</code> (contrôleur UHCI et périphérique 0525:A4A2 vus par GAMEPAD.DLL) ; le mode démonstration (tri, filtres, graphiques, boîte Se connecter avec clé masquée, refus d'une clé WEP de 7 caractères, connexion simulée, profils, Enregistrer la liste). La <b>reconnaissance d'une vraie puce WiFi</b> n'a été essayée que sur la table elle-même (identification de 8086:2723, 168C:003E, 10EC:C822, 14C3:7961, 14E4:43A0 et des clés 0CF3:9271, 0BDA:8179, 148F:7601, 0BDA:1A2B dans <code>/TEST</code>), <b>pas avec un vrai adaptateur</b>.

L'objet WiFi dans le dossier Outils réseau (après Bluetooth) :

<img width="640" height="480" alt="OS2-Zero : WiFi, l'objet WiFi dans le dossier Outils réseau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WIFI_DOSSIER.png" />

Sans pilote WiFi (état réel dans QEMU : aucun adaptateur WiFi, connexion filaire par l'e1000) :

<img width="640" height="480" alt="OS2-Zero : WiFi, sans pilote WiFi (aucun adaptateur, connexion filaire)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WIFI.png" />

Au démarrage, sans pilote, WiFi le dit et propose la démonstration :

<img width="640" height="480" alt="OS2-Zero : WiFi, proposition du mode démonstration" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WIFI_PROPOSE.png" />

<b>Mode démonstration</b> (données <b>simulées</b>, comme le titre et la barre d'état l'indiquent) : liste des réseaux, connecté (simulé) à Maison-5G :

<img width="640" height="480" alt="OS2-Zero : WiFi, mode démonstration (réseaux simulés)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WIFI_DEMO.png" />

Force du signal dans le temps (démonstration, données simulées), réseau choisi en trait épais :

<img width="640" height="480" alt="OS2-Zero : WiFi, force du signal (démonstration, données simulées)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WIFI_SIGNAL.png" />

Occupation des canaux 2,4 et 5 GHz et canal conseillé (démonstration, données simulées) :

<img width="640" height="480" alt="OS2-Zero : WiFi, occupation des canaux (démonstration, données simulées)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WIFI_CANAUX.png" />

Détails d'un réseau (démonstration, réseau simulé) :

<img width="640" height="480" alt="OS2-Zero : WiFi, détails d'un réseau (démonstration)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WIFI_DETAILS.png" />

Boîte Se connecter : la clé de sécurité est masquée et ne sera pas enregistrée (démonstration) :

<img width="640" height="480" alt="OS2-Zero : WiFi, boîte Se connecter (démonstration)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WIFI_CONNEXION.png" />

Onglet Connexion : connexion filaire réelle (TCPIP32) puis connexion WiFi simulée et son journal (démonstration) :

<img width="640" height="480" alt="OS2-Zero : WiFi, connexion actuelle et journal de la connexion simulée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WIFI_JOURNAL.png" />

Onglet Adaptateurs après la recherche USB (QEMU avec <code>-usb -device usb-net</code> : contrôleur UHCI et périphérique USB réels, aucune clé WiFi) :

<img width="640" height="480" alt="OS2-Zero : WiFi, onglet Adaptateurs après la recherche USB" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WIFI_ADAPTATEURS.png" />

Confirmation avant la recherche USB :

<img width="640" height="480" alt="OS2-Zero : WiFi, confirmation de la recherche USB" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WIFI_USB.png" />

Menu Affichage :

<img width="640" height="480" alt="OS2-Zero : WiFi, menu Affichage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WIFI_MENU.png" />

Profils enregistrés (sans mot de passe) et Aide → À propos :

<img width="640" height="480" alt="OS2-Zero : WiFi, profils enregistrés (démonstration)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WIFI_PROFILS.png" />
<img width="640" height="480" alt="OS2-Zero : WiFi, À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WIFI_A_PROPOS.png" />

## Outils réseau : CMS Administration (APPS/CMSADMIN.PAS) (nouveau)


<b>CMS Administration</b> (icône d'une page Web et d'un crayon, après UniPascal Administration) installe et gère le <b>CMS d'OS2-Zero</b>, un site de publication (blogue, pages, commentaires, thèmes, extensions) qui fonctionne à la manière de WordPress, écrit en pages PSP pour le Serveur Web avec ses règles dans des unités Pascal et ses données dans une base Btrieve, installé dans <code>\SERVER\CMS</code>. Menus d'OS/2 <i>Fichier</i>, <i>Serveur</i>, <i>Base</i> et <i>Aide</i> : <i>Tout installer</i> (port, titre du site, administrateur avec mot de passe masqué), mise à jour, désinstallation (en gardant ou non la base), démarrage et arrêt du Serveur Web, ouverture du site et de l'administration dans le Navigateur Web, sauvegarde et restauration de la base, chiffres du contenu, journaux, SQL Developer, aide et diagramme de l'architecture. Description complète, essais et captures : [Serveurs → CMS d'OS2-Zero](Serveurs#cms-dos2-zero--blogue-et-site-web-en-pascal-server-pages-cms-appscmsadminpas).

<img width="640" height="480" alt="OS2-Zero : CMS Administration après l'installation" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMS_ADMIN.png" />
<img width="640" height="480" alt="OS2-Zero : tableau de bord de l'administration du CMS dans le Navigateur Web" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMS_TABLEAU.png" />

## Outils réseau : JURON Administration (APPS/JURADMIN.PAS) (nouveau)


<b>JURON Administration</b> (icône d'un tableau blanc à trois colonnes de cartes, après CMS Administration) installe et gère <b>JURON</b>, la gestion de projets agile d'OS2-Zero, dans l'esprit de Jira : projets, <b>backlog</b>, <b>sprints</b>, tableau Scrum ou Kanban, <b>tâches</b> et <b>sous-tâches</b>, récits, anomalies, épopées, commentaires, rapports (avancement du sprint, vélocité), <b>plusieurs utilisateurs</b> et rôles (administrateur, chef de projet, membre, lecteur). JURON est écrit en pages PSP pour le Serveur Web avec ses règles dans des unités Pascal (<code>\SERVER\JURON\UNIT</code>) et ses données dans une base Btrieve, installé dans <code>\SERVER\JURON</code> sur le port 8082. Menus d'OS/2 <i>Fichier</i>, <i>Serveur</i>, <i>Base</i> et <i>Aide</i> : <i>Tout installer</i> (port, nom de l'instance, administrateur avec mot de passe masqué, projet de démonstration), mise à jour, désinstallation (en gardant ou non la base), démarrage et arrêt du Serveur Web, ouverture de JURON dans le Navigateur Web, sauvegarde et restauration de la base, chiffres, journaux, SQL Developer, aide et diagramme de l'architecture. Description complète, essais et captures : [Serveurs → JURON](Serveurs#juron--gestion-de-projets-agile-en-pascal-server-pages-juron-appsjuradminpas).

<img width="640" height="480" alt="OS2-Zero : JURON Administration après l'installation" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/JURON_ADMIN.png" />
<img width="640" height="480" alt="OS2-Zero : JURON, tableau du sprint actif dans le Navigateur Web" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/JURON_BOARD.png" />

## Outils réseau : Serveur Git (APPS/GITSRV.PAS) (nouveau)


<b>Serveur Git</b> (icône d'une tour de serveur et d'un graphe de commits, après ZeroSMB) héberge des dépôts Git sur OS2-Zero : depuis un autre ordinateur, <code>git clone http://adresse:8080/nom.git</code> ou <code>git clone git://adresse/nom.git</code>, puis <code>git fetch</code>, <code>git pull</code> et <code>git push</code> (l'envoi demande un compte du serveur). Menus d'OS/2 <i>Fichier</i> (Nouveau dépôt, Gérer les dépôts, Informations de connexion), <i>Serveur</i> (Démarrer, Arrêter, Paramètres), <i>Utilisateurs</i>, <i>Options</i> (Démarrer avec OS/2, Lecture anonyme, Envoi anonyme par git://, Afficher le journal) et <i>Aide</i> (Utilisation, Protocole Git, Architecture). Le serveur n'existe que pendant que le programme est chargé ; Options → Démarrer avec OS/2 ajoute la ligne <code>RUN=C:\GITSRV.EXE /START /MIN</code> à CONFIG.SYS. Description complète, essais et captures : [Serveurs → Serveur Git](Serveurs#outils-réseau--serveur-git-appsgitsrvpas).

<img width="640" height="480" alt="OS2-Zero : Serveur Git en marche" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GITSRV.png" />

<b>Nouveau (demande 299)</b> : <code>GITSRV /STATUS</code> dit en texte, sans ouvrir de fenêtre, si un Serveur Git tourne et s'il répond (sondes git:// et HTTP, depuis quand, connexion en cours, compteurs, dépôts servis, comptes), avec le code de sortie 0 (en service), 1 (en cours sans service) ou 2 (pas en cours) ; <code>GITSRV /STOP</code> l'arrête. Détails : [Serveurs → GITSRV /STATUS](Serveurs#nouveau-demande-299--gitsrv-status-et-gitsrv-stop).

## Outils réseau : Zero TeleMate (TM.PAS) (nouveau)


<b>Zero TeleMate</b> (TM.EXE, demande 214, icône d'un modem beige relié à un petit terminal au texte vert, après WiFi) est un logiciel de communication par <b>modem</b> et par <b>Telnet</b> en mode texte, dans l'esprit de TeleMate 4.21, le meilleur programme de l'époque pour les babillards (BBS). Il part de l'ébauche <code>TM.PAS</code> du dépôt Corail de l'auteur (menus Fenêtre, Dialogue, Terminal, Édition, Vue, Arrière, Macro, Options en français et en anglais, fichier <code>TM.CFG</code> par sections, option <code>/ASCII128</code>) et fait tout ce que ces menus annoncent ; seules les fonctions de TeleMate sont reproduites : les textes, les écrans et les fichiers d'origine ne sont pas repris. Tout le programme tient dans <a href="https://github.com/gladir/OS2-0/blob/main/TM.PAS">TM.PAS</a> (racine du dépôt, compilé par OS2PC avec les autres programmes de la racine). Il tourne en plein écran ou dans une fenêtre OS/2 (80 × 25 ou plus), au clavier et à la souris ; c'est aussi la commande <code>TM</code> de CMD.EXE.

<ul>
	<li><b>Dialogue</b> (Alt+D) : répertoire de numérotation <code>TM.FON</code> (200 entrées : nom, numéro, mot de passe, script, journal, mémo, dernier appel, vitesse, parité, bits, port, préfixe, suffixe, émulation, protocole, total des appels) ; Espace choisit les entrées de la liste d'appel, Entrée la compose, Ins compose l'entrée tout de suite, première lettre = recherche, Gauche/Droite = autres colonnes, F2 à F10 (sauver, charger, chercher, suivant, modifier, aller à, composition manuelle, réviser le script, ajouter) ; pendant la composition : essai, temps écoulé et maximal (+ et -), dernier résultat, Espace = entrée suivante, Entrée = arrêt sans raccrocher (appel vocal), Échap = annuler, rappel automatique. Modem Hayes : préfixes ATDT/ATDP, CONNECT (vitesse lue), NO CARRIER, BUSY, VOICE, NO DIAL TONE, NO ANSWER, ERROR ; un numéro <code>TELNET:hôte:port</code> ou <code>TCP:hôte:port</code> joint un BBS par Internet (TCPIP32.DLL, négociation Telnet : écho, SGA, type de terminal, taille de la fenêtre).</li>
	<li><b>Terminal</b> (Alt+T) : émulations <b>ANSI-BBS</b> (couleurs, musique ANSI), <b>VT102/VT100</b> (zone de défilement, caractères graphiques, pavé), <b>VT52</b>, <b>AVATAR/0+</b>, TTY, PRISM (comme ANSI) ; Pg.Préc envoie, Pg.Suiv reçoit des fichiers ; Alt+L journal (filtre ANSI), Alt+S script, Alt+N apprendre un script (WAITFOR/PUT écrits d'après la session), Alt+P coller, Alt+Q citer (préfixe avec les initiales devinées de l'auteur), Alt+I image de l'écran, Alt+Y pile des commandes tapées, Alt+C clavardage (écran partagé), Alt+G/Alt+A modes d'origine et de réponse, Alt+= mode Doorway, Alt+H raccrocher, Ctrl+Début effacer, Ctrl+Fin signal Break, Ctrl+ImpÉcr journal sur l'imprimante ; <b>téléchargement ZMODEM automatique</b> dès que l'en-tête ZMODEM arrive.</li>
	<li><b>Édition</b> (Alt+E, éditeur CUA et WordStar, marge, reformatage, filtre, retrait automatique, copie .BAK), <b>Vue</b> (Alt+V, visionneuse dont les lettres vont au terminal), <b>Arrière</b> (Alt+B, Ctrl+Haut ou 5 du pavé : tampon de défilement arrière de 4000 lignes, arrêt du défilement, capture), <b>Macro</b> (Alt+M : F1 à F12 seules et avec Alt, Maj, Ctrl, Alt+chiffre, pavé, traduction du clavier ; symboles <code>^M ^[ ~ ^# ^% ^$ ^&amp; ^- ^= ^\</code> ; fichiers .MAC, .PAD, .KEY), presse-papiers du système (Alt+K), répertoire de fichiers (Alt+F : envoyer, voir, éditer, étiqueter, effacer), impression d'un fichier en arrière-plan, économiseur d'écran, alarmes, aide F1 selon la fenêtre avec l'état de la session.</li>
	<li><b>Protocoles</b> (choisis par une lettre) : <b>Z</b> ZMODEM (CRC-16 et CRC-32, flux continu, reprise d'un fichier interrompu, saut, lot, date et taille des fichiers), <b>Y</b> YMODEM, <b>G</b> YMODEM-G, <b>B</b> YMODEM en lot, <b>X</b> XMODEM (CRC ou somme), <b>O</b> XMODEM-1K, <b>R</b> XMODEM relâché, <b>T</b> Telink, <b>M</b> Modem7, <b>K</b> Kermit (préfixes <code>#</code> et <code>&amp;</code>), <b>A</b> ASCII (délais par caractère et par ligne), et huit protocoles externes (fichiers de commandes, <code>%1 %P %B %D</code>). Fenêtre du transfert : fichier, taille, octets, temps écoulé et restant, contrôle, erreurs, CPS, efficacité, lot, barre de progression ; listes <code>@fichier.lst</code>, jokers, plusieurs répertoires d'envoi (<code>;</code>) et réception par masque (<code>C:\DL;C:\PIC\(*.GIF,*.PCX)</code>) ; un fichier déjà présent est renommé (<code>.1</code>, <code>.2</code>...).</li>
	<li><b>Fenêtre de commandes</b> (Alt+R) : <b>DIR</b> (/W), CD, changement d'unité, CLS, COPY, MOVE, DEL, REN, TYPE, MD, RD, INS (contenu des archives ZIP, ARJ, LZH, ZOO), HELP, historique ; toute autre commande est lancée par CMD.EXE et sa sortie s'affiche dans la fenêtre ; <b>le transfert en cours continue pendant ce temps</b>. Alt+J ouvre une session CMD.EXE complète (EXIT revient, le transfert continue aussi).</li>
	<li><b>Scripts</b> (<code>.SCR</code>, langage TMScript interprété directement) : INTEGER, STRING, expressions, AND OR NOT, IF/ELSE, SWITCH/CASE, WHILE, REPEAT/UNTIL, PROCEDURE (paramètres par valeur ou par référence), <code>#include</code>, WAITFOR, WHEN, WHENIDLE, PUT, GET, INPUT, DIAL, HANGUP, SEND, RECEIVE, LOGON, QUERY, SET, DOS, fichiers (OPEN, READ, WRITE, SEEK...), chaînes (CONCAT, SUBSTR, STRPOS...), dates et heures, boîtes à outils (ECHO..., PHONE..., IS...). Le script d'une entrée du répertoire part à la connexion.</li>
	<li><b>Options</b> (Alt+O) : Général, Souris et clavier, Composition, Répertoires, Terminal, Communication, Protocoles, Protocoles externes ; sauvées dans <code>TM.CFG</code> (texte par sections, comme l'ébauche de Corail), avec la place des fenêtres. Au démarrage du CD-ROM (C: en lecture seule), les fichiers écrits vont dans le premier répertoire où l'on peut écrire.</li>
	<li>Ligne de commande : <code>TM [/T] [/O] [/N] [/D] [/F] [/=NOM] [/COMn] [/LOG] [/ASCII128] [/E] [script]</code> ; <code>TM /?</code> l'aide ; <code>TM /TEST</code> les essais automatiques (résultats sur COM1). <b>COM1 étant la console série du noyau, le port par défaut est COM2.</b></li>
	<li>Exemples dans <code>C:\TM</code> : <code>TM.FON</code> (un BBS d'essai, un babillard VT102, deux serveurs Telnet), <code>BBSDEMO.SCR</code> (attend le menu du BBS, demande la page ANSI puis télécharge par ZMODEM), <code>BBSAPPEL.SCR</code> (DIAL, WHEN, LOGON, QUERY, HANGUP), <code>EXEMPLE.SCR</code> (tour du langage).</li>
</ul>

<b>Concurrence : pas de « Concurrent Pascal » dans OS2PC.</b> La question était de savoir s'il fallait un nouveau mécanisme de processus dans le compilateur pour faire « dir » pendant un transfert. Non : le noyau d'OS2-Zero préempte déjà les fils (<code>DosCreateThread</code>, tranches de 30 ms) et OS2PC sait déjà prendre l'adresse d'une fonction et assembler <code>XCHG</code> (verrou). Zero TeleMate fonctionne donc avec quatre fils et un processus : le fil de l'interface (écran, clavier, souris, émulation) ; le <b>pilote de ligne</b>, seul à toucher l'UART 16550 (COM1 à COM4 par IN/OUT, scruté : le noyau ne gère pas leurs interruptions) ou la socket Telnet, qui remplit un anneau de réception de 64 Ko et vide un anneau d'émission (un producteur et un consommateur par anneau : sans verrou ; les émetteurs multiples prennent un verrou <code>XCHG</code>) ; le <b>fil du transfert</b>, où les protocoles sont écrits simplement en style bloquant ; le <b>fil du script</b> (WAITFOR, DELAY, INPUT bloquent sans geler l'interface) ; et, pour les commandes externes, <b>CMD.EXE /C lancé par DosExecPgm en asynchrone</b>, sortie redirigée vers un fichier lu au fur et à mesure. Les fils n'utilisent que des chaînes courtes et des tampons statiques.

<b>Essais</b> (QEMU, second port série relié à un correspondant Linux qui joue un modem Hayes puis un BBS lançant lrzsz et C-Kermit) : composition et CONNECT, page ANSI ; <b>ZMODEM</b> 1,5 Mo reçu de <code>sz</code> puis renvoyé à <code>rz</code> : identique octet pour octet (dates conservées) ; lot ZMODEM de deux fichiers aller-retour identique ; <b>YMODEM</b> en lot reçu de <code>sb</code> puis renvoyé à <code>rb</code> : identique ; renvoi par <b>XMODEM</b> à <code>rx</code> : identique (complété à 128 octets, comme le veut XMODEM) ; <b>Kermit</b> reçu de C-Kermit puis renvoyé : fichier binaire identique ; script <code>BBSDEMO.SCR</code> lancé à la connexion jusqu'au téléchargement automatique ; <b>DIR, MEM et <code>TM /?</code> dans la fenêtre de commandes pendant un transfert ZMODEM</b>, qui a continué jusqu'au bout ; Alt+J (CMD.EXE) et retour ; connexion <b>Telnet</b> à un serveur de l'hôte (10.0.2.2) ; lancement depuis le dossier Outils réseau, dans une fenêtre. <code>TM /TEST</code> : 25 essais réussis (CRC-16 et CRC-32, ANSI, VT102, VT52, AVATAR, macros, langage de script, TM.FON, TM.CFG, DIR interne, commande externe par CMD.EXE, pilote de ligne). Le protocole YMODEM-G et la reprise ZMODEM ont été essayés sous Linux contre lrzsz, avec les mêmes sources de protocoles.

<img width="720" height="400" alt="OS2-Zero : Zero TeleMate, répertoire de numérotation TM.FON" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMDIAL.png" />
<img width="720" height="400" alt="OS2-Zero : Zero TeleMate, composition d'un numéro (essai, temps, dernier résultat)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMAPPEL.png" />
<img width="720" height="400" alt="OS2-Zero : Zero TeleMate, terminal connecté au BBS d'essai, page des couleurs ANSI" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMTERM.png" />
<img width="720" height="400" alt="OS2-Zero : Zero TeleMate, menu Terminal" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMMENU.png" />
<img width="720" height="400" alt="OS2-Zero : Zero TeleMate, téléchargement ZMODEM automatique lancé par le script BBSDEMO.SCR" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMZMODEM.png" />
<img width="720" height="400" alt="OS2-Zero : Zero TeleMate, envoi ZMODEM d'un fichier de 1,5 Mo" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMXFER.png" />
<img width="720" height="400" alt="OS2-Zero : Zero TeleMate, DIR dans la fenêtre de commandes pendant un transfert ZMODEM (barre d'état : Zmodem 52K)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMDIR.png" />
<img width="720" height="400" alt="OS2-Zero : Zero TeleMate, TM /? lancé par CMD.EXE dans la fenêtre de commandes pendant le transfert" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMDIR2.png" />
<img width="720" height="400" alt="OS2-Zero : Zero TeleMate, exécution du script EXEMPLE.SCR" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMSCRIPT.png" />
<img width="720" height="400" alt="OS2-Zero : Zero TeleMate, éditeur avec EXEMPLE.SCR" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMEDIT.png" />
<img width="720" height="400" alt="OS2-Zero : Zero TeleMate, Options -> Communication" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMOPT.png" />
<img width="720" height="400" alt="OS2-Zero : Zero TeleMate, aide F1 et état de la session" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMHELP.png" />
<img width="720" height="400" alt="OS2-Zero : Zero TeleMate, connexion Telnet au BBS d'essai" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMTELNET.png" />
<img width="640" height="480" alt="OS2-Zero : le dossier Outils réseau et l'icône de Zero TeleMate" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMBUREAU.png" />
<img width="640" height="480" alt="OS2-Zero : Zero TeleMate dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TMFENETRE.png" />

<b>Corrigé (demande 216)</b> : dans un sous-répertoire du CD (<code>DIR C:\TM</code>), la recherche de fichiers rendait le répertoire parent « .. » sous le nom « . » ; la commande DIR de la fenêtre de commandes renommait le second « . ». Le défaut venait du noyau, qui est corrigé (voir <a href="Amorce-et-noyau#recherche-de-fichiers-sur-le-cd-rom-----rendu-sous-le-nom----corrigé-demande-216">Amorce et noyau</a>) : DIR affiche maintenant les noms tels qu'ils sont rendus, et le contournement est retiré. <code>TM /TEST</code> fait un essai de plus, « DIR : . et .. » (un « . » et un « .. » dans <code>DIR C:\TM</code>) : <b>26 essais réussis</b> dans QEMU avec le nouveau noyau ; avec l'ancien, ce nouvel essai échoue (deux « . », aucun « .. »).

## Outils réseau : Migration de VCS (APPS/VCSMIG.PAS) (nouveau)


<b>Migration de VCS</b> (VCSMIG.EXE, demande 300, icône de deux dépôts — la source jaune à gauche, la destination cyan à droite, chacun avec son fil de commits — reliés par une flèche verte, après Serveur Git) copie un dépôt d'un gestionnaire de versions vers un autre avec <b>les fichiers et l'historique</b> : chaque révision de la source devient une révision de la destination, avec son auteur, sa date et son message, ainsi que les branches et les étiquettes. Tout le programme tient dans <a href="https://github.com/gladir/OS2-0/blob/main/APPS/VCSMIG.PAS">APPS/VCSMIG.PAS</a> (un seul fichier, sans unité partagée : objets et packs de Git, zlib, SHA-1, protocole « smart HTTP » et git://, client svn://, revlogs de Mercurial avec un décodeur zstd, fichiers RCS de CVS).

<table>
	<tr><th>Source (panneau de gauche)</th><th>Adresse</th><th>Ce qui est lu</th></tr>
	<tr><td>GitHub, GitLab</td><td><code>propriétaire/dépôt</code> ou <code>https://github.com/...</code></td><td>tout le dépôt par smart HTTP (TLS32.DLL) ; jeton pour un dépôt privé (champ Mot de passe, ou variables <code>GITHUB_TOKEN</code>, <code>GITLAB_TOKEN</code>)</td></tr>
	<tr><td>Serveur Git d'OS2-Zero</td><td><code>nom</code> (<code>C:\GIT\nom.git</code>), <code>http://hôte:8080/nom</code> ou <code>git://hôte/nom.git</code></td><td>branches, étiquettes, tous les commits</td></tr>
	<tr><td>Git</td><td>dossier (<code>C:\DEPOT</code>), <code>http(s)://</code> ou <code>git://</code></td><td>branches, étiquettes (annotées ou non), fusions, tous les commits</td></tr>
	<tr><td>SVN</td><td><code>svn://hôte/dépôt[/dossier]</code></td><td>chaque révision (svn log, get-file, get-dir) ; trunk → branche principale, branches/X → branche X, tags/X → étiquette annotée X ; copies de dossiers ; svn:executable et svn:special</td></tr>
	<tr><td>Mercurial</td><td>dossier local (qui contient <code>.hg</code>)</td><td>changelog, manifeste et filelogs (revlog v1, données en ligne ou non, generaldelta, compression zlib ou <b>zstd</b>, deltas bdiff), fusions, branches nommées, signets, <code>.hgtags</code></td></tr>
	<tr><td>CVS</td><td>dossier du dépôt (qui contient CVSROOT) et le module</td><td>fichiers <code>,v</code> du module et de <code>Attic</code> : tronc et branche du fournisseur (1.1.1.x) ; modifications reconstituées par commitid, sinon même auteur et même message à moins de 5 minutes d'intervalle ; étiquettes du tronc</td></tr>
	<tr><th>Destination (panneau de droite)</th><th>Adresse</th><th>Ce qui est écrit</th></tr>
	<tr><td>Git</td><td>dossier (créé au besoin, avec ou sans copie de travail), ou <code>http(s)://</code> / <code>git://</code></td><td>objets, branches et étiquettes (<code>packed-refs</code>), copie de travail extraite avec son index ; ou envoi (push) des branches et étiquettes</td></tr>
	<tr><td>SVN</td><td><code>svn://hôte/dépôt</code></td><td>une révision SVN par commit de la branche principale (premier parent) dans trunk ; les autres branches en copies dans <code>branches/NOM</code>, les étiquettes dans <code>tags/NOM</code> ; auteur et date d'origine posés (svn:author, svn:date) si le dépôt a un crochet <code>pre-revprop-change</code>, sinon écrits au début du message</td></tr>
	<tr><td>Serveur Git d'OS2-Zero</td><td><code>nom</code> (<code>C:\GIT\nom.git</code> sur cet ordinateur) ou <code>http://hôte:8080/nom</code></td><td>dépôt nu ; envoi par HTTP avec un compte du serveur</td></tr>
</table>

<ul>
	<li><b>Fenêtre</b> (640 × 480, police 8 × 16, 16 couleurs) : deux panneaux côte à côte, la <b>source à gauche</b> et la <b>destination à droite</b> ; chacun montre le type, l'adresse, le compte, le résultat de l'analyse, la liste des révisions (identifiant, date, auteur, message ; Entrée sur une ligne : la révision en entier) et la ligne des branches et des étiquettes. En bas : boutons Analyser, Migrer, Arrêter, barre d'avancement, journal et barre d'état.</li>
	<li><b>Menus d'OS/2</b> : <i>Fichier</i> (Nouveau projet de migration, Ouvrir le projet, Enregistrer le projet, Enregistrer sous, Créer le dépôt de démonstration, Quitter F3), <i>Source</i> et <i>Destination</i> (Propriétés, choix du type coché dans le menu, Analyser), <i>Migration</i> (Analyser F5, Migrer F9, Migrer les fichiers seulement, Arrêter, Correspondance des auteurs, Migrer les étiquettes, Révision d'origine dans les messages, Options), <i>Affichage</i> (Rafraîchir les panneaux, Effacer le journal) et <i>Aide</i> (Sommaire F1, Types de dépôts, À propos).</li>
	<li><b>Migrer les fichiers seulement</b> : un seul commit, le dernier état de la branche principale, sans l'historique.</li>
	<li><b>Correspondance des auteurs</b> : une ligne <code>clé = Nom &lt;courriel&gt;</code> par auteur (clé : identifiant SVN ou CVS, nom ou courriel Git ou Mercurial) ; la boîte propose les auteurs trouvés dans la source. Pour une destination Git, les commits et les étiquettes sont réécrits (la signature gpgsig, devenue fausse, est retirée). En ligne de commande : <code>/AUTHORS:fichier</code>.</li>
	<li><b>Options</b> : étiquettes, révision d'origine notée dans chaque message, auteur et date dans les messages SVN, remplacement des branches distantes, branche principale, nombre maximal de révisions, dossier de travail.</li>
	<li><b>Projet</b> (<code>.VCM</code>, texte par sections) : source, destination, options et correspondance des auteurs ; <b>jamais les mots de passe ni les jetons</b>, qui restent en mémoire (ils ne vont pas non plus dans le journal <code>VCSMIG.LOG</code>).</li>
	<li><b>Le bureau reste libre</b> : l'analyse et la migration tournent dans un fil séparé (DosCreateThread) qui cède le processeur toutes les 30 ms ; un verrou (sémaphore d'exclusion) protège les chaînes temporaires d'OS2PC, communes aux deux fils. Migration → Arrêter interrompt le travail.</li>
	<li><b>Comment ça marche</b> : toute source est d'abord convertie en un magasin d'objets de Git, le « pivot » (le dépôt de destination lui-même si c'est un dossier Git, sinon <code>TRAVAIL\PIVOT.git</code>) ; les objets sont gardés dans un pack en mémoire, écrit en pack v2 + index tous les 24 Mo ; la destination est ensuite servie à partir du pivot (copie des objets, envoi par receive-pack, ou rejeu révision par révision dans SVN avec l'éditeur de commit de Subversion et des deltas svndiff0).</li>
	<li><b>Dossier de travail</b> : <code>C:\VCSMIG</code> sur un disque dur ; sur le CD en direct (dont le C: met les noms en majuscules), le premier disque où l'on peut écrire (<code>D:\VCSMIG</code>). Fichier → Créer le dépôt de démonstration (ou <code>VCSMIG /DEMO</code>) y crée <code>DEMO</code> : un dépôt Git de 5 commits de deux auteurs, une branche <code>dev</code> fusionnée et l'étiquette <code>v1.0</code>, puis le choisit comme source.</li>
	<li><b>Sans fenêtre</b> : <code>VCSMIG /SRC:type:adresse /DST:type:adresse [options]</code> (types <code>github gitlab os2git git svn hg cvs</code>) ; <code>/SRCUSER: /SRCPASS: /DSTUSER: /DSTPASS: /BRANCH: /MODULE: /MAIN: /LAYOUT:STD|SIMPLE /DSTLAYOUT: /BARE /AUTHORS: /FILESONLY /NOTAGS /PROV /ORIGMSG /FORCE /MAX: /WORK: /LOG: /ANALYSE /DEMO /TEST</code> (journal aussi sur COM1) ; <code>VCSMIG projet.VCM</code> ouvre un projet ; <code>VCSMIG /?</code> l'aide. Exemple : <code>VCSMIG /SRC:git:C:\DEP1 /DST:git:C:\DEP2 /TEST</code>. Le programme se compile aussi avec Free Pascal pour les essais sous Linux (<code>fpc -Mtp -O1 -ovcsmig APPS/VCSMIG.PAS</code>).</li>
	<li>Les dépôts CVS et Mercurial à migrer peuvent aussi être créés sur OS2-Zero avec les commandes <code>cvs</code> et <code>hg</code> ; VCSMIG lit leurs fichiers lui-même et n'en dépend pas.</li>
</ul>

<b>Limites</b> : SVN seulement par <code>svn://</code> (svnserve), pas par http(s) (WebDAV) ; Mercurial et CVS seulement dans un dossier local ; les branches de CVS autres que celle du fournisseur ne sont pas migrées (une étiquette dont l'arbre n'existe dans aucune modification pointe vers un commit « Etiquette CVS NOM » fait pour elle) ; les noms très longs « hachés » du store de Mercurial ne sont pas lus ; une fusion Git devient une révision linéaire dans SVN ; les liens symboliques sont gardés dans Git et dans SVN (<code>svn:special</code>) mais pas créés sur le disque ; après une réécriture des auteurs ou une importation SVN, des objets inutilisés restent dans le dépôt (<code>git gc</code> les retire).

<b>Essais</b> — sous Linux (Free Pascal) contre le vrai git, svnserve et Mercurial 7.2 : Git → Git (branches, étiquette annotée, fusion, fichier exécutable, lien symbolique) avec des empreintes identiques et <code>git fsck</code> sans erreur ; correspondance des auteurs ; Git → Serveur Git d'OS2-Zero par HTTP (GITSRV compilé pour Linux) puis <code>git clone</code> ; Serveur Git d'OS2-Zero → Git par HTTP et git:// ; SVN (trunk/branches/tags, copies, suppressions, accents) → Git ; Git → SVN avec et sans crochet ; aller-retour Git → SVN → Git avec des arbres identiques ; Mercurial (zstd, branches, signet, étiquette, renommage, 35 modifications) → Git ; CVS (import avec branche du fournisseur, Attic, étiquettes) → Git. Dans QEMU (OS2-Zero, CD en direct et un disque FAT32) : dépôt créé avec la commande <code>git</code> d'OS2-Zero → Git (<code>git log</code>, <code>git fsck</code> et <code>git status</code> propres, mêmes empreintes) ; dépôt de démonstration → SVN (svnserve de l'hôte, 10.0.2.2) avec auteurs et dates conservés ; SVN → Git ; SVN → Serveur Git d'OS2-Zero par HTTP avec un compte, vérifié par <code>git clone</code> sur l'hôte ; Mercurial → Git (même dernier commit que sous Linux) ; CVS → Git (étiquettes debut, REL_1 et REL_2 exactes) ; dépôt de démonstration → Git par la fenêtre. GitHub et GitLab n'ont pas pu être essayés (pas d'accès à Internet pendant les essais).

<img width="640" height="480" alt="OS2-Zero : Migration de VCS dans le dossier Outils réseau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VCSMIG_DOSSIER.png" />
<img width="640" height="480" alt="OS2-Zero : Migration de VCS, dépôt de démonstration migré vers un dépôt Git" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VCSMIG.png" />
<img width="640" height="480" alt="OS2-Zero : Migration de VCS, menu Migration" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VCSMIG_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : Migration de VCS, propriétés de la destination (SVN)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VCSMIG_DEST.png" />
<img width="640" height="480" alt="OS2-Zero : Migration de VCS, dépôt Git migré vers SVN (svn://), auteurs et dates conservés" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VCSMIG_SVN.png" />
<img width="640" height="480" alt="OS2-Zero : Migration de VCS, correspondance des auteurs" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VCSMIG_AUTEURS.png" />

L'API d'OS/2 est offerte par des bibliothèques dynamiques (DLL), écrites chacune dans un seul fichier Pascal du dossier `DLL/` et compilées par OS2PC (`Library`). Elles sont placées entre `00800000h` et `00FFFFFFh` et partagées par tous les programmes. `DOSCALLS.DLL` donne les fonctions `Dos*` en s'appuyant sur les fonctions que le noyau exporte lui-même sous ce nom ; les autres bibliothèques de base couvrent l'écran texte (VIOCALLS), le clavier (KBDCALLS), la souris (MOUCALLS), les sessions (SESMGR), les pages de codes et pays (NLS), les messages (MSG), les tubes nommés (NAMPIPES), les files (QUECALLS), l'Unicode (LIBUNI) et l'aide (HELPMGR). Les bibliothèques de Presentation Manager ont leur propre page : [Presentation Manager](Presentation-Manager).

**Sur cette page :**

- [Bibliothèque DOSCALLS.DLL](#bibliothèque-doscallsdll)
- [Bibliothèque FKA.DLL](#bibliothèque-fkadll)
- [Bibliothèque VIOCALLS.DLL](#bibliothèque-viocallsdll)
- [Bibliothèque MOUCALLS.DLL](#bibliothèque-moucallsdll)
- [Bibliothèque NLS.DLL](#bibliothèque-nlsdll)
- [Bibliothèque KBDCALLS.DLL](#bibliothèque-kbdcallsdll)
- [Bibliothèque MONCALLS.DLL](#bibliothèque-moncallsdll)
- [Bibliothèque MSG.DLL](#bibliothèque-msgdll)
- [Bibliothèque NAMPIPES.DLL](#bibliothèque-nampipesdll)
- [Bibliothèque SESMGR.DLL](#bibliothèque-sesmgrdll)
- [Bibliothèque QUECALLS.DLL](#bibliothèque-quecallsdll)
- [Bibliothèque SPOOLCP.DLL](#bibliothèque-spoolcpdll)
- [Bibliothèque RMINFO.DLL](#bibliothèque-rminfodll)
- [Bibliothèque OS2SM.DLL](#bibliothèque-os2smdll)
- [Bibliothèque HELPMGR.DLL](#bibliothèque-helpmgrdll)
- [Bibliothèque LIBUNI.DLL](#bibliothèque-libunidll)
- [Bibliothèque W32GUI.DLL](#bibliothèque-w32guidll)

## Bibliothèque DOSCALLS.DLL


Le fichier <b>DLL/DOSCALLS.PAS</b> est la bibliothèque OS/2 <b>DOSCALLS.DLL</b> : elle implémente les 315 fonctions <b>Dos*</b> des API d'OS/2 1.x et 2.x : fichiers et répertoires, recherche, attributs, tuyaux anonymes et nommés, mémoire (objets, mémoire partagée, segments, sous-allocation), sémaphores (événement, mutex, MuxWait, système, RAM), minuteries, processus et processus légers, exceptions et signaux, modules et ressources, pays, pages de codes et messages, périphériques, moniteurs, etc. Elle se compile avec OS2PC (<code>Library DOSCALLS; ... exports ...</code>) en une DLL liée à 00C00000h, que le noyau charge au démarrage et partage entre tous les processus. Le noyau place chaque DLL à sa base préférée si la place est libre, sinon il la reloge (section <code>.reloc</code> produite par OS2PC) à la première place libre de la région 00800000h-00FFFFFFh (8 Mo) ; quand elle est pleine, la DLL va dans un bloc de mémoire physique pris à la demande au-delà de 16 Mo, vu à la même adresse par tous les processus. La table des modules grandit au besoin. Un programme l'utilise ainsi (convention <i>_System</i> d'OS/2) :

<pre>Function DosBeep(Freq, Duration : LongInt) : LongInt; External 'DOSCALLS';</pre>

Le programme <b>DLL/TESTDOS.PAS</b> vérifie un échantillon de ces fonctions sous OS/2-0 (59 vérifications).

<b>Nouveau (pages de codes à double octet).</b> <code>DosSetProcessCp</code> accepte toujours les pages 932 (japonais), 1381 (chinois simplifié) et 949 (coréen), même si <code>CODEPAGE=</code> ne les prépare pas ; <code>DosQueryDBCSEnv</code> rend pour elles les plages des premiers octets (81h-9Fh et E0h-FCh ; A1h-FEh) ; les fonctions de pays acceptent ces pages et connaissent la Corée du Sud (082) et la Chine (086). Le dessin des caractères est fait par PMWIN et PMGPI : voir [Caractères à double octet](Presentation-Manager#caractères-à-double-octet-japonais-chinois-coréen-nouveau).

<b>Nouveau (russe et arabe).</b> Deux pays de plus pour <code>DosQueryCtryInfo</code> et <code>COUNTRY=</code> : 007 (Russie, rouble) et 785 (pays arabes, riyal). <code>DosSetProcessCp</code> accepte les pages 866 (cyrillique) et 864 (arabe) ; <code>DosMapCase</code> met en majuscules les lettres cyrilliques de la page 866 (l'arabe n'a pas de casse) et laisse maintenant intacts les octets du haut des pages à double octet. Voir [Russe et arabe](Installation#russe-et-arabe-nouveau).

<b>Nouveau (roumain).</b> Pays 040 (Roumanie, lei) pour <code>DosQueryCtryInfo</code> et <code>COUNTRY=</code> ; <code>DosSetProcessCp</code> accepte la page 852 et <code>DosMapCase</code> met en majuscules ses lettres (ă -> Ă, ş -> Ş, ţ -> Ţ...). Voir [Roumain](Installation#roumain-nouveau).

<b>Nouveau (trente-deux langues).</b> Vingt pays de plus pour <code>DosQueryCtryInfo</code> et <code>COUNTRY=</code>, chacun avec son format de date, sa monnaie et ses séparateurs : 030 Grèce, 036 Hongrie, 048 Pologne, 060 Malaisie, 062 Indonésie, 066 Thaïlande, 084 Viêt Nam, 090 Turquie, 091 Inde, 092 Pakistan, 359 Bulgarie, 370 Lituanie, 380 Ukraine, 385 Croatie, 386 Slovénie, 421 Tchéquie, 422 Slovaquie, 880 Bangladesh, 972 Israël et 997 Kazakhstan (031 Pays-Bas, 047 Norvège et 358 Finlande existaient déjà). <code>DosSetProcessCp</code> (et donc <code>CHCP</code>) accepte les pages 857 (turc), 869 (grec), 862 (hébreu), 874 (thaï), 921 (balte), 1125 (ukrainien), 1048 (kazakh), 1258 (vietnamien), 1006 (ourdou) et les pages ISCII 57002 à 57011 (écritures de l'Inde), dont PMWIN a les polices (fonction <code>CpSbNew</code>) ; une page inconnue est toujours refusée (<code>CHCP 999</code> : SYS1023). <code>DosMapCase</code> met en majuscules les lettres des neuf nouvelles pages à un octet (table <code>UpNewTab</code>, écrite par [TOOLS/MKSBCS.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKSBCS.PY)) ; l'hébreu, l'ourdou, le thaï et les pages ISCII n'ont pas de casse. Voir [Trente-deux nouvelles langues](Installation#trente-deux-nouvelles-langues-nouveau).

<b>Nouveau (irlandais et maltais, demande 162).</b> Deux pays de plus pour <code>DosQueryCtryInfo</code> et <code>COUNTRY=</code> : 353 (Irlande) et 356 (Malte), date jour/mois/année avec <code>/</code>, monnaie EUR, heure sur 24 heures, milliers <code>,</code> et décimales <code>.</code>. <code>DosSetProcessCp</code> (et <code>CHCP</code>) accepte la page <b>853</b> (Latin-3, maltais) et <code>DosMapCase</code> met en majuscules ses lettres (ċ -> Ċ, ġ -> Ġ, ħ -> Ħ, ż -> Ż, à -> À...). Le noyau accepte maintenant <code>CODEPAGE=850,853</code> (et les autres pages des trente-deux langues, refusées jusque-là avec SYS1721). Voir [Irlandais et maltais](Installation#irlandais-et-maltais-nouveau-demande-162).

<b>Corrigé : <code>DosQueryFSInfo</code> sur une unité pas prête.</b> Le niveau 1 (FSALLOCATE) ignorait le résultat de <code>GetDiskFreeSpaceA</code> du noyau : pour le lecteur A: sans disquette, il rendait 0 (réussi) avec un tampon rempli de valeurs indéfinies (la commande FREE de CMD affichait au premier essai des pétaoctets) ; le niveau 2 (FSINFO) rendait aussi 0, avec le nom laissé par l'appel précédent (« C:\ » : LABEL A: disait « Le nom de volume de l'unité A: est C:\ »). Les deux niveaux rendent maintenant <code>ERROR_NOT_READY</code> (21) pour une unité présente mais pas prête, sans toucher au tampon ; une lettre sans unité reste <code>ERROR_INVALID_DRIVE</code> (15). Au niveau 2, une unité prête dont le volume n'a pas de nom lisible garde un nom vide. Les programmes qui appellent <code>DosQueryFSInfo</code> (Explorateur, Informations système, CHKDSK, FORMAT, SCANDISK, North Commander, Archive compressé, MIGTOOLS...) testaient déjà le code de retour. Suites : LABEL affiche « SYS0021: L'unité n'est pas prête » et <code>DIR A:</code> de CMD.EXE « SYS0021: L'unité A: n'est pas prête. » (ERRORLEVEL 1) au lieu d'un volume vide et de « -1 octet(s) de libre ». Essai dans QEMU avec un programme qui appelle les deux niveaux pour A: à D: : sans disquette, A: donne 21 aux deux niveaux et le tampon reste intact ; avec une disquette FAT12 (nom ESSAIFSQ, numéro 1234-5678), A: donne 0 avec ce nom et ce numéro ; B: 15 ; C: et D: inchangés.

## Bibliothèque FKA.DLL


Le fichier <b>DLL/FKA.PAS</b> est la bibliothèque OS/2 <b>FKA.DLL</b> (<i>Function Key Area</i>, zone des touches de fonction des versions DBCS d'OS/2), liée à 00D00000h, avec ses ordinaux d'origine :

<table>
	<tr><th>Fonction</th><th>Ordinal</th><th>Description</th></tr>
	<tr><td>FKAInit</td><td>64</td><td>Initialiser la FKA pour le processus.</td></tr>
	<tr><td>QueryFKADisplayDetails</td><td>65</td><td>Détails d'affichage (forme, lignes, touches, focus, touche choisie).</td></tr>
	<tr><td>WINFKAWNDPROC</td><td>66</td><td>Procédure de fenêtre : WM_CHAR (F1-F12, flèches, Entrée), WM_PAINT, WM_DESTROY, FKAM_SETTEXT...</td></tr>
	<tr><td>WINLOADFKA</td><td>67</td><td>Charger une FKA (ressource RT_FKA ou fichier FKAnnnn.TXT).</td></tr>
	<tr><td>WINCREATEFKA</td><td>68</td><td>Créer une FKA à partir de libellés.</td></tr>
	<tr><td>WINSETFKAFORM</td><td>69</td><td>Fixer la forme : masquée, courte (1 ligne) ou longue (2 lignes).</td></tr>
	<tr><td>WINQUERYFKAFORM</td><td>70</td><td>Demander la forme.</td></tr>
	<tr><td>WINGOTOFKA</td><td>71</td><td>Donner le focus à la FKA.</td></tr>
	<tr><td>WINGOFROMFKA</td><td>72</td><td>Rendre le focus à l'application.</td></tr>
</table>

Sans Presentation Manager, la zone est dessinée en mode texte sur les dernières lignes de l'écran, retirées de la zone de défilement de la console. Le programme <b>DLL/TESTFKA.PAS</b> la vérifie (24 vérifications, et <code>TESTFKA VOIR</code> pour la parcourir au clavier).

## Bibliothèque VIOCALLS.DLL


Le fichier <b>DLL/VIOCALLS.PAS</b> est le sous-système vidéo OS/2 <b>VIOCALLS.DLL</b> (lié à 00F00000h), avec ses 76 fonctions et leurs ordinaux d'origine (1 VioEndPopup ... 76 XVioGetCAState ; alias VioScrollRi, VioSetCursorPos et VioScrollLe). Les programmes et les DLL d'OS/2-0 s'exécutant en anneau 0, VIOCALLS écrit directement dans la mémoire de l'écran (000B8000h) et programme le VGA par ses ports (OS2PC émet de vraies instructions IN/OUT dans les blocs asm de la cible -COS2) ; la position du curseur et l'attribut courant sont ceux de la console du noyau, si bien que VIO et WriteLn restent cohérents.

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>VioWrtCharStr, VioWrtCharStrAtt, VioWrtCellStr, VioWrtNChar, VioWrtNAttr, VioWrtNCell, VioReadCharStr, VioReadCellStr</td><td>Écriture et lecture de caractères, d'attributs et de cellules.</td></tr>
	<tr><td>VioScrollUp, VioScrollDn, VioScrollLf, VioScrollRt</td><td>Défilement d'un rectangle dans les quatre directions.</td></tr>
	<tr><td>VioWrtTty, VioGetAnsi, VioSetAnsi</td><td>Sortie télétype avec les séquences ANSI (position, déplacements, effacements, couleurs).</td></tr>
	<tr><td>VioGetCurPos, VioSetCurPos, VioGetCurType, VioSetCurType</td><td>Position et forme du curseur (registres du CRTC).</td></tr>
	<tr><td>VioGetMode, VioSetMode, VioGetConfig, VioGetState, VioSetState, VioGetFont, VioSetFont, VioGetCp, VioSetCp</td><td>Mode texte 80 x 25 et modes graphiques du VGA : 640 x 480 x 16 (12h), 640 x 480 x 2 (11h), 640 x 350 x 16 (10h), 640 x 200 x 16 (0Eh), 320 x 200 x 16 (0Dh), 320 x 200 x 256 (13h), mémoire en 000A0000h par VioGetPhysBuf (les fonctions du mode texte rendent alors ERROR_VIO_MODE ; le retour au texte recharge la police et la palette) ; configuration, palette, registres de couleur, bordure, clignotement, soulignement, police du générateur de caractères, page de codes. Modes VESA du BIOS de la carte (VBE, par le noyau) : toute résolution proposée (800 x 600, 1024 x 768, 1280 x 1024...) en 256 couleurs ou en couleurs directes (15, 16, 24, 32 bits), mémoire linéaire ; ordinaux internes VIOQUERYMODES (1002) et VIOQUERYVBE (1003).</td></tr>
	<tr><td>VioGetBuf, VioShowBuf, VioGetPhysBuf</td><td>Tampon vidéo logique (LVB) et accès au tampon physique.</td></tr>
	<tr><td>VioPopUp, VioEndPopup, VioScrLock, VioScrUnlock, VioSavRedrawWait, VioSavRedrawUndo, VioModeWait, VioModeUndo, VioSave, VioRestore, VioSswSwitch, VioRedrawSize, VioSrfBlock, VioSrfUnblock</td><td>Fenêtres surgissantes, verrou de l'écran, attentes du gestionnaire de sessions, sauvegarde, bascule et blocage de l'affichage.</td></tr>
	<tr><td>VioPrtSc, VioPrtScToggle, Avs_Prtsc, Avs_PrtscToggle</td><td>Impression et capture de l'écran (fichier C:\PRTSC.TXT, copie de la sortie télétype).</td></tr>
	<tr><td>VioRegister, VioGlobalReg, VioDeRegister</td><td>Remplacement de fonctions par un sous-système vidéo chargé depuis une DLL.</td></tr>
	<tr><td>VioCreatePS, VioDestroyPS, VioAssociate, VioShowPS, VioSetOrg, VioGetOrg, VioCreateLogFont, VioDeleteSetId, VioQuerySetIds, VioQueryFonts, VioGetDeviceCellSize, VioSetDeviceCellSize, VioGetPSAddress</td><td>Espaces de présentation AVIO (cellules de 2 ou 4 octets), affichés à l'écran une fois associés ; associés au DC d'une fenêtre de PM (WinOpenWindowDC), ils sont dessinés dans la fenêtre (cellule VioSetOrg en haut à gauche) et chaque écriture y apparaît aussitôt. Ordinaux internes VIOAVIOSIZE (1004, taille de la fenêtre gardée dans les PS d'un DC, appelé par WinDefAVioWindowProc) et VIOQUERYAVIOSIZE (1005).</td></tr>
	<tr><td>VioInit, VioShellInit, VioHetInit, VioFree, VioQueryConsole</td><td>Initialisation, remise à l'état d'origine du VGA, libération des ressources d'un processus, état de la console.</td></tr>
	<tr><td>VioCheckCharType, XVioCheckCharType, XVioCreateCA, XVioDestroyCA, XVioSetCAState, XVioGetCAState</td><td>Caractères à double octet (pages de codes 932, 936, 942, 949, 950) et jeux d'attributs étendus.</td></tr>
</table>

Le programme <b>DLL/TESTVIO.PAS</b> vérifie ces fonctions (127 vérifications, relues par VIO, directement dans la mémoire de l'écran et dans les registres du VGA, dont les modes graphiques) avec la DLL de remplacement <b>DLL/TESTVIOR.PAS</b>.

<b>Nouveau (demande 258) : taille de l'écran d'une session SSH.</b> Dans une session à terminal (SSH), l'écran a la taille de la fenêtre du client, de 80 × 25 à 160 × 64 (<code>KrnSesCtl</code> 34) : <code>VioGetMode</code> la rend, les fonctions d'écriture, de lecture et de défilement l'utilisent comme bornes, et <code>VioSetMode</code> en mode texte accepte cette taille ou 80 × 25. Les tampons de réserve (écran surgissant, sauvegarde, <code>VioSrfBlock</code>) restent de 80 × 25 : <code>VioSrfBlock</code> rend ERROR_VIO_MODE pour un écran plus grand. Ailleurs (plein écran, console série), rien ne change.

## Bibliothèque MOUCALLS.DLL

 La <b>molette</b> d'une souris PS/2 IntelliMouse est reconnue (paquets de 4 octets) : MouReadEventQue rend les événements $0100 (cran vers le haut) et $0200 (cran vers le bas) quand le masque des événements (MouSetEventMask, jusqu'à $37F) les demande, et PMWIN les change en <code>WM_VSCROLL</code> pour la fenêtre sous le pointeur.

Les <b>listes</b> de Presentation Manager (<code>WC_LISTBOX</code> de PMWIN.DLL) ont une <b>barre de défilement verticale</b> dès que leurs articles dépassent leur hauteur (par exemple la liste des résolutions de <i>Système - Paramètres</i>, page Écran) : flèches (une ligne), clic dans la piste (une page), curseur à glisser, et molette (trois lignes par cran) ; le clavier (flèches, Pg préc., Pg suiv., Début, Fin) fonctionne toujours. Toutes les applications qui utilisent ces listes en profitent, y compris les listes déroulantes des champs combinés.

<img width="640" height="480" alt="OS/2-0 : Système - Paramètres, page Écran : la liste des résolutions avec sa barre de défilement" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SYSTEME_RESOLUTIONS.png" />
Le fichier <b>DLL/MOUCALLS.PAS</b> est le sous-système souris OS/2 <b>MOUCALLS.DLL</b> (lié à 00F40000h), avec ses 29 fonctions et leurs ordinaux d'origine (1 MouGetPtrShape ... 30 MouSetThreshold). Le noyau reçoit les paquets de la souris PS/2 (IRQ 12, port auxiliaire du 8042) et les met à disposition par KrnMouRead ; MOUCALLS en fait des événements et dessine le pointeur dans l'écran texte. Quand l'écran est en mode graphique (VioSetMode), les lignes et colonnes rapportées sont des pels (0 à 479 et 0 à 639 en 640 x 480) et le pointeur est dessiné par le programme (PMWIN.DLL pour Presentation Manager).

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>MouOpen, MouClose, MouFree, MouShellInit, MouInitReal, MouSynch</td><td>Ouverture et fermeture de la souris, libération, initialisation de l'interpréteur, pilote de pointeur, accès synchronisé.</td></tr>
	<tr><td>MouReadEventQue, MouGetNumQueEl, MouFlushQue, MouGetEventMask, MouSetEventMask</td><td>File de 64 événements (déplacements et boutons, avec ou sans attente) et masque des événements rapportés.</td></tr>
	<tr><td>MouGetPtrPos, MouSetPtrPos, MouGetPtrShape, MouSetPtrShape, MouDrawPtr, MouRemovePtr</td><td>Position du pointeur (ligne, colonne), forme (masques ET et OU exclusif de la cellule), dessin et zone d'exclusion.</td></tr>
	<tr><td>MouGetScaleFact, MouSetScaleFact, MouGetThreshold, MouSetThreshold, MouGetNumMickeys, MouGetNumButtons</td><td>Facteurs d'échelle (mickeys par 8 pels), seuils d'accélération, résolution et nombre de boutons.</td></tr>
	<tr><td>MouGetDevStatus, MouSetDevStatus, MouGetHotKey, MouSetHotKey</td><td>État du périphérique (pointeur désactivé, déplacements en mickeys) et boutons de la touche de session.</td></tr>
	<tr><td>MouRegister, MouDeRegister</td><td>Remplacement de fonctions par un sous-système souris chargé depuis une DLL.</td></tr>
</table>

Le programme <b>DLL/TESTMOU.PAS</b> vérifie ces fonctions (60 vérifications ; la seconde partie attend des événements de la souris, envoyés sous QEMU par <code>mouse_move</code> et <code>mouse_button</code>).

<b>Nouveau (demande 258) : souris d'un terminal SSH.</b> Dans une session à terminal qui n'est pas au premier plan (<code>KrnSesCtl</code> 9 rend 2 : session SSH, console série COM1), <code>MouOpen</code> marche même sans souris PS/2 et demande au noyau le suivi de la souris du terminal (<code>KrnSesCtl</code> 35) ; le dernier <code>MouClose</code> l'arrête. Les événements viennent alors des séquences du client décodées par le noyau (<code>KrnSesCtl</code> 36 : ligne, colonne, boutons, molette), avec les mêmes bits que la souris PS/2 (01h à 40h, molette 0100h et 0200h) ; le pointeur n'est pas dessiné, le terminal montre le sien. Lignes et colonnes suivent la taille de l'écran de la session (<code>KrnSesCtl</code> 34) au lieu de 80 × 25 fixes. Voir [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas).

MOUCALLS tient <b>64 ouvertures</b> (une par file de messages de Presentation Manager, 64 processus au plus). Une ouverture que son processus n'a pas rendue (programme terminé sans <code>WinDestroyMsgQueue</code> ni <code>MouClose</code>, ou arrêté) est reprise par <code>MouOpen</code> quand il n'en reste plus de libre (<code>KrnMonIo</code> 4 : le processus est-il actif ?). Avant cette correction, il n'y avait que 8 ouvertures, jamais rendues : après quelques programmes lancés puis fermés, un nouveau programme de PM ne pouvait plus ouvrir la souris ; sa file ne lisait plus la souris et ne dessinait plus le pointeur. Les autres programmes le faisaient à sa place tant qu'il leur laissait la main, mais une boîte modale qui ne rend pas la main (la boîte <i>À propos de Excelsior</i>, lancée depuis North Commander sous VirtualBox) faisait disparaître le pointeur, et les clics étaient perdus jusqu'à la fermeture de la boîte au clavier. Le cas a été reproduit dans QEMU (huit programmes de PM lancés puis terminés avant Excelsior), puis vérifié corrigé, avec aussi neuf calculatrices ouvertes en même temps.

<b>Corrigé (demande 152, suite) : une souris par session.</b> MOUCALLS n'avait qu'un seul état pour toutes les sessions. Un programme plein écran qui demandait les seuls événements des boutons (North Commander, EDIT : <code>MouSetEventMask</code> 031Eh) laissait ce masque à Presentation Manager : de retour au bureau, les déplacements sans bouton étaient jetés et le pointeur n'avançait plus que par saccades (voir [VirtualBox : presse-papiers partagé](Compatibilité-et-virtualisation)). Comme dans OS/2, où chaque groupe d'écrans a sa souris, la position, l'échelle, les seuils, le masque des événements, l'état (<code>MouSetDevStatus</code>), la forme et le dessin du pointeur et la file d'événements sont maintenant gardés <b>par session</b> (<code>SesTab</code>) ; <code>SesSelect</code> charge l'état de la session de l'appelant (<code>KrnSesCtl</code> 1) à chaque appel. La première ouverture d'une session (aucune autre ouverture d'un processus vivant de la même session) repart des valeurs par défaut : un numéro de session repris ne garde rien de l'ancienne. Seule la session au premier plan (<code>KrnSesCtl</code> 9) lit les paquets du noyau, et le pointeur du mode texte disparaît à la dernière fermeture de la session. <code>TESTMOU</code> : 60 vérifications sur 60 dans QEMU.

## Bibliothèque NLS.DLL


Le fichier <b>DLL/NLS.PAS</b> est la bibliothèque OS/2 <b>NLS.DLL</b> (langues nationales, liée à 00D40000h), avec ses 8 fonctions et leurs ordinaux d'origine. Elle contient les données du fichier de pays d'OS/2 pour 29 pays et les pages de codes 437, 850, 852, 857, 860, 861, 863, 865, 866 ainsi que les pages à double octet 932, 942, 936, 949 et 950.

<table>
	<tr><th>Fonction</th><th>Ordinal</th><th>Description</th></tr>
	<tr><td>DosCaseMap</td><td>1</td><td>Conversion en majuscules (OS/2 1.x, COUNTRYCODE de 16 bits).</td></tr>
	<tr><td>DosGetCollate</td><td>2</td><td>Table de tri (OS/2 1.x).</td></tr>
	<tr><td>DosGetCtryInfo</td><td>3</td><td>Informations du pays (COUNTRYINFO de 16 bits, 38 octets).</td></tr>
	<tr><td>DosGetDBCSEv</td><td>4</td><td>Vecteur des octets de tête DBCS (OS/2 1.x).</td></tr>
	<tr><td>DosQueryCtryInfo</td><td>5</td><td>Informations du pays (COUNTRYINFO de 32 bits, 44 octets) : date, heure, monnaie, séparateurs.</td></tr>
	<tr><td>DosQueryDBCSEnv</td><td>6</td><td>Vecteur des octets de tête DBCS.</td></tr>
	<tr><td>DosMapCase</td><td>7</td><td>Conversion en majuscules selon le pays et la page de codes (lettres accentuées, turc, cyrillique ; octets de queue DBCS gardés).</td></tr>
	<tr><td>DosQueryCollate</td><td>8</td><td>Table de tri (accents ignorés, ordre scandinave des lettres Æ, Ø, Å, Ä, Ö).</td></tr>
</table>

Le programme <b>DLL/TESTNLS.PAS</b> vérifie ces fonctions (31 vérifications).

## Bibliothèque KBDCALLS.DLL


Le fichier <b>DLL/KBDCALLS.PAS</b> est le sous-système clavier OS/2 <b>KBDCALLS.DLL</b> (lié à 00C80000h), avec ses 25 fonctions et leurs ordinaux d'origine (1 KbdSetCustXt ... 25 KbdSetHWId). Le noyau range chaque frappe (IRQ 1) avec l'état des touches de changement d'état et l'heure, et la met à disposition par KrnKbdRead et KrnKbdCtl ; KBDCALLS la traduit avec la table du clavier logique (codes étendus 00h ou E0h compatibles avec le BIOS et OS/2).

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>KbdCharIn, KbdPeek, KbdFlushBuffer</td><td>Lecture d'un caractère (KBDKEYINFO, avec ou sans attente), consultation sans retrait, vidage du tampon.</td></tr>
	<tr><td>KbdStringIn</td><td>Lecture d'une chaîne : en mode ASCII avec édition (Retour arrière, Échap, gabarit F1 et F3) et écho, en mode binaire caractère par caractère.</td></tr>
	<tr><td>KbdGetStatus, KbdSetStatus</td><td>Écho, mode ASCII ou binaire, caractère de fin (1 ou 2 octets), rapport des touches de changement d'état, verrouillages (avec les voyants).</td></tr>
	<tr><td>KbdOpen, KbdClose, KbdGetFocus, KbdFreeFocus</td><td>Claviers logiques et attribution du clavier physique.</td></tr>
	<tr><td>KbdGetCp, KbdSetCp, KbdSetCustXt, KbdXlate</td><td>Page de codes, table de traduction personnalisée, traduction d'un code de balayage.</td></tr>
	<tr><td>KbdGetHWId, KbdSetHWId</td><td>Identification du clavier (AB41h, clavier étendu).</td></tr>
	<tr><td>KbdRegister, KbdDeRegister</td><td>Remplacement de fonctions par un sous-système clavier chargé depuis une DLL.</td></tr>
	<tr><td>KbdInit, KbdShellInit, KbdLoadInstance, KbdSwitchFgnd, KbdSetFgnd, KbdFree, KbdSynch</td><td>Initialisation de la session et de l'interpréteur, premier plan, libération des ressources d'un processus, accès synchronisé.</td></tr>
</table>

Le programme <b>DLL/TESTKBD.PAS</b> vérifie ces fonctions (97 vérifications ; la seconde partie lit des touches, envoyées sous QEMU par <code>sendkey</code>).

## Bibliothèque MONCALLS.DLL


Le fichier <b>DLL/MONCALLS.PAS</b> est la bibliothèque OS/2 <b>MONCALLS.DLL</b> des moniteurs de périphériques (liée à 00CB0000h), avec ses 5 fonctions et leurs ordinaux d'origine. Un moniteur s'insère dans le flux de données d'un périphérique de caractères : le noyau détourne vers la chaîne des moniteurs les frappes du clavier (KBD$, avant KBDCALLS et la console), les paquets de la souris (MOUSE$, avant MOUCALLS) et les données écrites sur l'imprimante (LPT1 à LPT3 et PRN, avant le port parallèle) ; chaque moniteur peut modifier, supprimer ou ajouter des paquets. Les fonctions DosMon* de DOSCALLS.DLL sont transmises à MONCALLS.DLL.

<table>
	<tr><th>Fonction</th><th>Ordinal</th><th>Description</th></tr>
	<tr><td>DosMonWrite</td><td>1</td><td>Rendre un paquet au flux par le tampon de sortie : il passe au moniteur suivant, ou au périphérique après le dernier.</td></tr>
	<tr><td>DosMonRead</td><td>2</td><td>Lire le paquet suivant de la chaîne dans le tampon d'entrée (avec ou sans attente).</td></tr>
	<tr><td>DosMonClose</td><td>3</td><td>Terminer la surveillance (les paquets en attente continuent vers le périphérique).</td></tr>
	<tr><td>DosMonOpen</td><td>4</td><td>Ouvrir KBD$, MOUSE$, LPT1 à LPT3 ou PRN pour le surveiller.</td></tr>
	<tr><td>DosMonReg</td><td>5</td><td>Enregistrer les tampons d'entrée et de sortie (MONIN, MONOUT) au début, à la fin ou à la place par défaut de la chaîne.</td></tr>
</table>

Le programme <b>DLL/TESTMON.PAS</b> vérifie ces fonctions (52 vérifications : chaîne de trois moniteurs de l'imprimante, touches modifiées, supprimées ou ajoutées, déplacement de la souris doublé).

## Bibliothèque MSG.DLL


Le fichier <b>DLL/MSG.PAS</b> est la bibliothèque OS/2 <b>MSG.DLL</b> des messages (liée à 00D80000h), avec ses 9 points d'entrée et leurs ordinaux d'origine. Elle lit les fichiers de messages d'OS/2 au format MKMSGF (index de mots ou de doubles mots, types E, W, I, H, P), cherche le fichier dans le chemin indiqué, le répertoire courant, DPATH, C:\ et C:\OS2\SYSTEM, garde les fichiers ouverts jusqu'à DosCloseMessageFile et consulte d'abord un segment de messages en mémoire s'il est fourni. Les principaux messages système (OSO001.MSG) y sont intégrés. Les fonctions de messages de DOSCALLS.DLL (DosGetMessage, DosInsertMessage, DosPutMessage, DosQueryMessageCP...) lui sont transmises.

<table>
	<tr><th>Fonction</th><th>Ordinal</th><th>Description</th></tr>
	<tr><td>Dos16PutMessage, DosPutMessage (Dos32PutMessage)</td><td>1, 5</td><td>Écrire un message dans un fichier ou à l'écran (lignes coupées entre les mots à 80 colonnes).</td></tr>
	<tr><td>Dos16TrueGetMessage, DosTrueGetMessage (Dos32TrueGetMessage)</td><td>2, 6</td><td>Lire un message (préfixe « SYS0002: » des erreurs et avertissements, %0 sans fin de ligne) et y insérer les variables %1 à %9 ; message d'erreur SYS0317, SYS0318 ou SYS0319 si le message ou le fichier est introuvable.</td></tr>
	<tr><td>DosInsMessage, DosInsertMessage (Dos32InsertMessage)</td><td>3, 4</td><td>Insérer les variables %1 à %9 dans un message en mémoire.</td></tr>
	<tr><td>Dos16IQueryMessageCP, DosIQueryMessageCP (Dos32IQueryMessageCP)</td><td>7, 8</td><td>Pages de codes et langue d'un fichier de messages.</td></tr>
	<tr><td>DosCloseMessageFile (Dos32CloseMessageFile)</td><td>9</td><td>Fermer un fichier de messages gardé ouvert.</td></tr>
</table>

Les points d'entrée d'OS/2 1.x (Dos16*, DosInsMessage) rendent les longueurs dans un mot, ceux d'OS/2 2.x dans un double mot. Le programme <b>DLL/TESTMSG.PAS</b> vérifie ces fonctions (45 vérifications, avec des fichiers de messages qu'il fabrique sur le disque virtuel HPFS).

## Bibliothèque NAMPIPES.DLL


Le fichier <b>DLL/NAMPIPES.PAS</b> est la bibliothèque OS/2 <b>NAMPIPES.DLL</b> des tuyaux nommés (liée à 00DB0000h), avec ses 14 fonctions et leurs ordinaux d'origine. Elle gère les instances multiples d'un même nom (\PIPE\nom), les tuyaux d'octets et de messages (chaque message précédé d'un en-tête de 2 octets), l'accès entrant, sortant ou bidirectionnel, le mode bloquant et le mode de lecture propres à chaque bout, et les sémaphores attachées (système ou d'événement). Les handles des tuyaux sont ceux de DOSCALLS.DLL : DosOpen (client), DosRead, DosWrite et DosClose s'y appliquent, et les fonctions DosXxxNPipe d'OS/2 2.x de DOSCALLS.DLL lui sont transmises.

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>DosMakeNmPipe, DosConnectNmPipe, DosDisConnectNmPipe, DosWaitNmPipe</td><td>Création d'une instance (créée à l'écoute), attente d'un client, déconnexion, attente d'une instance libre.</td></tr>
	<tr><td>DosQNmPipeInfo, DosQNmPHandState, DosSetNmPHandState</td><td>Informations (PIPEINFO), état du handle, mode bloquant et mode de lecture (octets ou messages).</td></tr>
	<tr><td>DosPeekNmPipe, DosRawReadNmPipe, DosRawWriteNmPipe</td><td>Lecture sans retrait (AVAILDATA, état), lecture et écriture brutes (avec les en-têtes des messages).</td></tr>
	<tr><td>DosTransactNmPipe, DosCallNmPipe</td><td>Transaction sur un tuyau de messages bidirectionnel, appel (ouverture, transaction, fermeture).</td></tr>
	<tr><td>DosSetNmPipeSem, DosQNmPipeSemState</td><td>Sémaphore libérée quand des données arrivent, que de la place se libère ou que l'autre bout ferme ; état (PIPESEMSTATE).</td></tr>
</table>

Les processus s'exécutant un à la fois, une opération qui devrait attendre l'autre bout rend aussitôt une erreur (ERROR_NO_DATA, ERROR_PIPE_NOT_CONNECTED ou ERROR_SEM_TIMEOUT). Le programme <b>DLL/TESTNMP.PAS</b> vérifie ces fonctions (58 vérifications).

## Bibliothèque SESMGR.DLL


Le fichier <b>DLL/SESMGR.PAS</b> est le gestionnaire de sessions OS/2 <b>SESMGR.DLL</b> (lié à 00FA0000h), avec ses 41 points d'entrée et leurs ordinaux d'origine (1 DosSMSGDoPopup ... 41 DosRegisterNotification ; QhKeybdHandle et QhMouseHandle sont des données). La session 1 est celle de CMD.EXE. Une session démarrée au premier plan exécute aussitôt son programme sur un écran propre ; à sa fin, l'écran, le curseur et le clavier de la session d'origine sont rendus. Une session démarrée en arrière-plan attend d'être choisie pour s'exécuter.

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>DOSSTARTSESSION, DOSSELECTSESSION, DOSSETSESSION, DOSSTOPSESSION, Dos32StartSession, Dos32SelectSession, Dos32SetSession, Dos32StopSession</td><td>Démarrage (STARTDATA : session enfant ou indépendante, premier plan ou arrière-plan, type, PgmControl dont SSF_CONTROL_NOAUTOCLOSE, ObjectBuffer), choix, réglage (sélectionnable, liée) et arrêt des sessions enfants.</td></tr>
	<tr><td>DosSMInitialize, DosSMStart, DosSMSwitch, DosSMTerminate, DosSMGetStatus, DosSMSetSessionType, DosSMParentSwitch, DosSetMNLockTime, DosGetTimes</td><td>Interpréteur propriétaire du gestionnaire : sessions de premier niveau, bascule, fin, état des sessions, type, retour au parent, durée minimale au premier plan.</td></tr>
	<tr><td>DosSMGetAppReq, DosSMServeAppReq, DosSMDoAppReq</td><td>Demandes des applications : tant qu'un interpréteur est propriétaire, les DosStartSession, DosSelectSession, DosSetSession et DosStopSession des autres processus lui sont confiés.</td></tr>
	<tr><td>DosSMSetTitle, DosSMPause, DosSMRealPrtSc, DosSMPMPresent</td><td>Titre de la session, pause (Ctrl+Verr num), impression de l'écran, présence de Presentation Manager (absent).</td></tr>
	<tr><td>DosSMSGDoPopup, DosSMSGEndPopup, DosScrLock, DosScrUnlock, DosSavRedrawWait, DosSavRedrawUndo, DosModeWait, DosModeUndo</td><td>Fenêtres surgissantes, verrou de l'écran et processus légers de sauvegarde et de retraçage (VIOCALLS.DLL).</td></tr>
	<tr><td>DOSSMREGISTERDD, DosSMOpenDD, DosSMNotifyDD, DosSMNotifyDD2, DosSMHDEInit, DosSMSysInit, DosRegisterNotification</td><td>Pilotes avertis des changements de session (KBD$ : KbdSwitchFgnd), HARDERR, DLL appelées à chaque démarrage, fin, passage au premier plan ou changement de titre.</td></tr>
</table>

Le programme <b>DLL/TESTSES.PAS</b> vérifie ces fonctions (59 vérifications ; ses sessions enfants exécutent TESTSES lui-même).

## Bibliothèque QUECALLS.DLL


Le fichier <b>DLL/QUECALLS.PAS</b> est la bibliothèque OS/2 <b>QUECALLS.DLL</b> des files d'attente (liée à 00E70000h), avec ses 16 fonctions et leurs ordinaux d'origine : les 8 points d'entrée d'OS/2 1.x (1 DosReadQueue ... 8 DosCreateQueue) et leurs équivalents 32 bits (9 Dos32ReadQueue ... 16 Dos32CreateQueue). Le processus qui crée une file (\QUEUES\nom) en est le propriétaire et le seul à la lire ; les autres l'ouvrent pour y écrire. Les éléments (code de requête, longueur, adresse des données, priorité) sont lus selon l'ordre de la file : FIFO, LIFO ou par priorités (15 la plus haute). DosPeekQueue rend un code d'élément que DosReadQueue peut lire ensuite ; une sémaphore (1.x : DosSemClear, 2.x : DosPostEventSem) est signalée à chaque élément ajouté. Les points d'entrée 1.x rendent QUEUERESULT (deux mots), ceux de 2.x REQUESTDATA (deux doubles mots). SESMGR.DLL y écrit la fin des sessions enfants (TermQ).

Le programme <b>DLL/TESTQUE.PAS</b> vérifie ces fonctions (31 vérifications, avec un écrivain d'un autre processus et la file de fin d'une session).

## Bibliothèque SPOOLCP.DLL


Le fichier <b>DLL/SPOOLCP.PAS</b> est la bibliothèque OS/2 <b>SPOOLCP.DLL</b>, le commutateur de polices des imprimantes (liée à 00EA0000h), avec ses 5 fonctions et leurs ordinaux d'origine. Pour chaque imprimante (PRN, LPT1 à LPT3), elle connaît les polices résidentes et celles d'un fichier de polices, et pour chaque fichier ouvert vers l'imprimante (handle du port ou fichier de spoule) la page de codes et la police actives. Activer une police écrit sur ce handle la séquence de commande qui la choisit, précédée la première fois des données à télécharger dans l'imprimante.

<table>
	<tr><th>Fonction</th><th>Ordinal</th><th>Description</th></tr>
	<tr><td>DosPFSCloseUser</td><td>1</td><td>Le fichier est fermé : sa page de codes et sa police actives sont oubliées.</td></tr>
	<tr><td>DosPFSQueryAct</td><td>2</td><td>Page de codes et police actives d'un fichier.</td></tr>
	<tr><td>DosPFSInit</td><td>3</td><td>Installer le commutateur d'une imprimante : polices résidentes (HWFONTS) et fichier de polices.</td></tr>
	<tr><td>DosPFSActivate</td><td>4</td><td>Activer une page de codes et une police (téléchargement, puis séquence de choix).</td></tr>
	<tr><td>DosPFSVerifyFont</td><td>5</td><td>La page de codes et la police sont-elles disponibles ?</td></tr>
</table>

Le fichier de polices est un fichier texte propre à OS/2-0 (lignes TYPE, FONT et LOAD, octets en hexadécimal), et non le format .DCP d'IBM. Le programme <b>DLL/TESTPFS.PAS</b> vérifie ces fonctions (26 vérifications ; avec QEMU, <code>-parallel file:</code> recueille les séquences envoyées à LPT1).

## Bibliothèque RMINFO.DLL


Le fichier <b>DLL/RMINFO.PAS</b> est la bibliothèque OS/2 <b>RMINFO.DLL</b> du gestionnaire de ressources (Resource Manager, liée à 00800000h), avec ses 34 points d'entrée et leurs ordinaux d'origine (les fonctions _RMxxx sont les seconds points d'entrée des fonctions RMxxx). Elle tient l'arbre des pilotes, adaptateurs, périphériques détectés et ressources matérielles (ports d'entrée/sortie, interruptions, mémoire, DMA, minuteries) ; une ressource exclusive ne peut être allouée deux fois, une ressource partagée ou multiplexée peut l'être par plusieurs pilotes du même mode. Au chargement, l'arbre décrit le matériel géré par le noyau (pilote OS2KRNL : contrôleur d'interruptions, minuterie, horloge, clavier, souris, IDE, VGA, ports COM et LPT présents) avec leurs identificateurs PnP (PNP0303...).

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>RMCreateDriver, RMDestroyDriver</td><td>Inscription d'un pilote (DRIVERSTRUCT) ; sa destruction retire ses adaptateurs, périphériques et ressources.</td></tr>
	<tr><td>RMAllocResource, RMDeallocResource</td><td>Allocation (RESOURCESTRUCT : exclusive, partagée ou multiplexée) et libération des ressources.</td></tr>
	<tr><td>RMCreateAdapter, RMDestroyAdapter, RMCreateDetected, RMDestroyDetected</td><td>Adaptateurs (éventuellement imbriqués) et périphériques détectés, avec leurs ressources (AHRESOURCE).</td></tr>
	<tr><td>RMEnumNodes, RMGetNodeInfo, RMHandleToResourceHandleList, RMDevIDToHandleList</td><td>Énumération des nœuds, informations d'un nœud, ressources d'un nœud, recherche par identificateurs (HANDLELIST).</td></tr>
	<tr><td>RMConvertID</td><td>Identificateur EISA/PnP compressé ↔ texte (0303D041h ↔ PNP0303).</td></tr>
	<tr><td>RMGetSnoopLevel, RMSetSnoopLevel, RMSaveDetectedData, RMDeleteDetectedData</td><td>Niveau de détection du matériel ; sauvegarde des périphériques détectés (C:\RMDETECT.DAT).</td></tr>
</table>

Le programme <b>DLL/TESTRM.PAS</b> vérifie ces fonctions (37 vérifications ; <code>TESTRM LISTE</code> affiche l'arbre).

## Bibliothèque OS2SM.DLL


Le fichier <b>DLL/OS2SM.PAS</b> est la bibliothèque OS/2 <b>OS2SM.DLL</b> (liée à 00850000h), la partie « gestion des sessions » de l'interpréteur de Presentation Manager, avec ses 46 points d'entrée et leurs ordinaux d'origine (1 à 45 et la donnée SHELLWINDOW, ordinal 103). Elle tient la liste des tâches (switch list : structures SWCNTRL, SWENTRY et SWBLOCK) et s'appuie sur SESMGR.DLL : une entrée désigne une session, la choisir l'exécute. OS2SM s'inscrit auprès de SESMGR (DosRegisterNotification, point d'entrée interne OS2SMNOTIFY, ordinal 200) : chaque session démarrée reçoit une entrée, une session terminée quitte la liste et la session courante est suivie. OS/2-0 n'a pas Presentation Manager : les handles de fenêtres sont conservés tels quels et un programme PM (PROG_PM) est refusé.

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>WinInitSessionMgr</td><td>Le processus devient l'interpréteur propriétaire du gestionnaire de sessions (DosSMInitialize).</td></tr>
	<tr><td>WinAddSwitchEntry, WinCreateSwitchEntry, WinChangeSwitchEntry, WinSetSwEntry, WinQuerySwitchEntry, WinRemoveSwitchEntry, WinInitSwEntry, WinQuerySwitchHandle, WinQuerySwitchList</td><td>Entrées de la liste des tâches (HSWITCH : indice et génération ; un handle périmé est refusé).</td></tr>
	<tr><td>WinSwitchToProgram, WinSwitchToProgram2, WinSwitchToTaskManager, WinSetFgndWindow, WinProcessHotKey</td><td>Passage d'un programme à l'autre (DosSMSwitch ; Ctrl+Échap, Alt+Échap et Alt+Tab).</td></tr>
	<tr><td>SheStartProgram, SheStartLongProgram, WinInstStartApp, WinExecProgram</td><td>Démarrage d'un programme dans une session (STARTDATA, PROGDETAILS) ou dans la session courante (DosExecPgm).</td></tr>
	<tr><td>WinEndProgram, WinStopProgram, WinEndWindowSession, WinTerminateApp, WinInitSession, WinEndSession</td><td>Fin d'un programme ou d'une session et de ses entrées.</td></tr>
	<tr><td>WinQueryTaskTitle, WinQuerySessionTitle, WinSetTitle, WinQueryTaskSizePos, WinQueryExtIdFocus, WinSetExtIdFocus</td><td>Titres, taille et position (SWP) des tâches ; focus du clavier étendu.</td></tr>
	<tr><td>SheInitializeIniFile, StartSystemExecutables, ShlLoadPublicFonts, ShlUnloadPublicFonts, WinSave</td><td>Fichier de l'interpréteur C:\OS2SM.INI (lignes RUN= et FONT=, section [Bureau]).</td></tr>
	<tr><td>SheSystemShutdown, WinNoShutdown</td><td>Arrêt du système (bureau sauvé, tampons vidés), qui peut être empêché.</td></tr>
	<tr><td>WinStpRegister, WinSwitchProgramRegister, WinCplRegister, WinPMFileRegister, LPFNSHELLWNDPROC, LPFNICONWNDPROC, FNBADAPPDLGPROC</td><td>Inscriptions de fenêtres et de modules ; procédures de fenêtre de l'interpréteur.</td></tr>
</table>

Le programme <b>DLL/TESTSM.PAS</b> vérifie ces fonctions (62 vérifications ; les sessions exécutent <code>TESTSM KID titre</code>).

## Bibliothèque HELPMGR.DLL


Le fichier <b>DLL/HELPMGR.PAS</b> est la bibliothèque OS/2 <b>HELPMGR.DLL</b> (liée à 00880000h), le gestionnaire d'aide IPF (Information Presentation Facility), avec ses 6 points d'entrée et leurs ordinaux d'origine (51 à 56, ceux qu'importent les programmes d'OS/2 comme l'installation d'IBM Works). Une application crée une instance d'aide à partir d'une structure HELPINIT (titre, tutoriel, bibliothèques .HLP, table d'aide), puis l'associe à ses fenêtres cadres. Les bibliothèques sont cherchées telles quelles, dans le répertoire courant, dans la variable HELP (<code>SET HELP=D:\AIDE;</code> dans le CONFIG.SYS du CD-ROM) puis dans C:\ ; un fichier .HLP commence par la signature HSP. OS/2-0 n'a pas Presentation Manager : les handles de fenêtres sont conservés tels quels.

<table>
	<tr><th>Fonction</th><th>Rôle</th></tr>
	<tr><td>WinCreateHelpInstance</td><td>Créer une instance d'aide (HELPINIT ; erreur dans ulReturnCode : HMERR_OPEN_LIB_FILE, HMERR_INVALID_LIB_FILE, HMERR_HELPTABLE_UNDEFINE, HMERR_NO_MEMORY).</td></tr>
	<tr><td>WinDestroyHelpInstance</td><td>Détruire une instance (ses associations sont retirées).</td></tr>
	<tr><td>WinAssociateHelpInstance, WinQueryHelpInstance</td><td>Associer une instance à une fenêtre cadre (instance nulle : retirer l'association) ; instance d'une fenêtre.</td></tr>
	<tr><td>WinCreateHelpTable, WinLoadHelpTable</td><td>Remplacer la table d'aide d'une instance : HELPTABLE et HELPSUBTABLE en mémoire (copiées), ou ressources RT_HELPTABLE et RT_HELPSUBTABLE d'un module (DosGetResource).</td></tr>
</table>

Deux points d'entrée internes à OS/2-0 donnent ce qu'IPF ferait à la touche F1 : HMQUERYPANELID (ordinal 100 : panneau d'aide d'une fenêtre selon la table d'aide) et HMQUERYINSTANCEINFO (ordinal 101). Le programme <b>DLL/TESTHLP.PAS</b> vérifie ces fonctions (29 vérifications ; OS2PC ne produisant pas de ressources, le module de WinLoadHelpTable est une image PE construite en mémoire).

## Bibliothèque LIBUNI.DLL


Le fichier <b>DLL/LIBUNI.PAS</b> est la bibliothèque OS/2 <b>LIBUNI.DLL</b> (liée à 00900000h), les services Unicode et de locales (ULS, Universal Language Support), avec ses 78 points d'entrée et leurs ordinaux d'origine. Les chaînes sont en UniChar (UCS-2) ; les tables des caractères (attributs, majuscules et minuscules, valeurs numériques, classes bidirectionnelles, décompositions canoniques) couvrent le plan multilingue de base et sont générées à partir de la base Unicode 15.1. Douze locales sont fournies : C, POSIX, UNIVERSAL, en_US, en_GB, fr_FR, fr_CA, de_DE, es_ES, it_IT, nl_NL et pt_BR (jours, mois, formats des dates et des heures, nombres, monnaie, noms des langues et des pays) ; le nom vide désigne la locale par défaut (variables LC_ALL, LC_xxx, LANG, puis la fonction Locale).

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>UniCreateLocaleObject, UniFreeLocaleObject, UniQueryLocaleObject, UniLocaleStrToToken, UniLocaleTokenToStr, UniMapCtryToLocale, Locale</td><td>Objets locales (nom, jeton, code de pays ; catégories LC_*).</td></tr>
	<tr><td>UniQueryLocaleItem, UniQueryLocaleValue, UniQueryLocaleInfo, UniFreeLocaleInfo, UniFreeMem</td><td>Éléments des locales (136 LocaleItem), structure UniLconv.</td></tr>
	<tr><td>UniQueryAlpha... UniQueryXdigit, UniQueryChar, UniQueryAttr, UniCreateAttrObject, UniQueryCharAttr, UniScanForAttr, UniFreeAttrObject</td><td>Attributs des caractères (CT_*).</td></tr>
	<tr><td>UniQueryCharType, UniQueryCharTypeTable, UniQueryStringType, UniQueryNumericValue</td><td>Types UNICTYPE (classe, bidi, écriture, attributs étendus, pages de codes), valeur numérique.</td></tr>
	<tr><td>UniToupper, UniTolower, UniTransUpper, UniTransLower, UniStrupr, UniStrlwr</td><td>Majuscules et minuscules.</td></tr>
	<tr><td>UniStrcat... UniStrtok (21 fonctions)</td><td>Chaînes UniChar.</td></tr>
	<tr><td>UniStrcoll, UniStrxfrm, UniMakeKey, UniGetColval</td><td>Collation à trois niveaux (lettre, accent, casse).</td></tr>
	<tr><td>UniCreateTransformObject, UniTransformStr, UniFreeTransformObject, UniProcessUconv</td><td>Transformations (upper, lower, compose, decompose, hiragana, katakana, fullwidth, halfwidth) ; page de codes 437 ou 850 vers Unicode.</td></tr>
	<tr><td>UniStrtol, UniStrtoul, UniStrtod, UniStrftime, UniStrptime, UniStrfmon</td><td>Nombres, dates et heures, montants selon la locale.</td></tr>
	<tr><td>UniMakeUserLocale, UniSetUserLocaleItem, UniGetOverride, UniDeleteUserLocale, UniCompleteUserLocale, UniQueryLocaleList, UniQueryLanguageName, UniQueryCountryName</td><td>Locales de l'utilisateur (C:\USERLOC.INI), liste des locales, noms des langues et des pays.</td></tr>
</table>

UniMakeKey, UniGetColval, UniGetOverride, UniProcessUconv et Locale ne sont pas documentées par IBM : leur rôle est décrit dans le source. Le programme <b>DLL/TESTUNI.PAS</b> vérifie ces fonctions (107 vérifications).

## Bibliothèque W32GUI.DLL

<b>Nouveau.</b> Le fichier <b>DLL/W32GUI.PAS</b> est la bibliothèque <b>W32GUI.DLL</b> (base préférée 00800000h, relogée au besoin), qui donne aux programmes compilés par OS2PC les fonctions graphiques de Win32 qu'appelle le runtime des unités <b>Graph</b> (Turbo Pascal), <b>Graph3</b> (Turbo Pascal 3), <b>MSGraph</b> (QuickPascal) et WinGraph. Autrefois ces fonctions étaient demandées à DOSCALLS.DLL, où elles n'existaient pas : le programme s'arrêtait au chargement (SYS1804, LoadCursorA). OS2PC importe maintenant ces 40 fonctions de W32GUI.DLL quand le programme utilise une unité graphique (<code>ProgUsesGraph</code>), et le noyau cherche une importation de W32GUI.DLL dans la DLL avant ses propres exportations (<code>ResolveImport</code>, partie 13).

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>RegisterClassA, CreateWindowExA, DestroyWindow, ShowWindow, UpdateWindow, DefWindowProcA, GetClientRect, InvalidateRect, LoadCursorA</td><td>La fenêtre graphique : une fenêtre de Presentation Manager centrée, titrée « NOM.EXE - Graph », zone client de 640 × 480.</td></tr>
	<tr><td>PeekMessageA, GetMessageA, DispatchMessageA, TranslateMessage, PostQuitMessage</td><td>Les messages : touches frappées dans la fenêtre (touches spéciales en 0 puis code, comme ReadKey de Turbo Pascal), fermeture.</td></tr>
	<tr><td>GetDC, ReleaseDC, SelectObject, DeleteObject, GetStockObject, CreatePen, CreateSolidBrush, CreateFontA, SetBkMode, SetTextColor, SetBkColor</td><td>Contexte de dessin, stylos, brosses, couleurs.</td></tr>
	<tr><td>SetPixel, GetPixel, MoveToEx, LineTo, Polyline, Polygon, Rectangle, FillRect, PatBlt, Ellipse, Arc, Pie, FloodFill</td><td>Le dessin, dans une image de 640 × 480 octets (palette de 16 couleurs commune).</td></tr>
	<tr><td>TextOutA, GetTextExtentPoint32A</td><td>Le texte (police 8 × 8 dans l'image).</td></tr>
</table>

Le dessin se fait dans une image en mémoire (DosAllocMem) ; un fil de Presentation Manager crée la fenêtre et, toutes les 30 ms, recopie par GpiDrawBits la partie modifiée. Le fil du programme, qui dessine, est rendu préemptible (<code>KrnTaskCtl 37</code>) pour ne pas bloquer le bureau. Huit programmes graphiques peuvent être ouverts à la fois ; un programme peut fermer sa fenêtre (CloseGraph) puis en ouvrir une autre. Essai : voir [Construction](Construction#os2pc--sane-exitvaleur-routines-en-paramètre-h-newstr-et-unités-graphiques-corrigé).

<img width="640" height="480" alt="OS2-Zero : programme Uses Graph dans sa fenêtre W32GUI.DLL" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS2PC_GRAPH.png" />

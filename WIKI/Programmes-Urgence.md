Le dossier **Urgence** du bureau regroupe les outils de mesure et de sécurité en cas d'urgence. Il contient le **Compteur Geiger**.

**Sur cette page :**

- [Le dossier Urgence](#le-dossier-urgence)
- [Urgence : Compteur Geiger (APPS/GEIGER.PAS)](#urgence--compteur-geiger-appsgeigerpas)

## Le dossier Urgence


Le dossier <b>Urgence</b> est un dossier du bureau (Workplace Shell, <code>PMSHELL.PAS</code>, objet <code>OB_URGENCE</code>, vue <code>VK_URGENCE</code>), affiché quand <code>C:\GEIGER.EXE</code> existe. Il s'ouvre par un double clic ou Entrée, comme les autres dossiers ; son nom est traduit dans les langues du bureau.

<img width="640" height="480" alt="OS2-Zero : le dossier Urgence du bureau avec le Compteur Geiger" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/URGENCE.png" />

## Urgence : Compteur Geiger (APPS/GEIGER.PAS)


Le <b>Compteur Geiger</b> (GEIGER.EXE) lit un compteur de rayonnement de la famille <b>GQ GMC</b> de GQ Electronics (<b>GMC-300E</b>, 300E+, 300S, 320, 320+, <b>GMC-500+</b>, 500, 510, 600, 600+, <b>GMC-600 PRO</b>, 800...) relié par <b>USB</b> ou par un <b>port série</b>, et montre le débit de dose sur un grand cadran gradué en <b>échelle des dangers</b>. C'est une application de Presentation Manager d'un seul fichier source, compilée par OS2PC, avec le look &amp; feel d'OS/2 Warp 3 (menus <b>Fichier</b>, <b>Appareil</b>, <b>Affichage</b>, <b>Outils</b>, <b>Aide</b>).

<img width="640" height="480" alt="OS2-Zero : Compteur Geiger, démonstration du fond naturel (0,130 µSv/h, niveau Normal)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GEIGER.png" />

<ul>
	<li><b>La fenêtre</b> (632 × 420) : en haut l'appareil et sa liaison (modèle, micrologiciel, port, vitesse) et le témoin d'alarme ; <b>à gauche l'échelle des dangers</b>, onze repères de 0,1 µSv/h à 10 Sv/h avec un petit dessin, la valeur et le texte (fond naturel courant ou élevé, critère OIL3 de l'AIEA pour les aliments, avion en croisière, public en 100 h, OIL2 relogement, OIL1 évacuation, travailleur par an en 2 h, 1 Sv en 10 heures, mal des rayons, DL50) ; la ligne du niveau atteint est mise en évidence ; <b>au centre le cadran</b> logarithmique de 0,01 µSv/h à 10 Sv/h (neuf décades sur 240°), anneau coloré des sept zones, aiguille amortie, repère du maximum ; <b>à droite</b> l'afficheur à sept segments (débit, CPM, CPS), le niveau de danger et sa consigne, les moyennes glissantes 1 min, 10 min et 1 h, le maximum, la dose cumulée et la durée ; <b>en bas</b> l'historique (5 min, 1 h ou 24 h, échelle logarithmique ou linéaire, bandes des zones et seuil d'alarme).</li>
	<li><b>Échelle des dangers</b> (débit de dose ambiant) : moins de 0,3 µSv/h Normal (fond naturel) ; 0,3 à 1 Légèrement élevé ; 1 à 10 Élevé (limiter le temps de séjour) ; 10 à 100 Très élevé (quitter les lieux) ; 100 à 1 000 Dangereux (s'éloigner, s'abriter ; OIL2 de l'AIEA) ; 1 à 100 mSv/h Très dangereux (évacuer ; OIL1) ; 100 mSv/h et plus Danger de mort. Les repères viennent de l'UNSCEAR, de la CIPR (103 et 132) et des critères d'intervention de l'AIEA ; <b>Aide → Échelle des dangers</b> les explique avec des doses ponctuelles (radiographie, scanner, vol transatlantique).</li>
	<li><b>Protocole</b> : celui des compteurs GQ (GQ-RFC1201 et GQ-RFC1801) : <code>GETVER</code>, <code>GETCPM</code>, <code>GETCPS</code> (2 ou 4 octets selon le modèle), battement <code>HEARTBEAT1</code>, <code>GETSERIAL</code>, <code>GETVOLT</code>, <code>GETDATETIME</code> / <code>SETDATETIME</code>, <code>GETTEMP</code>, <code>GETGYRO</code>, <code>GETCFG</code>, lecture de l'historique de l'appareil par <code>SPIR</code> (avec la correction du défaut connu du micrologiciel 1.18 et 1.21 du 500+). Le facteur de conversion CPM → µSv/h dépend du tube (154 pour le M4011 des 300/320/500, 348 pour le LND 7317 des 600, 153,8 pour le 800) et reste réglable ; le point d'étalonnage lu dans la configuration de l'appareil est proposé.</li>
	<li><b>Liaisons</b> (<b>Appareil → Connexion</b>, ou <b>Détecter</b>, F5 : USB puis COM2, COM3, COM4) : <b>USB direct</b>, par le propre pilote de l'application pour les convertisseurs USB-série <b>WCH CH340/CH341</b> (la puce des GMC), <b>FTDI FT232</b> et <b>Silicon Labs CP210x</b>, sur la couche USB de <code>GAMEPAD.DLL</code> (contrôleurs EHCI et xHCI) ; <b>port série</b> COM2, COM3 ou COM4 (UART 16550 ; c'est le chemin de VirtualBox et de QEMU, où le port de l'appareil sur l'hôte est relié à un COM de la machine virtuelle) ; COM1, la console série du noyau, est proposé avec un avertissement. Vitesse 115 200 ou 57 600 bauds détectée. Lecture par interrogation chaque seconde ou par battement.</li>
	<li><b>Démonstration</b> (sans appareil) : trois scénarios simulés (tirage de Poisson) : fond naturel, source qui s'approche puis s'éloigne, incident grave.</li>
	<li><b>Alarmes</b> (<b>Outils → Alarmes</b>) : seuil de débit et seuil de dose cumulée, signal sonore (MDM.DLL), témoin clignotant, journal des événements ; Échap acquitte. Option : clics des impulsions.</li>
	<li><b>Enregistrement</b> : journal CSV (date, heure, CPS, CPM, µSv/h, dose), export du graphe ou de tout le tableau de bord en BMP, copie des mesures dans le presse-papiers (Ctrl+C) ; <b>Appareil → Informations</b> (modèle, numéro de série, pile, horloge, température, gyroscope, configuration), <b>Mettre à l'heure</b>, <b>Lire l'historique</b>. Réglages dans <code>GEIGER.INI</code>.</li>
	<li><b>Ligne de commande</b> : <code>GEIGER [/DEMO] [/COM2|/COM3|/COM4|/COM1] [/USB] [/TEST]</code> ; <code>/TEST</code> fait les essais sans fenêtre, sortie sur COM1 (conversions, décodage des réponses, niveaux, statistiques, ligne CSV, pilotes USB).</li>
	<li><b>Mise en garde</b> : un compteur Geiger compte des impulsions ; le débit en µSv/h est une estimation pour le rayonnement gamma. En situation réelle, suivre les consignes des autorités.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GEIGER_DANGER.png" width="400" alt="Compteur Geiger : incident grave simulé, alarme"><br><i>Démonstration « incident grave » : 15 mSv/h, Très dangereux, alarme</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GEIGER_GRAPHE.png" width="400" alt="Compteur Geiger : source qui s'approche"><br><i>Démonstration « source qui s'approche » : historique en bandes de danger</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GEIGER_ECHELLE.png" width="400" alt="Compteur Geiger : Aide, échelle des dangers"><br><i>Aide → Échelle des dangers : zones, conduite et repères</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GEIGER_MENU.png" width="400" alt="Compteur Geiger : menu Appareil"><br><i>Menu Appareil : connexion, détection, informations, historique, démonstrations</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GEIGER_CONNEXION.png" width="400" alt="Compteur Geiger : boîte Connexion"><br><i>Connexion : USB, COM2 à COM4, vitesse, modèle, lecture</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GEIGER_APPAREIL.png" width="400" alt="Compteur Geiger : informations sur l'appareil"><br><i>Informations sur l'appareil (essai : un GMC-500+ simulé sur le COM2 de QEMU)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GEIGER_USB.png" width="400" alt="Compteur Geiger : liaison USB FTDI"><br><i>Liaison USB par un convertisseur FTDI FT232 (essai : convertisseur USB-série de QEMU et appareil simulé)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GEIGER_AIDE.png" width="400" alt="Compteur Geiger : aide"><br><i>Aide → Utilisation</i></td>
	</tr>
</table>

Les captures avec un appareil ont été faites dans QEMU avec un compteur GMC simulé (un petit programme de l'hôte qui répond au protocole GQ) branché sur le COM2 ou sur le convertisseur USB-série FTDI émulé par QEMU ; aucun vrai compteur n'a été branché pendant les essais.


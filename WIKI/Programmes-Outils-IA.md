Le dossier **Outils IA** du bureau regroupe Python 3, le Résumé automatique et l'Agent conversationnel.

## Outils IA : Python 3, Résumé automatique (Sumy) et Agent conversationnel


Le dossier <b>Outils IA</b> du bureau (créé s'il contient au moins un des trois programmes) regroupe trois outils d'intelligence artificielle et de traitement de la langue, chacun en un seul fichier source compilé par OS2PC :

<img width="640" height="480" alt="OS2-Zero : le dossier Outils IA du bureau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OUTILSIA.png" />

<ul>
	<li><b>Python 3</b> (PYTHON3.EXE, icône bleue et jaune) : <code>PYTHON3.PAS</code> du dépôt <b>DEV-COOLS</b> (compilateur Python vers le bytecode de CPython 3.8, machine virtuelle, invite interactive, bibliothèque standard figée), porté vers OS/2 et compilé par <code>OS2PC -COS2LX</code> : un exécutable <b>LX</b> d'OS/2 2.x/Warp qui n'importe que DOSCALLS.DLL, par ordinal, et tourne donc aussi sur un OS/2 d'origine. Un double-clic sur son icône ouvre l'invite interactive (<code>&gt;&gt;&gt;</code>) dans une <b>fenêtre OS/2</b> titrée « Python 3 » (texte gris sur fond noir, bouclier VIO), comme le fait le Workplace Shell d'OS/2 pour un programme en mode texte ; le clavier va à cette fenêtre et non plus aux autres programmes du bureau.</li>
	<li><b>Résumé automatique (Sumy)</b> (SUMY.EXE, icône d'une page surlignée et de sa fiche) : <code>SUMY.PAS</code> du dépôt <b>OCR-0</b> (clone de la commande sumy) devenu une vraie application du Presentation Manager : un petit traitement de texte en mode Mise en page dans l'esprit de WorDium (WYSIWYG : pages A4 avec ombre et marges, règle en centimètres, titres détectés, zoom de 75 à 200 %), qui ouvre les fichiers texte (UTF-8, UTF-16 ou page 850) et en produit le résumé dans un volet (en bas ou à droite), avec les phrases retenues surlignées dans le document ; enregistrement du résumé et export HTML. Les algorithmes de la commande d'origine sont repris tels quels (LexRank, TextRank, LSA, Luhn, Edmundson, SumBasic, KL-Sum, Réduction, hasard), avec la langue détectée ou choisie (anglais, français, allemand, espagnol, italien, portugais, néerlandais, tchèque, slovaque), la longueur du résumé en phrases ou en pourcentage, et les mêmes phrases que la commande sumy.</li>
	<li><b>Agent conversationnel</b> (AGENTIA.EXE, icône de deux bulles de dialogue) : un grand modèle de langage (LLM) au format <b>GGUF</b> exécuté dans OS2-Zero, sans serveur ni carte graphique, avec le téléchargement des modèles depuis <b>Hugging Face</b>. Il est décrit ci-dessous.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SUMY1.png" width="400" alt="Sumy : document et résumé"><br><i>Sumy : le document, les phrases retenues surlignées et le volet du résumé</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SUMY2.png" width="400" alt="Sumy : menu Résumé"><br><i>Menu Résumé : les neuf algorithmes de sumy</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SUMY3.png" width="400" alt="Sumy : ouvrir un fichier"><br><i>Ouvrir un fichier texte</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SUMY4.png" width="400" alt="Sumy : résumé à droite"><br><i>Résumé à droite ; un clic sur une phrase la retrouve dans le document</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PYTHON3.png" width="400" alt="Python 3 dans une fenêtre OS/2"><br><i>Python 3 dans une fenêtre OS/2</i></td>
		<td></td>
	</tr>
</table>

<b>L'Agent conversationnel (APPS/AGENTIA.PAS)</b> reprend le moteur de <b>LLAMA-CLI.PAS</b> du dépôt <b>VIE</b> (clone Pascal de la commande llama-cli de llama.cpp) : lecture des fichiers GGUF, quantifications Q4_0 à Q8_0 et K-quants (Q2_K à Q6_K), IQ4, vocabulaires SPM, BPE et WPM, architectures Llama, Qwen2, Phi-3, Gemma, SmolLM..., passe avant avec cache KV, RoPE et YaRN, échantillonnage (pénalités, DRY, Top-K, Top-P, Min-P, XTC, température, Mirostat) et modèles de conversation (chatml, llama3, phi3, gemma...). Le moteur est gardé tel quel, après la résolution des branches conditionnelles ; la console et la ligne de commande sont remplacées par une fenêtre du Presentation Manager à l'apparence de Warp 3 :

<img width="640" height="480" alt="OS2-Zero : l'Agent conversationnel répond avec SmolLM2 135M" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AGENTIA.png" />

<ul>
	<li>menus déroulants <b>Fichier</b> (Nouvelle conversation, Enregistrer la conversation, Quitter), <b>Édition</b> (Copier la dernière réponse, Copier toute la conversation, Coller dans le message, Effacer le message), <b>Modèle</b> (Ouvrir un modèle, Télécharger depuis Hugging Face, Décharger le modèle, Informations sur le modèle), <b>Options</b> (Paramètres de génération, Invite système, Date et heure automatiques, Journal du moteur) et <b>Aide</b>, avec mnémoniques, raccourcis et choix grisés ;</li>
	<li>en haut, le modèle chargé (nom, architecture, taille des poids, contexte) ;</li>
	<li>la conversation (Vous / Agent), écrite jeton par jeton pendant la génération, avec le gras (<code>**...**</code>), le code (<code>`...`</code>) et les titres du Markdown produit par les modèles, et une barre de défilement ;</li>
	<li>la zone de saisie de plusieurs lignes (Entrée envoie, Maj+Entrée ajoute une ligne, flèche haut rappelle le dernier message), les boutons <b>Envoyer</b> et <b>Arrêter</b> (ou Échap) ;</li>
	<li>la ligne d'état : étape en cours, barre de progression (chargement, lecture de la question, téléchargement), occupation du contexte, vitesse en jetons par seconde.</li>
</ul>

<b>Modèle → Télécharger depuis Hugging Face</b> propose des modèles adaptés (SmolLM2 135M et 360M Instruct, Qwen2.5 0.5B Instruct) ou n'importe quel dépôt <code>utilisateur/modèle</code> ; <b>Lister les fichiers</b> interroge l'API de Hugging Face (<code>api/models/.../tree/main</code>) et donne les fichiers GGUF du dépôt avec leur taille (Q4_K_M est proposé) ; <b>Télécharger</b> copie le fichier dans <code>C:\MODELES</code> (avec ses parties s'il est fractionné) en montrant la progression, puis le charge. Le client HTTPS est écrit sur TCPIP32.DLL et TLS32.DLL : proxy (<code>SET HTTPS_PROXY=hôte:port</code>, tunnel CONNECT), redirections vers le CDN, transfert par morceaux, reprise d'un téléchargement coupé (<code>Range</code>) ; un dépôt privé se lit avec <code>SET HF_TOKEN=jeton</code>, envoyé à huggingface.co seulement.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AGENTIA_HF.png" width="400" alt="Agent conversationnel : Télécharger depuis Hugging Face"><br><i>Télécharger depuis Hugging Face : modèles suggérés et fichiers GGUF du dépôt</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AGENTIA_DL.png" width="400" alt="Agent conversationnel : téléchargement en cours"><br><i>Le téléchargement en cours dans la ligne d'état</i></td>
	</tr>
</table>

Le calcul se fait dans un fil d'exécution à part (DosCreateThread) : les programmes du Presentation Manager ne sont pas préemptés, ce fil rend donc la main au bureau toutes les 20 ms environ (dans les produits matriciels et la lecture du fichier GGUF) et l'interface reste utilisable pendant qu'un jeton est calculé. Les deux fils se parlent par des variables simples (commande, état, anneau du texte de la réponse déjà converti d'UTF-8 en page de code 850) ; seul le fil de calcul utilise les AnsiString, dont les temporaires sont communs à tout le programme dans le runtime d'OS2PC. Les erreurs du moteur (<code>Fatal</code>) lèvent une exception rattrapée par ce fil au lieu de terminer le programme. Les réglages (dernier modèle, dossier, paramètres, invite système) sont gardés dans <code>C:\AGENTIA.INI</code> et le dernier modèle est rechargé au démarrage ; <code>AGENTIA fichier.gguf</code> charge un modèle donné.

Pour le portage, OS2PC suit maintenant la sémantique de Free Pascal dans les sources en <code>{$MODE OBJFPC}</code> : commentaires entre accolades imbriqués, nom de la fonction lu comme son résultat, copie des champs gérés (AnsiString, tableaux dynamiques) des enregistrements et des tableaux, <code>CompareByte</code> et conversions <code>Single(...)</code> ; DOSCALLS.DLL garde jusqu'à 2 048 objets de mémoire (les modèles en demandent beaucoup).

<b>Corrigé (Sumy, OS2PC).</b> Les lettres accentuées de U+0100 à U+017F (ā, č, ě, ł, ő, ř, š, ž...) étaient remplacées par la lettre voisine de la table de translittération, par un défaut d'OS2PC sur les constantes chaînes indexées. Sumy est recompilé avec le compilateur corrigé. Voir [Construction](Construction#os2pc--constante-chaîne-indexée-nomi-corrigé).


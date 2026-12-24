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

<b>Nouveau (demande 167) : Python 3 deux fois plus rapide, avec l'optimiseur d'OS2PC.</b> PYTHON3.PAS est maintenant compilé avec <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> (voir [Construction](Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau)), entouré de <code>{$IFDEF OS2PC}</code> : la version Free Pascal pour Linux ne le voit pas et donne la même sortie qu'avant. La directive est placée avant la clause <code>Uses</code>, si bien que la couche d'exécution LXRT qu'OS2PC ajoute aux programmes LX (tas, fichiers, console sur les fonctions Dos*) est optimisée elle aussi. Les petites routines appelées sans arrêt reçoivent leurs paramètres en registres (<code>Register</code>) : <code>IsK</code>, <code>IsIterObj</code>, <code>InitObj</code>, <code>AllocObjMem</code>, <code>GcAddRoot</code>, <code>TypeIsSub</code>, <code>NewTuple</code>, <code>AllocTuple</code>, <code>LookupTypeO</code>, <code>DictGetO</code>, <code>ReleaseFrame</code>, <code>StrHash</code>, <code>IterNext</code>, <code>SelfDict</code>, <code>SelfList</code>, et dans le compilateur Python <code>IsIdChar</code>, <code>IsIdStart</code>, <code>NewNode</code>, <code>ParseBinLevel</code>, <code>Emit</code>, <code>StackEffect</code>, <code>SwapOp</code>. Le relevé de l'adresse d'exécution (moniteur de QEMU) a montré deux autres points chauds, corrigés eux aussi :
<ul>
	<li>OS2PC compile un <code>Case</code> en une suite de comparaisons, dans l'ordre du source. Dans la boucle d'évaluation (<code>ExecLoop</code>), <code>LOAD_FAST</code> venait en 78<sup>e</sup> position, <code>LOAD_CONST</code> en 75<sup>e</sup>, <code>JUMP_ABSOLUTE</code> en 105<sup>e</sup> : il fallait en moyenne 70 comparaisons pour atteindre le code d'une instruction. Les 50 codes les plus fréquents (variables locales, constantes, globales, attributs, appels, comparaisons, sauts, arithmétique) sont maintenant en tête : 11 comparaisons en moyenne sur le banc. Le contenu des branches ne change pas (Free Pascal, qui fait une table de sauts, n'est pas touché par cet ordre).</li>
	<li>Chaque allocation du runtime demande un bloc mis à zéro : la couche LXRT le faisait par un appel de procédure par mot de 4 octets (<code>LxrZero</code>, <code>LxrMove</code>), environ 29 % du temps du programme avec <code>HeapAlloc</code> et <code>HeapFree</code>. Elles écrivent maintenant directement par pointeur (TOOLS/OS2PC.PAS, constante <code>LX_RT_LINES</code>).</li>
</ul>

En posant <code>Register</code>, un défaut d'OS2PC est apparu et a été corrigé : dans un programme qui emploie des AnsiString ou des tableaux dynamiques, le prologue d'une routine <code>Register</code> effaçait ses propres paramètres (voir [Construction](Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau)). PYTHON3.EXE passe de 9 363 460 à 9 225 888 octets (−1,5 %, avant la compression OS2Z, avec l'OS2PC qui tronque les affectations aux <code>String[n]</code>).

Mesures dans OS2-Zero sous QEMU en mode déterministe (<code>-icount shift=1</code> : le temps de l'invité ne dépend pas de la charge de l'ordinateur hôte), CD en direct, l'ancien et le nouvel interpréteur lancés tour à tour dans le même système sur un script de dix essais, trois tours chacun ; les trois tours donnent le même temps à 10 ms près. Le temps est lu par <code>os.times()[4]</code> (compteur du système, au centième de seconde). La colonne « Directive seule » est le même source avec la seule directive, « + ordre du Case » ajoute <code>Register</code> et le nouvel ordre des branches (avec l'ancienne couche LXRT) :

<table>
<tr><th>Essai (BENCH.PY)</th><th>Avant</th><th>Directive seule</th><th>+ ordre du Case</th><th>Après (tout)</th><th>Écart</th></tr>
<tr><td>Boucle arithmétique (150 000 tours de <code>while</code>, entiers et réels)</td><td>4 120 ms</td><td>3 680 ms</td><td>1 929 ms</td><td>1 920 ms</td><td><b>−53 %</b></td></tr>
<tr><td>Fonction récursive <code>fib(24)</code></td><td>1 870 ms</td><td>1 670 ms</td><td>840 ms</td><td>839 ms</td><td><b>−55 %</b></td></tr>
<tr><td>Listes et dictionnaires (40 000 <code>append</code>, comptage, <code>sorted</code> d'items, ensemble)</td><td>5 009 ms</td><td>4 030 ms</td><td>3 459 ms</td><td>3 070 ms</td><td><b>−39 %</b></td></tr>
<tr><td>Chaînes (formatage <code>%</code>, <code>join</code>, <code>upper</code>, <code>split</code>, <code>replace</code>, <code>format</code>)</td><td>11 079 ms</td><td>7 569 ms</td><td>7 520 ms</td><td>3 259 ms</td><td><b>−71 %</b></td></tr>
<tr><td>Grands entiers (1500!, 2**4000, <code>pow</code> modulaire, PGCD)</td><td>1 149 ms</td><td>1 060 ms</td><td>1 039 ms</td><td>980 ms</td><td><b>−15 %</b></td></tr>
<tr><td>Tri de 20 000 entiers, de chaînes et de tuples avec <code>key</code></td><td>3 370 ms</td><td>2 779 ms</td><td>2 560 ms</td><td>2 419 ms</td><td><b>−28 %</b></td></tr>
<tr><td>Compréhensions de listes, de dictionnaires et d'ensembles, générateur</td><td>7 189 ms</td><td>6 509 ms</td><td>3 389 ms</td><td>3 319 ms</td><td><b>−54 %</b></td></tr>
<tr><td>Classes : méthodes, <code>__mul__</code>, <code>__slots__</code>, héritage, <code>super()</code></td><td>2 310 ms</td><td>1 959 ms</td><td>1 659 ms</td><td>1 560 ms</td><td><b>−32 %</b></td></tr>
<tr><td><code>import json, re, collections</code> (compilation des modules figés), <code>json.dumps</code>/<code>loads</code>, <code>re.findall</code>, <code>Counter</code></td><td>3 219 ms</td><td>2 500 ms</td><td>2 429 ms</td><td>1 980 ms</td><td><b>−38 %</b></td></tr>
<tr><td>Générateurs (<code>yield</code>) et exceptions (<code>try</code>/<code>raise</code>)</td><td>3 240 ms</td><td>2 849 ms</td><td>1 900 ms</td><td>1 840 ms</td><td><b>−43 %</b></td></tr>
<tr><td><b>Total</b></td><td>42 559 ms</td><td>34 610 ms</td><td>26 720 ms</td><td>21 190 ms</td><td><b>−50 %</b></td></tr>
</table>

<code>Register</code> seul ne change rien de mesurable (34,61 s avec ou sans) : dans ce programme, l'optimiseur ne trouve presque jamais de registre libre pour y garder une variable (le générateur de code se sert d'EBX, ESI et EDI pour effacer les variables locales, copier les valeurs Python de 9 octets et adresser la mémoire ; seules 2 routines sur plus de 2 000 gardent une variable dans un registre), et les routines les plus appelées reçoivent un <code>Const</code> de type enregistrement (<code>TVal</code>), refusé par <code>Register</code>. Le gain vient des optimisations à lucarne, de l'ordre du <code>Case</code> et de la couche LXRT. Les chaînes restent l'essai le plus lent : <code>str.join</code> et <code>str.replace</code> construisent leur résultat par concaténations successives (<code>r := r + ...</code>), que le runtime d'OS2PC recopie entièrement à chaque fois (coût quadratique) ; ce n'est pas une question de registres et ce n'est pas changé ici.

Exactitude, vérifiée dans OS2-Zero avec les deux interpréteurs : les résultats des dix essais du banc (à chacun des trois tours), un script d'essais de 78 lignes de résultats (entiers de 64 bits et grands entiers, divisions et modulos négatifs, réels, formatage <code>%</code>, <code>format</code> et f-strings, méthodes des chaînes, tranches, listes, tuples, dictionnaires, ensembles, fonctions à arguments nommés, décorateurs, fermetures, <code>nonlocal</code>, <code>itertools</code>, <code>functools</code>, classes avec propriétés, méthodes statiques et de classe, héritage, méthodes spéciales, <code>with</code>, exceptions chaînées, générateurs, <code>send</code>, <code>yield from</code>, <code>json</code>, <code>re</code>, <code>collections</code>, <code>heapq</code>, <code>bisect</code>), un second script sur la bibliothèque figée (<code>random</code> avec graine, <code>statistics</code>, <code>textwrap</code>, <code>difflib</code>, <code>base64</code>, <code>struct</code>, <code>csv</code>, <code>enum</code>, <code>fractions</code>, <code>copy</code>, <code>pprint</code>...), l'exemple livré <code>C:\VSCODE\BONJOUR.PY</code>, une option <code>-c</code> et une exception non rattrapée (même trace) donnent une sortie identique, octet pour octet. La version Free Pascal (<code>fpc -Mobjfpc APPS/PYTHON3.PAS</code>) se compile avec les mêmes avertissements et donne la même sortie sur ces scripts.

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


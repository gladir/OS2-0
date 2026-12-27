<?php
// BONJOUR.PHP - premier script de PHP Developer (OS2-Zero)
// Executer (F5) : WEBSRV /PSP BONJOUR.PHP ; la sortie va dans la fenetre Sortie.
// Executer, Requete (Ctrl+R) : nom=Ana  ->  $_GET['nom']

$nom = $_GET['nom'] ?? 'OS2-Zero';
echo "Bonjour, $nom !\n";
echo 'PHP ', phpversion(), ' (', php_sapi_name(), ')', PHP_EOL;

$compte = [];
foreach (['un', 'deux', 'trois', 'quatre', 'cinq', 'six'] as $mot) {
    $l = strlen($mot);
    $compte[$l] = ($compte[$l] ?? 0) + 1;
}
ksort($compte);
foreach ($compte as $l => $n) {
    printf("%d lettres : %d mot(s)\n", $l, $n);
}

for ($i = 1; $i <= 5; $i++) {
    echo str_repeat('*', $i), "\n";
}

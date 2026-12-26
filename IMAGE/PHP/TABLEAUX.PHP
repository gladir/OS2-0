<?php
/*
 * TABLEAUX.PHP - tableaux de PHP : listes, tableaux associatifs, tri,
 * implode, explode, in_array, array_sum...
 */
$notes = ['Ana' => 87, 'Bruno' => 72, 'Chloe' => 95, 'David' => 64];

arsort($notes);
echo "Classement :\n";
$rang = 1;
foreach ($notes as $nom => $note) {
    printf("  %d. %-8s %3d\n", $rang++, $nom, $note);
}

$valeurs = array_values($notes);
echo 'Moyenne : ', round(array_sum($valeurs) / count($valeurs), 1), "\n";
echo 'Meilleure note : ', max($valeurs), ', plus basse : ', min($valeurs), "\n";

$fruits = explode(',', 'pomme,poire,kiwi,banane');
sort($fruits);
echo 'Fruits : ', implode(' | ', $fruits), "\n";
echo in_array('kiwi', $fruits) ? "Il y a des kiwis.\n" : "Pas de kiwi.\n";
echo 'Cles : ', implode(', ', array_keys($notes)), "\n";

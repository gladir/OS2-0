<?php
// FONCTION.PHP - fonctions, valeurs par defaut, recursivite, constantes
const TVA = 0.15;

function factorielle(int $n): int {
    return $n <= 1 ? 1 : $n * factorielle($n - 1);
}

function prix_ttc(float $ht, float $taux = 0.15): float {
    return round($ht * (1 + $taux), 2);
}

function liste_html(array $elements): string {
    $html = "<ul>\n";
    foreach ($elements as $e) {
        $html .= '  <li>' . htmlspecialchars($e) . "</li>\n";
    }
    return $html . "</ul>\n";
}

for ($i = 1; $i <= 6; $i++) {
    echo "$i! = ", factorielle($i), "\n";
}
echo 'Prix TTC de 100 : ', prix_ttc(100), "\n";
echo 'Prix avec 5 % : ', prix_ttc(100, 0.05), "\n";
echo liste_html(['un', 'deux & trois', '<quatre>']);

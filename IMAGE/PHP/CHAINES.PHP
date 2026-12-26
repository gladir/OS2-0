<?php
// CHAINES.PHP - chaines : interpolation, heredoc, nowdoc, fonctions
$produit = 'clavier';
$prix = 49.5;

echo "Le $produit coute {$prix} \$.\n";
echo 'Sans interpolation : $produit', "\n";
echo strtoupper($produit), ' ', ucfirst($produit), ' ', strrev($produit), "\n";
echo str_pad('42', 6, '0', STR_PAD_LEFT), "\n";
echo sprintf('%08.2f', $prix), "\n";
echo str_replace('a', '@', 'banane'), "\n";
echo substr('OS2-Zero', 4), ' ', strpos('OS2-Zero', 'Z'), "\n";

$texte = <<<FIN
Heredoc : le $produit a $prix \$ (les variables sont remplacees).
FIN;
echo $texte, "\n";

$brut = <<<'FIN'
Nowdoc : le $produit reste tel quel.
FIN;
echo $brut, "\n";

<?php
// ERREUR.PHP - un script avec une erreur : Executer (F5), puis double-clic
// sur le message "*** compilation : ... (ligne N)" de la Sortie (ou F8) :
// le curseur va a la ligne fautive, marquee en rouge.
$total = 0;
foreach ([3, 4, 5] as $n) {
    $total += $n;
}
echo "Total : $total\n";
echo fonction_inconnue($total), "\n";

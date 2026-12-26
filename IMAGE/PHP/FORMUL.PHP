<?php
// FORMUL.PHP - formulaire : les champs arrivent dans $_GET.
// Executer, Requete (Ctrl+R) : a=6&b=7   puis Ctrl+F5 (resultat HTML)
$a = isset($_GET['a']) ? intval($_GET['a']) : 0;
$b = isset($_GET['b']) ? intval($_GET['b']) : 0;
?>
<form method="get" action="FORMUL.PHP">
  <input type="number" name="a" value="<?= $a ?>"> &times;
  <input type="number" name="b" value="<?= $b ?>">
  <button type="submit">Calculer</button>
</form>
<?php if ($a && $b): ?>
  <p><?= $a ?> &times; <?= $b ?> = <strong><?= $a * $b ?></strong></p>
<?php else: ?>
  <p>Entrez deux nombres (Executer, Requete : a=6&amp;b=7).</p>
<?php endif; ?>

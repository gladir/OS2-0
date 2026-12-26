<?php
// PAGE.PHP - du HTML et du PHP ; Executer, Resultat HTML (Ctrl+F5) montre
// la page produite dans une nouvelle fenetre.
$titre = 'Semaine de travail';
$jours = ['lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi'];
?>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="utf-8">
  <title><?= htmlspecialchars($titre) ?></title>
  <style>
    body { font-family: sans-serif; background: #ffffff; }
    li.pair { color: #000080; }
  </style>
</head>
<body>
  <!-- liste produite par une boucle foreach -->
  <h1><?= $titre ?></h1>
  <p>Page produite le <?= date('d/m/Y') ?> &agrave; <?= date('H:i') ?>.</p>
  <ul>
<?php foreach ($jours as $i => $j): ?>
    <li class="<?= $i % 2 == 0 ? 'pair' : 'impair' ?>"><?= ucfirst($j) ?></li>
<?php endforeach; ?>
  </ul>
  <p><?= count($jours) ?> jours.</p>
</body>
</html>

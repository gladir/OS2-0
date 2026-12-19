// ERREUR.JS - une erreur a l'execution : la pile d'appels de la fenetre
// Sortie est cliquable (fichier:ligne:colonne) ; F8 : erreur suivante
'use strict';

function diviser(a, b) {
  if (b === 0) throw new Error('division par zéro');
  return a / b;
}

function calculer() {
  console.log('10 / 2 =', diviser(10, 2));
  console.log('1 / 0 =', diviser(1, 0));
}

calculer();

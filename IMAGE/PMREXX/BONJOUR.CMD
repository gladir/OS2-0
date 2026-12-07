/* BONJOUR.CMD - premier exemple de PMREXX (OS2-Zero)                  */
/* Demande le nom de l'utilisateur (PULL), le salue selon l'heure      */
/* (SELECT) et montre quelques fonctions integrees.                    */
'@echo off'
say 'Bonjour ! Ce script REXX tourne dans PMREXX.'
say 'Arguments recus :' arg(1)
say ''
say 'Quel est votre nom ?'
parse pull nom
if strip(nom) = '' then nom = 'inconnu'
heure = time('H')
select
  when heure < 12 then moment = 'Bon matin'
  when heure < 18 then moment = 'Bon apres-midi'
  otherwise moment = 'Bonsoir'
end
say moment',' nom '!'
say 'Votre nom compte' length(nom) 'caracteres ;'
say 'en majuscules :' translate(nom)
say 'a l''envers    :' reverse(nom)
say 'Nous sommes le' date('N') 'et il est' time('N')'.'
say ''
say 'Fin du script BONJOUR.CMD'
exit 0

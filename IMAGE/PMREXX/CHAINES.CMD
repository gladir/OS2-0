/* CHAINES.CMD - fonctions de chaines et PARSE (PMREXX, OS2-Zero)       */
/* Decoupe une phrase entree au clavier avec PARSE et la transforme     */
/* avec les fonctions integrees de REXX.                                */
say 'Entrez une phrase (ou rien pour l''exemple) :'
parse pull phrase
if phrase = '' then phrase = 'Le systeme OS2-Zero est ecrit en Pascal'
say 'Phrase       :' phrase
say 'Longueur     :' length(phrase)
say 'Mots         :' words(phrase)
say 'Premier mot  :' word(phrase, 1)
say 'Dernier mot  :' word(phrase, words(phrase))
say 'Majuscules   :' translate(phrase)
say 'Inversee     :' reverse(phrase)
say 'Centree      : [' || center(word(phrase, 1), 20) || ']'
say 'Position "OS":' pos('OS', phrase)
say 'Sans voyelles:' space(translate(phrase, '     ', 'aeiou'), 1)
parse var phrase premier deuxieme reste
say 'PARSE VAR    :' premier '/' deuxieme '/' reste
date = '2026-12-07'
parse var date annee '-' mois '-' jour
say 'PARSE date   :' jour'/'mois'/'annee
say 'Copies       :' copies('=-', 10)
say 'Hexadecimal  :' c2x('OS2')
say 'Binaire de 10:' x2b(d2x(10))
say 'Mot le plus long :' plus_long(phrase)
exit

/* procedure : le mot le plus long d'une phrase */
plus_long: procedure
  parse arg texte
  meilleur = ''
  do i = 1 to words(texte)
    m = word(texte, i)
    if length(m) > length(meilleur) then meilleur = m
  end
  return meilleur

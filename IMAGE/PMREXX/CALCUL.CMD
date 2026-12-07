/* CALCUL.CMD - procedures et calculs (PMREXX, OS2-Zero)               */
/* Factorielle recursive, plus grand commun diviseur, nombres premiers  */
/* et une petite calculatrice qui lit des expressions avec PULL.        */
say 'Factorielles (procedure recursive) :'
do n = 1 to 8
  say '  ' n'! =' factorielle(n)
end
say 'PGCD(1071, 462) =' pgcd(1071, 462)
say 'Nombres premiers inferieurs a 50 :'
liste = ''
do n = 2 to 49
  if premier(n) then liste = liste n
end
say strip(liste)
say ''
say 'Calculatrice : entrez deux nombres et une operation (ex. 12 * 4),'
say 'ou FIN pour terminer.'
do forever
  pull a op b
  if a = 'FIN' | a = '' then leave
  select
    when op = '+' then r = a + b
    when op = '-' then r = a - b
    when op = '*' then r = a * b
    when op = '/' then do
      if b = 0 then r = 'division par zero'
      else r = a / b
    end
    otherwise r = 'operation inconnue'
  end
  say a op b '=' r
end
say 'Au revoir !'
exit

factorielle: procedure
  arg n
  if n <= 1 then return 1
  return n * factorielle(n - 1)

pgcd: procedure
  arg a, b
  do while b \= 0
    t = b
    b = a // b
    a = t
  end
  return a

premier: procedure
  arg n
  if n < 2 then return 0
  do d = 2 to trunc(sqrt_ent(n))
    if n // d = 0 then return 0
  end
  return 1

sqrt_ent: procedure
  arg n
  r = 1
  do while (r + 1) * (r + 1) <= n
    r = r + 1
  end
  return r

/* BOUCLES.CMD - les boucles DO de REXX (PMREXX, OS2-Zero)             */
/* DO compteur, DO ... TO ... BY, DO WHILE, DO UNTIL, DO FOREVER avec  */
/* LEAVE et ITERATE ; la table de multiplication demandee par PULL.    */
say 'Table de multiplication : quel nombre (1 a 12) ?'
pull n
if datatype(n, 'W') = 0 then n = 7
do i = 1 to 10
  say right(i, 2) 'x' n '=' right(i * n, 4)
end
say ''
say 'Compte a rebours (DO ... TO ... BY -2) :'
ligne = ''
do k = 10 to 0 by -2
  ligne = ligne k
end
say strip(ligne)
say ''
say 'Puissances de 2 inferieures a 1000 (DO WHILE) :'
p = 1
ligne = ''
do while p < 1000
  ligne = ligne p
  p = p * 2
end
say strip(ligne)
say ''
say 'Nombres impairs jusqu''a 15, sauf 9 (ITERATE et LEAVE) :'
ligne = ''
j = 0
do forever
  j = j + 1
  if j > 15 then leave
  if j // 2 = 0 then iterate
  if j = 9 then iterate
  ligne = ligne j
end
say strip(ligne)
say ''
say 'Somme des chiffres de 2026 (DO UNTIL) :'
x = 2026
somme = 0
do until x = 0
  somme = somme + x // 10
  x = x % 10
end
say 'Somme =' somme
say 'Repeter 3 fois :'
do 3
  say '  REXX sous OS2-Zero'
end
exit

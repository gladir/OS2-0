# SYNTAXE.RB - exemple volontairement fautif : Ruby Developer place le
# curseur sur la ligne de l'erreur (double-clic dans la fenetre Messages)

def moyenne(liste)
  liste.sum.to_f / liste.size
end

puts "Moyenne : #{moyenne([1, 2, 3])}"
puts "Il manque une parenthèse : #{moyenne([4, 5, 6]}"

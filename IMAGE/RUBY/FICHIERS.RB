# FICHIERS.RB - ecriture et lecture de fichiers

nom = "ESSAI.TXT"
File.open(nom, "w") do |f|
  f.puts "Première ligne"
  f.puts "Deuxième ligne"
  f.print "Troisième ", "ligne\n"
  f.write("Quatrième ligne\n")
end
puts "Fichier #{nom} écrit (#{File.size(nom)} octets)"

puts "Contenu :"
File.readlines(nom).each_with_index do |ligne, i|
  puts "  #{i + 1}: #{ligne.chomp}"
end

File.open(nom, "a") { |f| f.puts "Ligne ajoutée" }
texte = File.read(nom)
puts "Nombre de lignes : #{texte.lines.size}, de mots : #{texte.split.size}"
puts "Existe ? #{File.exist?(nom)}, extension : #{File.extname(nom)}"
File.delete(nom)
puts "Après suppression, existe ? #{File.exist?(nom)}"

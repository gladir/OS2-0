# HACHAGES.RB - tableaux et tables de hachage

texte = "le chat et le chien et le rat mangent le fromage"
frequences = Hash.new(0)
texte.split.each { |mot| frequences[mot] += 1 }
puts "Fréquences : #{frequences}"
top = frequences.sort_by { |mot, n| [-n, mot] }.first(3)
top.each { |mot, n| puts "  #{mot.ljust(8)} #{'*' * n} (#{n})" }

capitales = { "France" => "Paris", "Italie" => "Rome", "Japon" => "Tokyo" }
capitales["Canada"] = "Ottawa"
capitales.each_pair { |pays, ville| puts "#{pays} -> #{ville}" }
puts "Pays : #{capitales.keys.sort.join(', ')}"
puts "Clé Japon ? #{capitales.key?('Japon')}, ville Rome ? #{capitales.value?('Rome')}"

notes = { alice: [15, 18, 12], bob: [9, 14, 11], chloe: [19, 17, 20] }
moyennes = notes.transform_values { |l| (l.sum.to_f / l.size).round(2) }
puts "Moyennes : #{moyennes}"
puts "Admis : #{moyennes.select { |_, m| m >= 12 }.keys.inspect}"

nombres = (1..20).to_a
pairs, impairs = nombres.partition(&:even?)
puts "Pairs : #{pairs.inspect}"
puts "Carrés des impairs : #{impairs.map { |n| n * n }.inspect}"
puts "Groupes modulo 3 : #{nombres.group_by { |n| n % 3 }}"
puts "Tranches de 5 : #{nombres.each_slice(5).map(&:sum).inspect}"
puts "Somme #{nombres.sum}, min #{nombres.min}, max #{nombres.max}"
puts "Matrice transposée : #{[[1, 2, 3], [4, 5, 6]].transpose.inspect}"
puts "Zip : #{%w[a b c].zip([1, 2, 3]).to_h}"

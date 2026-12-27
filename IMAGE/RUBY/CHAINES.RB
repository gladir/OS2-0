# CHAINES.RB - chaines de caracteres, format et expressions regulieres

s = "Ruby sur OS2-Zero"
puts s.upcase, s.downcase, s.reverse, s.length
puts s.sub("Ruby", "Ruby 3.3")
puts s.center(25, "*")
puts "Mots : #{s.split.inspect}"
puts "Commence par Ruby ? #{s.start_with?('Ruby')}"

phrase = "Le 14 juillet 1789, puis le 4 août 1789"
nombres = phrase.scan(/\d+/).map(&:to_i)
puts "Nombres trouvés : #{nombres.inspect}"
if phrase =~ /(\d+) (\w+) (\d{4})/
  puts "Première date : jour #{$1}, mois #{$2}, année #{$3}"
end
puts phrase.gsub(/\d{4}/) { |a| "[#{a.to_i + 1}]" }

courriel = "alice.dupont@exemple.org"
if (m = courriel.match(/\A([\w.]+)@([\w.]+)\z/))
  puts "Utilisateur : #{m[1]}, domaine : #{m[2]}"
end

puts format("%-10s|%8.3f|%05d|%x", "pi", Math::PI, 42, 255)
printf("%s a %d ans\n", "Alice", 30)
puts "%.2e" % 12345.678

camel = "nomDeLaVariableEnCamel"
snake = camel.gsub(/([A-Z])/) { "_" + $1.downcase }
puts "#{camel} -> #{snake}"
puts snake.split("_").map.with_index { |m, i| i.zero? ? m : m.capitalize }.join

texte = <<~FIN
  Un document en ligne (heredoc)
    garde l'indentation relative,
  et interpole : 6 x 7 = #{6 * 7}.
FIN
puts texte
puts "abc".succ, "az".next, "a-b-c".tr("-", "+"), "  espaces  ".strip + "|"

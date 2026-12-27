# BONJOUR.RB - premier programme Ruby pour RUBYC (OS2-Zero)
# Compilation : RUBYC BONJOUR.RB        (OS/2, par defaut)
#               RUBYC /T:WIN BONJOUR.RB (Windows)
#               RUBYC /T:DOS BONJOUR.RB (MS-DOS)

puts "Bonjour, le monde !"
nom = "OS2-Zero"
annee = 2026
puts "Ruby compilé par RUBYC sur #{nom} en #{annee}."
1.upto(3) do |i|
  puts "Ligne #{i} : #{i} x #{i} = #{i * i}"
end
puts "Plate-forme : #{RUBY_PLATFORM}, version du langage : #{RUBY_VERSION}"

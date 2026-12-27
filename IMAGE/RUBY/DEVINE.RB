# DEVINE.RB - jeu interactif : deviner un nombre (gets, rand, boucle)

srand(Process.clock_gettime(Process::CLOCK_MONOTONIC).to_i)
secret = rand(1..100)
essais = 0
puts "J'ai choisi un nombre entre 1 et 100. À vous de le deviner !"
loop do
  print "Votre proposition : "
  ligne = gets
  break puts("\nAu revoir !") if ligne.nil?
  n = ligne.to_i
  essais += 1
  if n < secret
    puts "Plus grand !"
  elsif n > secret
    puts "Plus petit !"
  else
    puts "Bravo, trouvé en #{essais} essai#{essais > 1 ? 's' : ''} !"
    break
  end
end

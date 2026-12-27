# BLOCS.RB - blocs, procs, lambdas, fermetures et yield

def repeter(n)
  return enum_for(:repeter, n) unless block_given?
  i = 0
  while i < n
    yield i
    i += 1
  end
end

repeter(3) { |i| puts "Tour #{i}" }
puts repeter(4).map { |i| i * 10 }.inspect

carre = ->(x) { x * x }
somme = lambda { |a, b| a + b }
puts "carre(7) = #{carre.call(7)}, somme(2, 3) = #{somme.(2, 3)}"

def compteur
  n = 0
  incrementer = -> { n += 1 }
  lire = -> { n }
  [incrementer, lire]
end
inc, lire = compteur
3.times { inc.call }
puts "Le compteur vaut #{lire.call}"

doubler = proc { |x| x * 2 }
puts [1, 2, 3].map(&doubler).inspect
puts %w[pomme kiwi banane].map(&:upcase).inspect
composee = carre >> doubler
puts "(carre >> doubler).call(3) = #{composee.call(3)}"

def premier_pair(nombres)
  nombres.each { |n| return n if n.even? }
  nil
end
puts "Premier pair : #{premier_pair([7, 9, 4, 6])}"

resultat = [1, 2, 3, 4, 5].each do |n|
  break n * 100 if n == 3
end
puts "break avec valeur : #{resultat}"
puts [3, 1, 2].sort_by { -_1 }.inspect

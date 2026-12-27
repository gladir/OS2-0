# HANOI.RB - tours de Hanoi (recursivite) et huit reines (retour arriere)

def hanoi(n, depuis, vers, par, coups)
  return if n.zero?
  hanoi(n - 1, depuis, par, vers, coups)
  coups << "#{depuis} -> #{vers}"
  hanoi(n - 1, par, vers, depuis, coups)
end

coups = []
hanoi(3, "A", "C", "B", coups)
puts "Hanoi à 3 disques : #{coups.size} coups"
coups.each_with_index { |c, i| puts "  #{(i + 1).to_s.rjust(2)}. #{c}" }
c10 = []
hanoi(10, "A", "C", "B", c10)
puts "Hanoi à 10 disques : #{c10.size} coups"

def menacee?(cols, c, ligne)
  l = 0
  while l < ligne
    return true if cols[l] == c || (cols[l] - c).abs == ligne - l
    l += 1
  end
  false
end

def reines(n, ligne = 0, cols = [], solutions = [])
  if ligne == n
    solutions << cols.dup
    return solutions
  end
  n.times do |c|
    next if menacee?(cols, c, ligne)
    cols.push(c)
    reines(n, ligne + 1, cols, solutions)
    cols.pop
  end
  solutions
end

sol = reines(8)
puts "Huit reines : #{sol.size} solutions"
sol.first.each { |c| puts "  " + (0...8).map { |i| i == c ? "R" : "." }.join(" ") }

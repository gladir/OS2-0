# ERREURS.RB - exceptions : raise, rescue, ensure, retry, classes d'erreur

class SoldeInsuffisant < StandardError
  def initialize(montant)
    super("solde insuffisant pour retirer #{montant} $")
  end
end

class Compte
  attr_reader :solde

  def initialize(solde)
    @solde = solde
  end

  def retirer(montant)
    raise ArgumentError, "montant négatif" if montant < 0
    raise SoldeInsuffisant.new(montant) if montant > @solde
    @solde -= montant
  end
end

compte = Compte.new(100)
[30, -5, 500, 50].each do |m|
  begin
    compte.retirer(m)
    puts "Retrait de #{m} $ : solde #{compte.solde} $"
  rescue ArgumentError => e
    puts "Erreur d'argument : #{e.message}"
  rescue SoldeInsuffisant => e
    puts "#{e.class} : #{e.message}"
  ensure
    puts "  (opération sur #{m} terminée)"
  end
end

def division(a, b)
  a / b
rescue ZeroDivisionError => e
  puts "Division par zéro : #{e.message}"
  nil
end
p division(10, 2), division(1, 0)

essais = 0
begin
  essais += 1
  raise "échec temporaire" if essais < 3
  puts "Réussi après #{essais} essais"
rescue RuntimeError
  retry
end

valeur = Integer("douze") rescue -1
puts "Conversion ratée : #{valeur}"

resultat = catch(:trouve) do
  (1..5).each { |i| (1..5).each { |j| throw :trouve, [i, j] if i * j == 12 } }
  nil
end
puts "Premier produit 12 : #{resultat.inspect}"

begin
  [1, 2, 3].fetch(10)
rescue IndexError => e
  puts "#{e.class} : #{e.message}"
end

# STRUCT.RB - Struct, Set, Comparable et methodes de singleton
require 'set'

Point = Struct.new(:x, :y) do
  def distance(autre)
    Math.sqrt((x - autre.x)**2 + (y - autre.y)**2)
  end

  def to_s
    "(#{x}, #{y})"
  end
end

a = Point.new(0, 0)
b = Point.new(3, 4)
puts "Distance de #{a} à #{b} : #{a.distance(b)}"
puts "Égaux ? #{Point.new(3, 4) == b}, en tableau : #{b.to_a.inspect}"
b.x = 6
puts "Après modification : #{b}"

couleurs = Set.new(%w[rouge vert bleu])
couleurs << "vert" << "jaune"
puts "Ensemble : #{couleurs.to_a.sort.inspect} (#{couleurs.size} éléments)"
chaudes = Set["rouge", "jaune", "orange"]
puts "Intersection : #{(couleurs & chaudes).to_a.sort.inspect}"
puts "Union : #{(couleurs | chaudes).to_a.sort.inspect}"

class Version
  include Comparable
  attr_reader :parties

  def initialize(texte)
    @parties = texte.split(".").map(&:to_i)
  end

  def <=>(autre)
    parties <=> autre.parties
  end

  def to_s
    parties.join(".")
  end
end

versions = %w[1.10.0 1.2.9 2.0 1.2.10].map { |v| Version.new(v) }
puts "Versions triées : #{versions.sort.join(' < ')}"
puts "La plus récente : #{versions.max}"
puts "1.5 entre 1.2.9 et 2.0 ? #{Version.new('1.5').between?(versions[1], versions[2])}"

robot = Object.new
def robot.parler
  "Bip bip, je suis un objet unique"
end
puts robot.parler
puts "Méthodes de singleton : #{robot.singleton_methods.inspect}"

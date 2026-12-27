# CLASSES.RB - classes, heritage, modules et polymorphisme

module Descriptible
  def decrire
    "#{self.class.name} « #{nom} » : #{cri}"
  end
end

class Animal
  include Descriptible
  include Comparable
  attr_reader :nom, :age

  @@population = 0

  def initialize(nom, age)
    @nom = nom
    @age = age
    @@population += 1
  end

  def self.population
    @@population
  end

  def cri
    "..."
  end

  def <=>(autre)
    age <=> autre.age
  end

  def to_s
    "#{nom} (#{age} ans)"
  end
end

class Chien < Animal
  def cri
    "Ouaf !"
  end
end

class Chat < Animal
  def initialize(nom, age, couleur)
    super(nom, age)
    @couleur = couleur
  end

  def cri
    "Miaou (je suis #{@couleur})"
  end
end

animaux = [Chien.new("Rex", 5), Chat.new("Tom", 3, "gris"), Chien.new("Médor", 9)]
animaux.each { |a| puts a.decrire }
puts "Population : #{Animal.population}"
puts "Le plus jeune : #{animaux.min}"
puts "Le plus vieux : #{animaux.max}"
puts "Par âge : #{animaux.sort.map(&:nom).join(', ')}"
puts "Chat < Animal ? #{Chat < Animal}"
puts "Ancêtres de Chien : #{Chien.ancestors.take(4).inspect}"
puts "Rex répond à cri ? #{animaux[0].respond_to?(:cri)}"

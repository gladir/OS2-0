# NOMBRES.RB - entiers sans limite (Bignum), reels et Math

def factorielle(n)
  (1..n).reduce(1, :*)
end

[10, 20, 30, 50].each { |n| puts "#{n}! = #{factorielle(n)}" }
puts "2 ** 100 = #{2**100}"

def fibonacci(n)
  a, b = 0, 1
  n.times { a, b = b, a + b }
  a
end
puts "Fibonacci(90) = #{fibonacci(90)}"

premiers = (2..60).select { |n| (2..Integer.sqrt(n)).none? { |d| (n % d).zero? } }
puts "Nombres premiers : #{premiers.inspect}"
puts "PGCD(84, 36) = #{84.gcd(36)}, PPCM(4, 6) = #{4.lcm(6)}"
puts "255 en binaire : #{255.to_s(2)}, en hexadécimal : #{255.to_s(16)}"
puts "Chiffres de 2026 : #{2026.digits.reverse.inspect}"

puts "10 / 3 = #{10 / 3}, 10 % 3 = #{10 % 3}, -7 / 2 = #{-7 / 2}"
puts "10.0 / 3 = #{10.0 / 3}"
puts "0.1 + 0.2 = #{0.1 + 0.2}"
puts "Racine de 2 = #{Math.sqrt(2)}"
puts "Pi arrondi : #{Math::PI.round(4)}, e : #{Math::E.round(4)}"
puts "sin(30°) = #{Math.sin(Math::PI / 6).round(10)}"
puts "1e20 = #{1e20}, 1.5e-7 = #{1.5e-7}"
puts "3.7.floor = #{3.7.floor}, 3.2.ceil = #{3.2.ceil}, 2.5.round = #{2.5.round}"
puts "7.divmod(2) = #{7.divmod(2).inspect}, 7.fdiv(2) = #{7.fdiv(2)}"
puts "Infini : #{1.0 / 0}, Float::INFINITY > 10**100 : #{Float::INFINITY > 10**100}"

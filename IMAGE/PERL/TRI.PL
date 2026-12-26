#!perl
# TRI.PL - sort, map, grep, List::Util et fermetures
use strict;
use warnings;
use List::Util qw(sum max min first reduce shuffle);

my @n = (42, 7, 19, 3, 88, 21, 56);
print "Tri numerique : @{[ sort { $a <=> $b } @n ]}\n";
print "Decroissant   : @{[ sort { $b <=> $a } @n ]}\n";
print "Pairs         : @{[ grep { $_ % 2 == 0 } @n ]}\n";
print "Carres        : @{[ map { $_ * $_ } @n[0 .. 2] ]}\n";
printf "Somme %d, max %d, min %d, moyenne %.2f\n", sum(@n), max(@n), min(@n), sum(@n) / @n;
print "Premier > 50  : ", first { $_ > 50 } @n;
print "\nProduit       : ", reduce { $a * $b } 1 .. 10;
print "\n";
my @mots = qw(Warp Merlin Aurora Presentation Manager Workplace Shell);
print "Par longueur  : @{[ sort { length($a) <=> length($b) or $a cmp $b } @mots ]}\n";
my %rang;
@rang{@mots} = (1 .. @mots);
print "Hachage trie  : ", join(" ", map { "$_=$rang{$_}" } sort { $rang{$b} <=> $rang{$a} } keys %rang), "\n";
sub compteur { my $c = shift; return sub { return $c++ } }
my ($a1, $b1) = (compteur(1), compteur(100));
print "Fermetures    : ", join(' ', $a1->(), $a1->(), $b1->(), $a1->()), "\n";

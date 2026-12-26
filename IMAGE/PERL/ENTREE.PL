#!perl
# ENTREE.PL - lit l'entree standard ligne par ligne
# Essai : PERL ENTREE.PL < fichier.txt   ou   DIR | PERL ENTREE.PL
use strict;
use warnings;

print "Tapez des lignes (une ligne vide ou fin de fichier pour terminer) :\n";
my ($lignes, $mots, $car) = (0, 0, 0);
my %freq;
while (my $l = <STDIN>) {
    chomp $l;
    last if $l eq '';
    $lignes++;
    $car += length $l;
    for my $m (split ' ', $l) { $mots++; $freq{lc $m}++ }
    print "  ", scalar reverse($l), "\n";
}
print "$lignes ligne(s), $mots mot(s), $car caractere(s)\n";
my @top = (sort { $freq{$b} <=> $freq{$a} || $a cmp $b } keys %freq)[0 .. 4];
print "Mots frequents : ", join(', ', grep { defined } @top), "\n" if %freq;

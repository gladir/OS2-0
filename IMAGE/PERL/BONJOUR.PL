#!perl
# BONJOUR.PL - premier programme Zero Perl (OS2-Zero)
use strict;
use warnings;

my $nom = shift @ARGV // 'OS2-Zero';
print "Bonjour, $nom !\n";
printf "Perl %vd sur %s\n", $^V, $^O;
print "Programme : $0, processus $$\n";
my @jours = qw(dimanche lundi mardi mercredi jeudi vendredi samedi);
my @t = localtime;
printf "Nous sommes %s, il est %02d:%02d.\n", $jours[$t[6]], $t[2], $t[1];

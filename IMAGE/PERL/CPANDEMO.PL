#!perl
# CPANDEMO.PL - utilise des modules installes par CPAN.EXE
# Installez-les d'abord :   CPAN Zero::Roman Zero::Table
# (depot integre de Zero CPAN, sans reseau : CPAN -M zero: Zero::Roman)
use strict;
use warnings;

for my $m (qw(Zero::Roman Zero::Table)) {
    next if eval "require $m; 1";
    print "Le module $m n'est pas installe : tapez  CPAN $m\n";
    exit 1;
}
Zero::Roman->import(qw(roman arabic));
my $t = Zero::Table->new('Annee', 'Romain', 'Evenement');
$t->add(1987, roman(1987), 'OS/2 1.0');
$t->add(1994, roman(1994), 'OS/2 Warp 3');
$t->add(1996, roman(1996), 'OS/2 Warp 4');
$t->add(2026, roman(2026), 'OS2-Zero');
print $t->render;
print "MCMXCIV = ", arabic('MCMXCIV'), "\n";

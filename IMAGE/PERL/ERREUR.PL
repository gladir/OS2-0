#!perl
# ERREUR.PL - die, warn, eval et $@ ; le message donne le fichier et la ligne
use strict;
use warnings;

sub divise {
    my ($a, $b) = @_;
    die "Division par zero\n" if $b == 0;
    return $a / $b;
}
for my $b (4, 0) {
    my $r = eval { divise(12, $b) };
    if ($@) { print "Erreur attrapee : $@" } else { print "12 / $b = $r\n" }
}
local $SIG{__WARN__} = sub { print "Avertissement : $_[0]" };
warn "Attention, ceci est un avertissement";
eval { my @a = (1, 2); my $x = $a[5]->{cle}; die { code => 42 } };
print "Erreur structuree : code $@->{code}\n" if ref $@;
print "Et maintenant une vraie erreur (fin du programme, code 255) :\n";
die "Fin volontaire";

#!perl
# HACHAGES.PL - tableaux, hachages, references et structures imbriquees
use strict;
use warnings;

my %dossiers = (
    'Systeme OS2-Zero' => [qw(CMD.EXE EXPLORER.EXE ARCHITEC.EXE)],
    'Developer Kit'    => [qw(PERL.EXE CPAN.EXE PERLDEV.EXE PYTHON3.EXE)],
    'Jeux'             => [qw(LUNAR.EXE)],
);
for my $d (sort keys %dossiers) {
    printf "%-18s %d programme(s) : %s\n", $d, scalar @{ $dossiers{$d} }, join(', ', @{ $dossiers{$d} });
}
my %compte;
$compte{ substr($_, 0, 1) }++ for map { @$_ } values %dossiers;
print join(' ', map { "$_=$compte{$_}" } sort keys %compte), "\n";
my $arbre = { nom => 'C:', fils => [ { nom => 'PERL', fils => [ { nom => 'SITE' } ] }, { nom => 'OS2' } ] };
sub montre { my ($n, $p) = @_; print '  ' x $p, $n->{nom}, "\n"; montre($_, $p + 1) for @{ $n->{fils} || [] } }
montre($arbre, 0);
my @inverse = reverse sort { length($a) <=> length($b) } keys %dossiers;
print "exists : ", (exists $dossiers{Jeux} ? 'oui' : 'non'), ", delete : ", scalar @{ delete $dossiers{Jeux} }, "\n";
print "Restent : ", join(' | ', sort keys %dossiers), "\n";

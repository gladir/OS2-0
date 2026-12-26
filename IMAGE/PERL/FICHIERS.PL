#!perl
# FICHIERS.PL - fichiers : ecriture, lecture, tests -e -s -d, repertoires
use strict;
use warnings;

my $f = 'ZPERLTMP.TXT';
open(my $out, '>', $f) or die "Impossible de creer $f : $!";
print $out "ligne $_\n" for 1 .. 5;
close $out;
printf "%s : %d octets, existe=%s\n", $f, -s $f, (-e $f ? 'oui' : 'non');
open(my $in, '<', $f) or die "$f : $!";
my @l = <$in>;
close $in;
print "Lu ", scalar @l, " lignes, derniere : $l[-1]";
open($out, '>>', $f) or die;
print $out "ajout\n";
close $out;
open($in, '<', $f) or die;
my $n = 0;
$n++ while <$in>;
close $in;
print "Apres ajout : $n lignes\n";
unlink $f or warn "unlink : $!";
print "Supprime : ", (-e $f ? 'non' : 'oui'), "\n";
opendir(my $dh, '.') or die "opendir : $!";
my @pl = sort grep { /\.PL$/i } readdir $dh;
closedir $dh;
print "Programmes Perl ici : @pl\n";

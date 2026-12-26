#!perl
# REGEX.PL - expressions regulieres : captures, groupes nommes, s///, tr
use strict;
use warnings;

my $texte = <<'FIN';
OS/2 Warp 3 est sorti le 1994-10-16, Warp 4 le 1996-09-25.
Courriel : support@gladir.com ; site : https://www.gladir.com/os2-0
FIN

while ($texte =~ /(?<an>\d{4})-(?<mois>\d\d)-(?<jour>\d\d)/g) {
    print "Date : $+{jour}/$+{mois}/$+{an} (position ", pos($texte), ")\n";
}
my @urls = $texte =~ m{(https?://\S+)}g;
print "Adresse : $_\n" for @urls;
(my $copie = $texte) =~ s/Warp (\d)/Warp $1.0/g;
print $copie;
(my $maj = 'bonjour') =~ tr/a-z/A-Z/;
print "tr : $maj\n";
my @mots = split /\W+/, 'un,deux;;trois  quatre';
print "split : @mots\n";
print "Correspond\n" if 'OS2-Zero' =~ /^os2-?zero$/i;

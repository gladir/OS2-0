#!perl
# JSON.PL - JSON::PP et Data::Dumper (modules integres a PERL.EXE)
use strict;
use warnings;
use JSON::PP;
use Data::Dumper;
$Data::Dumper::Sortkeys = 1;
$Data::Dumper::Indent = 1;

my $json = JSON::PP->new->canonical->pretty;
my $donnees = {
    systeme => 'OS2-Zero',
    version => 1.0,
    langages => [qw(Pascal Perl Python JavaScript)],
    serveurs => { web => 80, ssh => 22, rdp => 3389 },
};
my $texte = $json->encode($donnees);
print $texte;
my $retour = decode_json('{"nom":"CPAN.EXE","modules":["Zero::Hello","Zero::Roman"],"ok":true}');
print Dumper($retour);
print "Modules : ", join(', ', @{ $retour->{modules} }), "\n";

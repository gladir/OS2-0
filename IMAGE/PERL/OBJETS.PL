#!perl
# OBJETS.PL - programmation objet : packages, bless, heritage, SUPER, AUTOLOAD
use strict;
use warnings;

package Fenetre;
my $nombre = 0;
sub new {
    my ($classe, %arg) = @_;
    my $self = bless { titre => 'Sans titre', l => 320, h => 200, %arg }, $classe;
    $nombre++;
    return $self;
}
sub titre { my $s = shift; $s->{titre} = shift if @_; $s->{titre} }
sub decrire { my $s = shift; sprintf "%s \"%s\" %dx%d", ref $s, $s->{titre}, $s->{l}, $s->{h} }
sub nombre { $nombre }
sub DESTROY { $nombre-- }

package Dialogue;
our @ISA = ('Fenetre');
sub new {
    my ($classe, %arg) = @_;
    my $self = Fenetre::new($classe, l => 240, h => 120, %arg);
    $self->{boutons} = $arg{boutons} || ['OK'];
    return $self;
}
sub decrire { my $s = shift; $s->SUPER::decrire() . ' [' . join('|', @{ $s->{boutons} }) . ']' }
our $AUTOLOAD;
sub AUTOLOAD { my $n = $AUTOLOAD; $n =~ s/.*:://; return "(pas de methode $n)" }

package main;
my $f = Fenetre->new(titre => 'Explorateur OS2-Zero', l => 640, h => 480);
my $d = Dialogue->new(titre => 'Confirmation', boutons => [qw(Oui Non Annuler)]);
print $_->decrire, "\n" for $f, $d;
print "Dialogue isa Fenetre : ", ($d->isa('Fenetre') ? 'oui' : 'non'), "\n";
print "can('titre') : ", ($d->can('titre') ? 'oui' : 'non'), "\n";
print $d->minimiser, "\n";
print "Fenetres : ", Fenetre->nombre, "\n";
undef $d;
print "Apres undef : ", Fenetre->nombre, "\n";

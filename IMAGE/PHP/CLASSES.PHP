<?php
// CLASSES.PHP - classes : heritage, interface, classe abstraite, static,
// constantes de classe, constructeur avec proprietes (PHP 8), clone,
// __toString, exception definie par le programme, match
interface Forme {
    const UNITE = 'cm';
    public function aire(): float;
}

abstract class Figure implements Forme {
    protected static int $nombre = 0;

    public function __construct(protected string $nom) {
        self::$nombre++;
    }

    abstract public function aire(): float;

    public static function combien(): int {
        return self::$nombre;
    }

    public function __toString(): string {
        return sprintf('%-10s %8.2f %s2', $this->nom, $this->aire(), static::UNITE);
    }
}

class Rectangle extends Figure {
    public function __construct(public float $l, public float $h) {
        parent::__construct('rectangle');
    }
    public function aire(): float { return $this->l * $this->h; }
}

final class Carre extends Rectangle {
    public function __construct(float $c) {
        parent::__construct($c, $c);
        $this->nom = 'carre';
    }
}

class Cercle extends Figure {
    public function __construct(private float $r) { parent::__construct('cercle'); }
    public function aire(): float { return M_PI * $this->r ** 2; }
}

class FigureInvalide extends Exception {}

function figure(string $sorte, float $a, float $b = 0): Figure {
    return match ($sorte) {
        'rect' => new Rectangle($a, $b),
        'carre' => new Carre($a),
        'cercle' => new Cercle($a),
        default => throw new FigureInvalide("figure inconnue : $sorte", 7),
    };
}

$figures = [figure('rect', 3, 4), figure('carre', 2.5), figure('cercle', 1)];
foreach ($figures as $f) {
    echo $f, "\n";
}
echo 'Figures creees : ', Figure::combien(), "\n";

// un objet est passe par sa poignee : $copie designe le meme objet
$r = $figures[0];
$copie = $r;
$copie->l = 10;
echo 'Apres $copie->l = 10 : ', $r->aire(), "\n";
$autre = clone $r;
$autre->l = 1;
echo 'Apres clone : ', $r->aire(), ' et ', $autre->aire(), "\n";

var_dump($figures[1] instanceof Rectangle, $figures[1] instanceof Forme);
echo get_class($figures[2]), ' / ', get_parent_class($figures[2]), "\n";

try {
    figure('triangle', 1);
} catch (FigureInvalide $e) {
    echo 'Erreur ', $e->getCode(), ' : ', $e->getMessage(), "\n";
}

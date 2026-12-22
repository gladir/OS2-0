// GEOM.RS - module de MODULES.RS (charge par la declaration « mod geom; »)
pub const VERSION: &str = "geom 1.0";

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Point {
    pub x: f64,
    pub y: f64,
}

impl Point {
    pub fn new(x: f64, y: f64) -> Point { Point { x, y } }
    pub fn origine() -> Point { Point { x: 0.0, y: 0.0 } }
}

pub fn distance(a: &Point, b: &Point) -> f64 {
    ((a.x - b.x).powi(2) + (a.y - b.y).powi(2)).sqrt()
}

pub fn milieu(a: &Point, b: &Point) -> Point {
    Point::new((a.x + b.x) / 2.0, (a.y + b.y) / 2.0)
}

pub mod formes {
    pub fn aire_cercle(r: f64) -> f64 { std::f64::consts::PI * r * r }
}

// INTERFAC.JAV - interfaces, methodes par defaut et statiques
public class Interfac {
    interface Forme {
        double aire();
        default String decris() { return nom() + " d'aire " + arrondi(aire()); }
        String nom();
        static String arrondi(double x) { return Long.toString(Math.round(x * 100)) ; }
    }
    interface Coloree { String couleur(); }
    static class Rectangle implements Forme, Coloree {
        final double l, h;
        Rectangle(double l, double h) { this.l = l; this.h = h; }
        public double aire() { return l * h; }
        public String nom() { return "Rectangle"; }
        public String couleur() { return "bleu"; }
    }
    static class Cercle implements Forme {
        final double r;
        Cercle(double r) { this.r = r; }
        public double aire() { return 3.14159 * r * r; }
        public String nom() { return "Cercle"; }
    }
    public static void main(String[] args) {
        Forme[] formes = { new Rectangle(3, 4), new Cercle(1) };
        double total = 0;
        for (Forme f : formes) {
            System.out.println(f.decris() + " (centiemes)");
            total += f.aire();
            if (f instanceof Coloree) System.out.println("  couleur : " + ((Coloree) f).couleur());
        }
        System.out.println("Aire totale (entiere) : " + (int) total);
    }
}

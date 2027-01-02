// CLASSES.JAV - classes, heritage, constructeurs, polymorphisme, static
public class Classes {
    static abstract class Animal {
        protected final String nom;
        private static int compteur = 0;
        Animal(String nom) { this.nom = nom; compteur++; }
        abstract String cri();
        public String toString() { return nom + " dit " + cri(); }
        static int nombre() { return compteur; }
    }
    static class Chien extends Animal {
        Chien(String nom) { super(nom); }
        String cri() { return "Ouaf"; }
    }
    static class Chat extends Animal {
        Chat(String nom) { super(nom); }
        String cri() { return "Miaou"; }
    }
    static class Chaton extends Chat {
        Chaton(String nom) { super(nom); }
        @Override String cri() { return super.cri().toLowerCase() + " (tout bas)"; }
    }
    static class Compte {
        private long solde;
        void depose(long m) { solde += m; }
        boolean retire(long m) { if (m > solde) return false; solde -= m; return true; }
        long solde() { return solde; }
    }
    public static void main(String[] args) {
        Animal[] zoo = { new Chien("Rex"), new Chat("Felix"), new Chaton("Tom") };
        for (Animal a : zoo) System.out.println(a);
        System.out.println("Animaux crees : " + Animal.nombre());
        System.out.println("Tom est un Chat ? " + (zoo[2] instanceof Chat));
        Compte c = new Compte();
        c.depose(100);
        System.out.println("Retrait de 30 : " + c.retire(30) + ", solde " + c.solde());
        System.out.println("Retrait de 500 : " + c.retire(500) + ", solde " + c.solde());
    }
}

// EXCEPT.JAV - exceptions : try, catch, finally, throw, exceptions propres
public class Except {
    static class SoldeInsuffisant extends Exception {
        SoldeInsuffisant(String m) { super(m); }
    }
    static void retire(int solde, int montant) throws SoldeInsuffisant {
        if (montant > solde) throw new SoldeInsuffisant("il manque " + (montant - solde));
        System.out.println("Retrait de " + montant + " accepte");
    }
    static int divise(int a, int b) { return a / b; }
    public static void main(String[] args) {
        try {
            retire(100, 40);
            retire(100, 140);
            System.out.println("jamais affiche");
        } catch (SoldeInsuffisant e) {
            System.out.println("Refuse : " + e.getMessage());
        } finally {
            System.out.println("finally execute");
        }
        try {
            System.out.println(divise(10, 0));
        } catch (ArithmeticException e) {
            System.out.println("ArithmeticException : " + e.getMessage());
        }
        try {
            int[] t = new int[3];
            t[5] = 1;
        } catch (ArrayIndexOutOfBoundsException e) {
            System.out.println("Indice hors limites");
        }
        try {
            String s = null;
            s.length();
        } catch (NullPointerException e) {
            System.out.println("Reference nulle");
        }
        try {
            Object o = "texte";
            Integer i = (Integer) o;
        } catch (ClassCastException e) {
            System.out.println("Conversion impossible");
        }
        int niveau = 0;
        try {
            try {
                throw new IllegalStateException("interne");
            } finally {
                niveau++;
            }
        } catch (RuntimeException e) {
            System.out.println("Relancee : " + e.getMessage() + ", niveau " + niveau);
        }
    }
}

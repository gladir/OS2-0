// GENERIQ.JAV - classes et methodes generiques
public class Generiq {
    static class Paire<A, B> {
        private final A premier; private final B second;
        Paire(A a, B b) { premier = a; second = b; }
        A premier() { return premier; }
        B second() { return second; }
        public String toString() { return "(" + premier + ", " + second + ")"; }
    }
    static class Pile<T> {
        private Object[] elements = new Object[4];
        private int taille;
        void empile(T x) {
            if (taille == elements.length) {
                Object[] t = new Object[taille * 2];
                for (int i = 0; i < taille; i++) t[i] = elements[i];
                elements = t;
            }
            elements[taille++] = x;
        }
        @SuppressWarnings("unchecked")
        T depile() { return (T) elements[--taille]; }
        boolean vide() { return taille == 0; }
    }
    static <T extends Comparable<T>> T maximum(T[] t) {
        T m = t[0];
        for (T x : t) if (x.compareTo(m) > 0) m = x;
        return m;
    }
    public static void main(String[] args) {
        Paire<String, Integer> p = new Paire<>("age", 42);
        System.out.println(p + " -> " + p.premier().length() + " lettres, " + (p.second() + 1));
        Pile<String> pile = new Pile<>();
        for (String s : new String[] { "un", "deux", "trois", "quatre", "cinq" }) pile.empile(s);
        StringBuilder sb = new StringBuilder();
        while (!pile.vide()) sb.append(pile.depile()).append(' ');
        System.out.println("Pile : " + sb);
        Integer[] nombres = { 3, 17, 5, 11 };
        System.out.println("Maximum : " + maximum(nombres));
        System.out.println("Maximum : " + maximum(new String[] { "poire", "abricot", "raisin" }));
    }
}

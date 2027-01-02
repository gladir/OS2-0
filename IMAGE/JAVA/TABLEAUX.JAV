// TABLEAUX.JAV - tableaux a une et deux dimensions, tri, recherche
public class Tableaux {
    static void tri(int[] t) {
        for (int i = 1; i < t.length; i++) {
            int x = t[i], j = i - 1;
            while (j >= 0 && t[j] > x) { t[j + 1] = t[j]; j--; }
            t[j + 1] = x;
        }
    }
    static int cherche(int[] t, int v) {
        int g = 0, d = t.length - 1;
        while (g <= d) {
            int m = (g + d) / 2;
            if (t[m] == v) return m;
            if (t[m] < v) g = m + 1; else d = m - 1;
        }
        return -1;
    }
    static String texte(int[] t) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < t.length; i++) { if (i > 0) sb.append(", "); sb.append(t[i]); }
        return sb.append("]").toString();
    }
    public static void main(String[] args) {
        int[] t = { 42, 7, 19, 3, 88, 21, 56 };
        System.out.println("Avant : " + texte(t));
        tri(t);
        System.out.println("Apres : " + texte(t));
        System.out.println("Position de 21 : " + cherche(t, 21));
        int[][] table = new int[5][5];
        for (int i = 0; i < 5; i++)
            for (int j = 0; j < 5; j++)
                table[i][j] = (i + 1) * (j + 1);
        for (int[] ligne : table) {
            StringBuilder sb = new StringBuilder();
            for (int v : ligne) {
                String s = "   " + v;
                sb.append(s.substring(s.length() - 4));
            }
            System.out.println(sb);
        }
        char[] lettres = new char[26];
        for (int i = 0; i < 26; i++) lettres[i] = (char) ('A' + i);
        System.out.println(new String(lettres));
        String[] jours = { "lundi", "mardi", "mercredi" };
        System.out.println(jours.length + " jours, le dernier : " + jours[jours.length - 1]);
        boolean[] crible = new boolean[30];
        int n = 0;
        for (int i = 2; i < 30; i++) if (!crible[i]) { n++; for (int j = i * i; j < 30; j += i) crible[j] = true; }
        System.out.println(n + " nombres premiers < 30");
    }
}

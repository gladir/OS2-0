// BOUCLES.JAV - for, while, do-while, break, continue et etiquettes
public class Boucles {
    public static void main(String[] args) {
        int somme = 0;
        for (int i = 1; i <= 10; i++) somme += i;
        System.out.println("Somme de 1 a 10 = " + somme);

        int n = 27, etapes = 0;
        while (n != 1) {
            n = (n % 2 == 0) ? n / 2 : 3 * n + 1;
            etapes++;
        }
        System.out.println("Collatz(27) : " + etapes + " etapes");

        int k = 0;
        do { k += 3; } while (k < 20);
        System.out.println("Premier multiple de 3 >= 20 : " + k);

        StringBuilder premiers = new StringBuilder();
        exterieur:
        for (int p = 2; p < 50; p++) {
            for (int d = 2; d * d <= p; d++) {
                if (p % d == 0) continue exterieur;
            }
            premiers.append(p).append(' ');
        }
        System.out.println("Nombres premiers < 50 : " + premiers.toString().trim());

        long f = 1;
        for (int i = 2; i <= 20; i++) f *= i;
        System.out.println("20! = " + f);

        for (int ligne = 1; ligne <= 5; ligne++) {
            StringBuilder sb = new StringBuilder();
            for (int c = 0; c < ligne; c++) sb.append('*');
            System.out.println(sb);
        }
    }
}

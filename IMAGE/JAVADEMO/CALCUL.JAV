/* Calcul : entiers, long, double et la classe Math */
public class Calcul {
  static long factorielle(int n) { return n <= 1 ? 1 : n * factorielle(n - 1); }

  static boolean premier(int n) {
    if (n < 2) return false;
    for (int d = 2; d * d <= n; d++) if (n % d == 0) return false;
    return true;
  }

  public static void main(String[] args) {
    for (int i = 0; i <= 20; i += 5)
      System.out.println(i + "! = " + factorielle(i));
    StringBuilder sb = new StringBuilder("Nombres premiers :");
    for (int i = 2; i < 60; i++) if (premier(i)) sb.append(' ').append(i);
    System.out.println(sb);
    double somme = 0;
    for (int k = 1; k <= 1000; k++) somme += 1.0 / ((double) k * k);
    System.out.println("Somme des 1/k^2 = " + somme);
    System.out.println("pi ~ " + Math.sqrt(6 * somme) + " (Math.PI = " + Math.PI + ")");
    System.out.println("sin(1) = " + Math.sin(1) + ", e = " + Math.exp(1) + ", racine de 2 = " + Math.sqrt(2));
    System.out.println(String.format("Format : %.3f | %8.2f | %e | %x", Math.PI, 1234.5678, 6.02214076e23, 255));
    System.out.println("Limites : " + Integer.MAX_VALUE + " " + Long.MIN_VALUE + " " + (Integer.MAX_VALUE + 1));
    System.out.println("0.1 + 0.2 = " + (0.1 + 0.2) + ", 1/0 = " + (1.0 / 0) + ", 0/0 = " + (0.0 / 0));
  }
}

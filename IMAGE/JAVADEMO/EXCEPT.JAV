/* Except : exceptions, finally, exceptions a soi et pile d'appels */
public class Except {
  static class SoldeInsuffisant extends Exception {
    SoldeInsuffisant(String message) { super(message); }
  }

  static int solde = 100;

  static void retirer(int montant) throws SoldeInsuffisant {
    if (montant > solde) throw new SoldeInsuffisant("solde de " + solde + " $, retrait de " + montant + " $");
    solde -= montant;
  }

  public static void main(String[] args) {
    try {
      retirer(30);
      retirer(90);
    } catch (SoldeInsuffisant e) {
      System.out.println("Refuse : " + e.getMessage());
    } finally {
      System.out.println("Solde final : " + solde + " $");
    }
    try {
      int[] t = new int[3];
      t[5] = 1;
    } catch (ArrayIndexOutOfBoundsException e) {
      System.out.println("Indice : " + e.getMessage());
    }
    try {
      Object o = "texte";
      Integer i = (Integer) o;
    } catch (ClassCastException e) {
      System.out.println("Conversion : " + e.getClass().getSimpleName());
    }
    try {
      System.out.println(Integer.parseInt("12a"));
    } catch (NumberFormatException e) {
      System.out.println("Nombre : " + e.getMessage());
    }
    String s = null;
    System.out.println("Longueur : " + s.length());
  }
}

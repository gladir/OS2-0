/* Bonjour : premier programme Java pour OS2-Zero (JAVA Bonjour) */
public class Bonjour {
  public static void main(String[] args) {
    System.out.println("Bonjour, OS2-Zero !");
    System.out.println("Java " + System.getProperty("java.version") + " sur "
      + System.getProperty("os.name"));
    if (args.length > 0) {
      System.out.println("Arguments : " + String.join(", ", args));
    }
  }
}

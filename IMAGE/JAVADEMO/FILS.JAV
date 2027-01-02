/* Fils : Threads Java, synchronized, wait/notify et Thread.sleep */
public class Fils {
  static int compteur = 0;
  static final Object verrou = new Object();

  public static void main(String[] args) throws InterruptedException {
    Thread[] t = new Thread[4];
    for (int i = 0; i < t.length; i++) {
      final int n = i + 1;
      t[i] = new Thread(() -> {
        for (int k = 0; k < 10000; k++) synchronized (verrou) { compteur++; }
      }, "calcul-" + n);
      t[i].start();
    }
    for (Thread x : t) x.join();
    System.out.println("Compteur : " + compteur + " (attendu 40000)");

    final int[] boite = new int[1];
    Thread producteur = new Thread(() -> {
      for (int i = 1; i <= 5; i++) {
        synchronized (boite) {
          while (boite[0] != 0) try { boite.wait(); } catch (InterruptedException e) { return; }
          boite[0] = i;
          boite.notifyAll();
        }
      }
    });
    producteur.start();
    int somme = 0;
    for (int i = 1; i <= 5; i++) {
      synchronized (boite) {
        while (boite[0] == 0) boite.wait();
        System.out.println("Recu : " + boite[0]);
        somme += boite[0];
        boite[0] = 0;
        boite.notifyAll();
      }
    }
    producteur.join();
    System.out.println("Somme : " + somme);
    long debut = System.currentTimeMillis();
    Thread.sleep(300);
    long duree = System.currentTimeMillis() - debut;
    System.out.println("Thread.sleep(300) : " + (duree >= 290 && duree < 1000 ? "ok" : duree + " ms"));
  }
}

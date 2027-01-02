// ERREURS.JAV - trois erreurs voulues : JAVAC les signale comme le javac
// du JDK (fichier:ligne, message, ligne fautive et position)
public class Erreurs {
    public static void main(String[] args) {
        int n = "dix";
        String s = inconnu + 1;
        System.out.printn("fin " + n + s);
    }
}

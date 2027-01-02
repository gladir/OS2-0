// BONJOUR.JAV - le premier programme Java sous OS2-Zero
public class Bonjour {
    public static void main(String[] args) {
        System.out.println("Bonjour, OS2-Zero !");
        System.out.println("Java tourne sous OS/2, Windows et DOS.");
        if (args.length > 0) {
            System.out.println("Premier argument : " + args[0]);
        }
    }
}

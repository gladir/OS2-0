// CHAINES.JAV - la classe String et StringBuilder
public class Chaines {
    public static void main(String[] args) {
        String s = "OS/2 Warp";
        System.out.println("Longueur : " + s.length());
        System.out.println("Majuscules : " + s.toUpperCase());
        System.out.println("Minuscules : " + s.toLowerCase());
        System.out.println("Sous-chaine : " + s.substring(5));
        System.out.println("Position de 'Warp' : " + s.indexOf("Warp"));
        System.out.println("Remplace : " + s.replace('/', '-'));
        System.out.println("Commence par OS ? " + s.startsWith("OS"));
        System.out.println("Egale ? " + s.equals("OS/2 " + "Warp"));
        System.out.println("Compare : " + "abc".compareTo("abd"));
        String phrase = "le petit chat dort";
        String[] mots = phrase.split(" ");
        StringBuilder inverse = new StringBuilder();
        for (int i = mots.length - 1; i >= 0; i--) {
            inverse.append(mots[i]);
            if (i > 0) inverse.append(' ');
        }
        System.out.println("Mots inverses : " + inverse);
        System.out.println("A l'envers : " + new StringBuilder(s).reverse());
        int voyelles = 0;
        for (char c : phrase.toCharArray()) if ("aeiouy".indexOf(c) >= 0) voyelles++;
        System.out.println("Voyelles : " + voyelles);
        System.out.println("Entier : " + Integer.parseInt("1234") * 2);
        System.out.println("Hexa : " + Integer.toHexString(255) + ", binaire : " + Integer.toBinaryString(10));
        String t = "  espaces  ";
        System.out.println("[" + t.trim() + "]");
        switch (s.substring(0, 4)) {
            case "OS/2": System.out.println("C'est OS/2 !"); break;
            default: System.out.println("Autre systeme");
        }
    }
}

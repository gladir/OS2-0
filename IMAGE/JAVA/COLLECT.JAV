// COLLECT.JAV - collections : ArrayList, HashMap, iterateurs, tri
import java.util.*;

public class Collect {
    public static void main(String[] args) {
        List<String> fruits = new ArrayList<>();
        fruits.add("pomme"); fruits.add("banane"); fruits.add("cerise"); fruits.add("abricot");
        System.out.println("Liste : " + fruits + " (" + fruits.size() + " elements)");
        Collections.sort(fruits);
        System.out.println("Triee : " + fruits);
        fruits.remove("banane");
        System.out.println("Sans banane : " + fruits + ", contient cerise ? " + fruits.contains("cerise"));
        Map<String, Integer> compte = new HashMap<>();
        String texte = "le chat et le chien et le lapin";
        for (String mot : texte.split(" ")) {
            Integer n = compte.get(mot);
            compte.put(mot, n == null ? 1 : n + 1);
        }
        System.out.println("'le' apparait " + compte.get("le") + " fois, 'et' " + compte.get("et") + " fois");
        List<String> cles = new ArrayList<>(compte.keySet());
        Collections.sort(cles);
        for (String c : cles) System.out.println("  " + c + " = " + compte.get(c));
        List<Integer> carres = new ArrayList<>();
        for (int i = 1; i <= 6; i++) carres.add(i * i);
        int somme = 0;
        Iterator<Integer> it = carres.iterator();
        while (it.hasNext()) somme += it.next();
        System.out.println("Carres : " + carres + ", somme " + somme);
    }
}

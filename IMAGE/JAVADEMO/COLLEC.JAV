/* Collec : ArrayList, HashMap, TreeMap, lambdas et flux (streams) */
import java.util.*;
import java.util.stream.*;

public class Collec {
  record Ville(String nom, int habitants) {}

  public static void main(String[] args) {
    List<Ville> villes = new ArrayList<>();
    villes.add(new Ville("Montreal", 1762949));
    villes.add(new Ville("Quebec", 549459));
    villes.add(new Ville("Laval", 438366));
    villes.add(new Ville("Gatineau", 291041));
    villes.add(new Ville("Sherbrooke", 172950));
    villes.sort(Comparator.comparing(Ville::nom));
    for (Ville v : villes) System.out.println(v.nom() + " : " + v.habitants());
    int total = villes.stream().mapToInt(Ville::habitants).sum();
    System.out.println("Total : " + total);
    List<String> grandes = villes.stream().filter(v -> v.habitants() > 400000)
      .map(v -> v.nom().toUpperCase()).collect(Collectors.toList());
    System.out.println("Plus de 400 000 : " + grandes);
    Map<Character, Integer> lettres = new TreeMap<>();
    for (char c : "presentation manager".toCharArray())
      if (c != ' ') lettres.merge(c, 1, Integer::sum);
    System.out.println("Lettres : " + lettres);
    Map<String, List<Integer>> carres = new HashMap<>();
    carres.put("pairs", IntStream.rangeClosed(1, 10).filter(i -> i % 2 == 0).map(i -> i * i).boxed().toList());
    carres.put("impairs", IntStream.rangeClosed(1, 10).filter(i -> i % 2 == 1).map(i -> i * i).boxed().toList());
    System.out.println("Carres pairs : " + carres.get("pairs") + ", impairs : " + carres.get("impairs"));
    Deque<Integer> pile = new ArrayDeque<>();
    for (int i = 1; i <= 5; i++) pile.push(i);
    System.out.print("Pile :");
    while (!pile.isEmpty()) System.out.print(" " + pile.pop());
    System.out.println();
  }
}

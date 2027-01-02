// LAMBDAS.JAV - expressions lambda et interfaces fonctionnelles
import java.util.function.*;

public class Lambdas {
    interface Operation { int applique(int a, int b); }
    static int calcule(Operation op, int a, int b) { return op.applique(a, b); }
    static int carre(int x) { return x * x; }
    public static void main(String[] args) {
        Operation plus = (a, b) -> a + b;
        Operation fois = (a, b) -> a * b;
        System.out.println("7 + 5 = " + calcule(plus, 7, 5));
        System.out.println("7 * 5 = " + calcule(fois, 7, 5));
        System.out.println("7 - 5 = " + calcule((a, b) -> a - b, 7, 5));
        Function<Integer, Integer> f = Lambdas::carre;
        Function<Integer, Integer> g = x -> x + 1;
        System.out.println("carre(g(4)) = " + f.apply(g.apply(4)));
        Predicate<String> court = s -> s.length() < 5;
        System.out.println("\"chat\" est court ? " + court.test("chat"));
        final int base = 100;
        Supplier<String> message = () -> "base vaut " + base;
        System.out.println(message.get());
        Runnable r = () -> System.out.println("Runnable execute");
        r.run();
        BiFunction<String, Integer, String> repete = (s, n) -> {
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < n; i++) sb.append(s);
            return sb.toString();
        };
        System.out.println(repete.apply("ab", 3));
    }
}

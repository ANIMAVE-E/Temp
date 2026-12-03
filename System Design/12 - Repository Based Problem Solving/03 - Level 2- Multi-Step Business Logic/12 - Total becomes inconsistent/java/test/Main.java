import java.util.*;

public class Main {
  static boolean runCase(List<PricingService.Item> items, double expectedTotal) {
    PricingService svc = new PricingService();
    double result = svc.calculateTotal(items);
    return Math.abs(result - expectedTotal) < 1e-9;
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(Arrays.asList(new PricingService.Item("w", 5, 10)), 40);
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList(new PricingService.Item("w", 3, 10), new PricingService.Item("w", 2, 10)), 40);
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(Arrays.asList(
      new PricingService.Item("w", 1, 10), new PricingService.Item("w", 1, 10),
      new PricingService.Item("w", 1, 10), new PricingService.Item("w", 1, 10),
      new PricingService.Item("w", 1, 10)), 40);
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

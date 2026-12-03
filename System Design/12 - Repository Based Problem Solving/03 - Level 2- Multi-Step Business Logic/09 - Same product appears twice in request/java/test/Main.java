import java.util.*;

public class Main {
  static boolean runCase(List<OrderService.Item> items, Map<String, Integer> expectedMerged) {
    OrderService svc = new OrderService();
    Map<String, Integer> result = svc.getMergedQuantities(items);
    return result.equals(expectedMerged);
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(
      Arrays.asList(new OrderService.Item("w", 2)),
      new LinkedHashMap<String, Integer>() {{ put("w", 2); }});
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(
      Arrays.asList(new OrderService.Item("w", 2), new OrderService.Item("w", 3)),
      new LinkedHashMap<String, Integer>() {{ put("w", 5); }});
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(
      Arrays.asList(new OrderService.Item("w", 1), new OrderService.Item("x", 2), new OrderService.Item("w", 4)),
      new LinkedHashMap<String, Integer>() {{ put("w", 5); put("x", 2); }});
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

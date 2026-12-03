import java.util.*;

public class Main {
  static boolean runCase(List<OrderService.Item> items, List<OrderService.Summary> expectedSummary) {
    OrderService svc = new OrderService();
    List<OrderService.Summary> result = svc.getOrderSummary(items);
    return result.equals(expectedSummary);
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(
      Arrays.asList(new OrderService.Item("w", 2), new OrderService.Item("x", 1)),
      Arrays.asList(new OrderService.Summary("w", 2), new OrderService.Summary("x", 1)));
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(
      Arrays.asList(new OrderService.Item("w", 2), new OrderService.Item("w", 3)),
      Arrays.asList(new OrderService.Summary("w", 5)));
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(
      Arrays.asList(new OrderService.Item("w", 1), new OrderService.Item("x", 2), new OrderService.Item("w", 4)),
      Arrays.asList(new OrderService.Summary("w", 5), new OrderService.Summary("x", 2)));
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

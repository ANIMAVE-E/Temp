import java.util.*;

public class Main {
  static boolean runCase(List<String> orderIds, List<String> existingIds, Map<String, Integer> expectedCounts) {
    OrderRepository repo = new OrderRepository();
    for (String oid : existingIds) repo.addOrder(new Order(oid));
    ShippingService svc = new ShippingService(repo);
    svc.markShipped(orderIds);
    for (String oid : existingIds) {
      if (repo.findById(oid).shipmentCount != expectedCounts.get(oid)) return false;
    }
    return true;
  }

  public static void main(String[] args) {
    int passed = 0;
    int total = 3;

    boolean p1 = runCase(Arrays.asList("A", "B"), Arrays.asList("A", "B"), Map.of("A", 1, "B", 1));
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList("A", "A", "B"), Arrays.asList("A", "B"), Map.of("A", 1, "B", 1));
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(Arrays.asList("A", "A", "A"), Arrays.asList("A"), Map.of("A", 1));
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

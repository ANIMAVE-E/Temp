import java.util.*;

public class Main {
  static boolean runCase(Map<String, Integer> initialStock, List<InventoryService.Item> items, String expectedResult, Map<String, Integer> expectedStock) {
    InventoryRepository repo = new InventoryRepository(initialStock);
    InventoryService svc = new InventoryService(repo);
    String result = svc.deductForOrder(items);
    if (!result.equals(expectedResult)) return false;
    for (Map.Entry<String, Integer> e : expectedStock.entrySet()) {
      if (repo.getStock(e.getKey()) != e.getValue()) return false;
    }
    return true;
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    Map<String, Integer> stock1 = new HashMap<>(); stock1.put("w", 5);
    Map<String, Integer> exp1 = new HashMap<>(); exp1.put("w", 2);
    boolean p1 = runCase(stock1, Arrays.asList(new InventoryService.Item("w", 3)), "DEDUCTED", exp1);
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    Map<String, Integer> stock2 = new HashMap<>(); stock2.put("w", 5);
    Map<String, Integer> exp2 = new HashMap<>(); exp2.put("w", 5);
    boolean f1 = runCase(stock2, Arrays.asList(new InventoryService.Item("w", 3), new InventoryService.Item("w", 3)), "INSUFFICIENT_STOCK", exp2);
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    Map<String, Integer> stock3 = new HashMap<>(); stock3.put("w", 5);
    Map<String, Integer> exp3 = new HashMap<>(); exp3.put("w", 5);
    boolean f2 = runCase(stock3, Arrays.asList(new InventoryService.Item("w", 2), new InventoryService.Item("w", 2), new InventoryService.Item("w", 2)), "INSUFFICIENT_STOCK", exp3);
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

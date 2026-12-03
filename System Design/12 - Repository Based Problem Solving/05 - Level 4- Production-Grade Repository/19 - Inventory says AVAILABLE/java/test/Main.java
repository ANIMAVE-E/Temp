public class Main {
  static boolean caseP1() {
    InventoryRepository repo = new InventoryRepository();
    repo.setStock("sku1", 10);
    InventoryService svc = new InventoryService(repo);
    String result = svc.reserveStock("order1", "sku1", 10);
    return "RESERVED".equals(result);
  }

  static boolean caseF1() {
    InventoryRepository repo = new InventoryRepository();
    repo.setStock("sku1", 10);
    InventoryService svc = new InventoryService(repo);
    svc.reserveStock("order1", "sku1", 10);
    return repo.getStock("sku1") == 0;
  }

  static boolean caseF2() {
    InventoryRepository repo = new InventoryRepository();
    repo.setStock("sku2", 5);
    InventoryService svc = new InventoryService(repo);
    String first = svc.reserveStock("order1", "sku2", 5);
    String second = svc.reserveStock("order2", "sku2", 5);
    return "RESERVED".equals(first) && "INSUFFICIENT_STOCK".equals(second);
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = caseP1();
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = caseF1();
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = caseF2();
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

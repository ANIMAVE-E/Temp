public class Main {
  static boolean caseP1() {
    OrderRepository repo = new OrderRepository();
    repo.createOrder("order1", "SKU-1", 0);
    ConsumerService svc = new ConsumerService(repo);
    String result = svc.handleEvent("order1");
    return "SKU-1".equals(result);
  }

  static boolean caseF1() {
    OrderRepository repo = new OrderRepository();
    repo.createOrder("order1", "SKU-1", 2);
    ConsumerService svc = new ConsumerService(repo);
    String result = svc.handleEvent("order1");
    return "SKU-1".equals(result);
  }

  static boolean caseF2() {
    OrderRepository repo = new OrderRepository();
    repo.createOrder("order2", "SKU-2", 3);
    ConsumerService svc = new ConsumerService(repo);
    String result = svc.handleEvent("order2");
    return "SKU-2".equals(result);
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

public class Main {
  static boolean caseP1() {
    OrderRepository repo = new OrderRepository();
    OrderService svc = new OrderService(repo);
    String status = svc.finalizeOrder("order1", false, false);
    return "CANCELLED".equals(status) && "CANCELLED".equals(repo.getOrderStatus("order1"));
  }

  static boolean caseF1() {
    OrderRepository repo = new OrderRepository();
    OrderService svc = new OrderService(repo);
    String status = svc.finalizeOrder("order2", true, true);
    return "CONFIRMED".equals(status) && "CONFIRMED".equals(repo.getOrderStatus("order2"));
  }

  static boolean caseF2() {
    OrderRepository repo = new OrderRepository();
    OrderService svc = new OrderService(repo);
    String status = svc.finalizeOrder("order3", true, true);
    return "CONFIRMED".equals(status) && "CONFIRMED".equals(repo.getOrderStatus("order3"));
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

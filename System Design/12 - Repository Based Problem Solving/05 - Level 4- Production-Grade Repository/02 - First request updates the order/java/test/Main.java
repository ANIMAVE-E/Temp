public class Main {
  static boolean caseP1() {
    OrderRepository repo = new OrderRepository();
    repo.createOrder("order1", "Alice");
    WebhookService svc = new WebhookService(repo);
    svc.handleWebhook("order1", 100);
    OrderRepository.Order order = repo.getOrder("order1");
    return order.status.equals("PAID") && order.amountPaid == 100;
  }

  static boolean caseF1() {
    OrderRepository repo = new OrderRepository();
    repo.createOrder("order1", "Alice");
    WebhookService svc = new WebhookService(repo);
    svc.handleWebhook("order1", 100);
    OrderRepository.Order order = repo.getOrder("order1");
    return order.status.equals("PAID") && order.amountPaid == 100 && "Alice".equals(order.customerName);
  }

  static boolean caseF2() {
    OrderRepository repo = new OrderRepository();
    repo.createOrder("order2", "Bob");
    WebhookService svc = new WebhookService(repo);
    svc.handleWebhook("order2", 250);
    OrderRepository.Order order = repo.getOrder("order2");
    return order.status.equals("PAID") && order.amountPaid == 250 && "Bob".equals(order.customerName);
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

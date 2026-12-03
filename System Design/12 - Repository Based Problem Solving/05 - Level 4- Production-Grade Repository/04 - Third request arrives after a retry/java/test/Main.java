public class Main {
  static boolean caseP1() {
    OrderRepository repo = new OrderRepository();
    repo.createOrder("order1", "PENDING");
    WebhookService svc = new WebhookService(repo);
    String result = svc.handleWebhook("order1", 100);
    return result.equals("UPDATED") && repo.getTotalRevenue() == 100;
  }

  static boolean caseF1() {
    OrderRepository repo = new OrderRepository();
    repo.createOrder("order1", "PENDING");
    WebhookService svc = new WebhookService(repo);
    String first = svc.handleWebhook("order1", 100);
    String secondRetry = svc.handleWebhook("order1", 100);
    String thirdRetry = svc.handleWebhook("order1", 100);
    return first.equals("UPDATED") && secondRetry.equals("ALREADY_PROCESSED") && thirdRetry.equals("ALREADY_PROCESSED") && repo.getTotalRevenue() == 100;
  }

  static boolean caseF2() {
    OrderRepository repo = new OrderRepository();
    repo.createOrder("order2", "PENDING");
    WebhookService svc = new WebhookService(repo);
    String first = svc.handleWebhook("order2", 300);
    String secondRetry = svc.handleWebhook("order2", 300);
    String thirdRetry = svc.handleWebhook("order2", 300);
    return first.equals("UPDATED") && secondRetry.equals("ALREADY_PROCESSED") && thirdRetry.equals("ALREADY_PROCESSED") && repo.getTotalRevenue() == 300;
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

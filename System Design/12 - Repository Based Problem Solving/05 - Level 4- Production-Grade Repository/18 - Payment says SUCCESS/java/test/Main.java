public class Main {
  static boolean caseP1() {
    PaymentRepository repo = new PaymentRepository();
    PaymentService svc = new PaymentService(repo);
    String result = svc.processPayment("order1", 100, true);
    return "SUCCESS".equals(result) && "SUCCESS".equals(repo.getPaymentStatus("order1"));
  }

  static boolean caseF1() {
    PaymentRepository repo = new PaymentRepository();
    PaymentService svc = new PaymentService(repo);
    String result = svc.processPayment("order2", 100, false);
    return "FAILED".equals(result) && "FAILED".equals(repo.getPaymentStatus("order2"));
  }

  static boolean caseF2() {
    PaymentRepository repo = new PaymentRepository();
    PaymentService svc = new PaymentService(repo);
    String result = svc.processPayment("order3", 0, true);
    return "FAILED".equals(result) && "FAILED".equals(repo.getPaymentStatus("order3"));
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

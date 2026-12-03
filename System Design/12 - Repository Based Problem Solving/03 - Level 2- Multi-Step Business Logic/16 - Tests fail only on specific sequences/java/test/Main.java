public class Main {
  static boolean caseP1() {
    PaymentRepository repo = new PaymentRepository();
    repo.createPayment("p1");
    PaymentService svc = new PaymentService(repo);
    svc.authorize("p1");
    String result = svc.capture("p1");
    return result.equals("CAPTURED") && repo.getState("p1").equals("CAPTURED");
  }

  static boolean caseF1() {
    PaymentRepository repo = new PaymentRepository();
    repo.createPayment("p1");
    PaymentService svc = new PaymentService(repo);
    svc.authorize("p1");
    svc.cancel("p1");
    String result = svc.capture("p1");
    return result.equals("INVALID_TRANSITION") && repo.getState("p1").equals("CANCELLED");
  }

  static boolean caseF2() {
    PaymentRepository repo = new PaymentRepository();
    repo.createPayment("p2");
    PaymentService svc = new PaymentService(repo);
    svc.authorize("p2");
    svc.cancel("p2");
    String result = svc.capture("p2");
    return result.equals("INVALID_TRANSITION") && repo.getState("p2").equals("CANCELLED");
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

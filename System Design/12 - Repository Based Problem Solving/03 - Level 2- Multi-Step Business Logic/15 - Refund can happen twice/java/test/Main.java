public class Main {
  static boolean caseP1() {
    PaymentRepository repo = new PaymentRepository();
    repo.createPayment("p1", "CAPTURED", 100);
    PaymentService svc = new PaymentService(repo);
    String result = svc.refund("p1");
    return result.equals("REFUNDED") && repo.getWalletBalance() == 100;
  }

  static boolean caseF1() {
    PaymentRepository repo = new PaymentRepository();
    repo.createPayment("p1", "CAPTURED", 100);
    PaymentService svc = new PaymentService(repo);
    svc.refund("p1");
    String secondResult = svc.refund("p1");
    return secondResult.equals("ALREADY_REFUNDED") && repo.getWalletBalance() == 100;
  }

  static boolean caseF2() {
    PaymentRepository repo = new PaymentRepository();
    repo.createPayment("p2", "CAPTURED", 250);
    PaymentService svc = new PaymentService(repo);
    svc.refund("p2");
    svc.refund("p2");
    String thirdResult = svc.refund("p2");
    return thirdResult.equals("ALREADY_REFUNDED") && repo.getWalletBalance() == 250;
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

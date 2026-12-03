public class Main {
  static boolean caseP1() {
    WalletRepository repo = new WalletRepository(100);
    WalletService svc = new WalletService(repo);
    String result = svc.withdraw(30);
    return result.equals("WITHDRAWN") && repo.getBalance() == 70;
  }

  static boolean caseF1() {
    WalletRepository repo = new WalletRepository(100);
    WalletService svc = new WalletService(repo);
    svc.withdraw(30);
    svc.withdraw(20);
    return repo.getBalance() == 50;
  }

  static boolean caseF2() {
    WalletRepository repo = new WalletRepository(100);
    WalletService svc = new WalletService(repo);
    svc.withdraw(10);
    svc.withdraw(20);
    svc.withdraw(30);
    return repo.getBalance() == 40;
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

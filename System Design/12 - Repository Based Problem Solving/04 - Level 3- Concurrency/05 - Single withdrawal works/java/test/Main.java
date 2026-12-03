public class Main {
  static boolean runCase(int startingBalance, int amount, String expectedResult, int expectedBalance) {
    WalletRepository repo = new WalletRepository(startingBalance);
    WalletService svc = new WalletService(repo);
    String result = svc.withdraw(amount);
    return result.equals(expectedResult) && repo.getBalance() == expectedBalance;
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(100, 30, "WITHDRAWN", 70);
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(100, 100, "WITHDRAWN", 0);
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(50, 50, "WITHDRAWN", 0);
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

import java.util.concurrent.*;

public class Main {
  static class Result {
    String rDep, rWd; int finalBalance;
  }

  static Result runDepositAndWithdrawConcurrently(int initialBalance, int depositAmount, int withdrawAmount) throws InterruptedException {
    WalletRepository repo = new WalletRepository(initialBalance);
    CyclicBarrier barrier = new CyclicBarrier(2);
    WalletService svc = new WalletService(repo, barrier);
    Result result = new Result();

    Thread t1 = new Thread(() -> { result.rDep = svc.deposit(depositAmount); });
    Thread t2 = new Thread(() -> { result.rWd = svc.withdraw(withdrawAmount); });
    t1.start();
    t2.start();
    t1.join();
    t2.join();
    result.finalBalance = repo.getBalance();
    return result;
  }

  static boolean caseP1() {
    WalletRepository repo = new WalletRepository(100);
    WalletService svc = new WalletService(repo, new CyclicBarrier(1));
    String result = svc.deposit(50);
    return result.equals("DEPOSITED") && repo.getBalance() == 150;
  }

  static boolean caseF1() throws InterruptedException {
    Result result = runDepositAndWithdrawConcurrently(100, 50, 30);
    return result.rDep.equals("DEPOSITED") && result.rWd.equals("WITHDRAWN") && result.finalBalance == 120;
  }

  static boolean caseF2() throws InterruptedException {
    Result result = runDepositAndWithdrawConcurrently(200, 80, 60);
    return result.rDep.equals("DEPOSITED") && result.rWd.equals("WITHDRAWN") && result.finalBalance == 220;
  }

  public static void main(String[] args) throws InterruptedException {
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

import java.util.concurrent.*;

public class Main {
  static class Result {
    String r1, r2; int finalBalance;
  }

  static Result runTwoConcurrent(int initialBalance, int amount1, int amount2) throws InterruptedException {
    WalletRepository repo = new WalletRepository(initialBalance);
    CyclicBarrier barrier = new CyclicBarrier(2);
    WalletService svc = new WalletService(repo, barrier);
    Result result = new Result();

    Thread t1 = new Thread(() -> { result.r1 = svc.withdraw(amount1); });
    Thread t2 = new Thread(() -> { result.r2 = svc.withdraw(amount2); });
    t1.start();
    t2.start();
    t1.join();
    t2.join();
    result.finalBalance = repo.getBalance();
    return result;
  }

  static boolean caseP1() throws InterruptedException {
    WalletRepository repo = new WalletRepository(100);
    WalletService svc = new WalletService(repo, new CyclicBarrier(1));
    String result = svc.withdraw(30);
    return result.equals("WITHDRAWN") && repo.getBalance() == 70;
  }

  static boolean caseF1() throws InterruptedException {
    Result result = runTwoConcurrent(100, 30, 20);
    return result.r1.equals("WITHDRAWN") && result.r2.equals("WITHDRAWN") && result.finalBalance == 50;
  }

  static boolean caseF2() throws InterruptedException {
    Result result = runTwoConcurrent(200, 50, 70);
    return result.r1.equals("WITHDRAWN") && result.r2.equals("WITHDRAWN") && result.finalBalance == 80;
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

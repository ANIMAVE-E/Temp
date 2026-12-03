import java.util.*;
import java.util.concurrent.*;

public class Main {
  static class Result {
    String r1, r2; int finalStock;
  }

  static Result runTwoConcurrent(int initialStock, int qty1, int qty2) throws InterruptedException {
    InventoryRepository repo = new InventoryRepository(initialStock);
    CyclicBarrier barrier = new CyclicBarrier(2);
    OrderService svc = new OrderService(repo, barrier);
    Result result = new Result();

    Thread t1 = new Thread(() -> { result.r1 = svc.placeOrder(qty1); });
    Thread t2 = new Thread(() -> { result.r2 = svc.placeOrder(qty2); });
    t1.start();
    t2.start();
    t1.join();
    t2.join();
    result.finalStock = repo.getStock();
    return result;
  }

  static boolean caseP1() throws InterruptedException {
    Result result = runTwoConcurrent(10, 2, 2);
    return result.r1.equals("RESERVED") && result.r2.equals("RESERVED") && result.finalStock == 6;
  }

  static boolean caseF1() throws InterruptedException {
    Result result = runTwoConcurrent(2, 2, 2);
    long reserved = Arrays.asList(result.r1, result.r2).stream().filter(r -> r.equals("RESERVED")).count();
    long insufficient = Arrays.asList(result.r1, result.r2).stream().filter(r -> r.equals("INSUFFICIENT_STOCK")).count();
    return reserved == 1 && insufficient == 1 && result.finalStock == 0;
  }

  static boolean caseF2() throws InterruptedException {
    Result result = runTwoConcurrent(3, 3, 2);
    long reserved = Arrays.asList(result.r1, result.r2).stream().filter(r -> r.equals("RESERVED")).count();
    long insufficient = Arrays.asList(result.r1, result.r2).stream().filter(r -> r.equals("INSUFFICIENT_STOCK")).count();
    return reserved == 1 && insufficient == 1 && result.finalStock >= 0;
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

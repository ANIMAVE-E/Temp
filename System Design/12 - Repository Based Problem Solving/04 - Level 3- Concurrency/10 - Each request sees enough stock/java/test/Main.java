import java.util.*;
import java.util.concurrent.*;

public class Main {
  static class Result {
    String[] r = new String[3];
    int finalStock;
  }

  static Result runThreeConcurrent(int initialStock, int qty) throws InterruptedException {
    InventoryRepository repo = new InventoryRepository(initialStock);
    CyclicBarrier barrier = new CyclicBarrier(3);
    OrderService svc = new OrderService(repo, barrier);
    Result result = new Result();

    Thread[] threads = new Thread[3];
    for (int i = 0; i < 3; i++) {
      final int idx = i;
      threads[i] = new Thread(() -> { result.r[idx] = svc.placeOrder(qty); });
    }
    for (Thread t : threads) t.start();
    for (Thread t : threads) t.join();
    result.finalStock = repo.getStock();
    return result;
  }

  static boolean caseP1() throws InterruptedException {
    Result result = runThreeConcurrent(10, 2);
    for (String r : result.r) if (!r.equals("RESERVED")) return false;
    return result.finalStock == 4;
  }

  static boolean caseF1() throws InterruptedException {
    Result result = runThreeConcurrent(4, 2);
    long reserved = Arrays.stream(result.r).filter(r -> r.equals("RESERVED")).count();
    long insufficient = Arrays.stream(result.r).filter(r -> r.equals("INSUFFICIENT_STOCK")).count();
    return reserved == 2 && insufficient == 1 && result.finalStock == 0;
  }

  static boolean caseF2() throws InterruptedException {
    Result result = runThreeConcurrent(5, 2);
    long reserved = Arrays.stream(result.r).filter(r -> r.equals("RESERVED")).count();
    long insufficient = Arrays.stream(result.r).filter(r -> r.equals("INSUFFICIENT_STOCK")).count();
    return reserved == 2 && insufficient == 1 && result.finalStock >= 0;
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

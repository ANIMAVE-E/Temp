import java.util.*;
import java.util.concurrent.*;

public class Main {
  static class Result {
    String[] r = new String[3];
    int finalCount;
  }

  static Result runThreeConcurrent(int initialCount) throws InterruptedException {
    TicketRepository repo = new TicketRepository(initialCount);
    CyclicBarrier barrier = new CyclicBarrier(3);
    TicketService svc = new TicketService(repo, barrier);
    Result result = new Result();

    Thread[] threads = new Thread[3];
    for (int i = 0; i < 3; i++) {
      final int idx = i;
      threads[i] = new Thread(() -> { result.r[idx] = svc.buyTicket(); });
    }
    for (Thread t : threads) t.start();
    for (Thread t : threads) t.join();
    result.finalCount = repo.getAvailableTicketCount();
    return result;
  }

  static boolean caseP1() throws InterruptedException {
    Result result = runThreeConcurrent(5);
    for (String r : result.r) if (!r.equals("RESERVED")) return false;
    return result.finalCount == 2;
  }

  static boolean caseF1() throws InterruptedException {
    Result result = runThreeConcurrent(2);
    long reserved = Arrays.stream(result.r).filter(r -> r.equals("RESERVED")).count();
    long soldOut = Arrays.stream(result.r).filter(r -> r.equals("SOLD_OUT")).count();
    return reserved == 2 && soldOut == 1 && result.finalCount == 0;
  }

  static boolean caseF2() throws InterruptedException {
    Result result = runThreeConcurrent(2);
    long reserved = Arrays.stream(result.r).filter(r -> r.equals("RESERVED")).count();
    long soldOut = Arrays.stream(result.r).filter(r -> r.equals("SOLD_OUT")).count();
    return reserved == 2 && soldOut == 1 && result.finalCount == 0;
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

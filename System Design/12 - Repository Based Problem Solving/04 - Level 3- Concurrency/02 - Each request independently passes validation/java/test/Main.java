import java.util.*;
import java.util.concurrent.*;

public class Main {
  static class Result {
    String r1, r2; int finalCount;
  }

  static Result runTwoConcurrent(int initialCount) throws InterruptedException {
    EventRepository repo = new EventRepository(initialCount);
    CyclicBarrier barrier = new CyclicBarrier(2);
    BookingService svc = new BookingService(repo, barrier);
    Result result = new Result();

    Thread t1 = new Thread(() -> { result.r1 = svc.bookSeat(); });
    Thread t2 = new Thread(() -> { result.r2 = svc.bookSeat(); });
    t1.start();
    t2.start();
    t1.join();
    t2.join();
    result.finalCount = repo.getAvailableSeatCount();
    return result;
  }

  static boolean caseP1() throws InterruptedException {
    Result result = runTwoConcurrent(2);
    return result.r1.equals("RESERVED") && result.r2.equals("RESERVED") && result.finalCount == 0;
  }

  static boolean caseF1() throws InterruptedException {
    Result result = runTwoConcurrent(1);
    List<String> sorted = new ArrayList<>(Arrays.asList(result.r1, result.r2));
    Collections.sort(sorted);
    return sorted.equals(Arrays.asList("RESERVED", "SOLD_OUT")) && result.finalCount == 0;
  }

  static boolean caseF2() throws InterruptedException {
    Result result = runTwoConcurrent(1);
    List<String> sorted = new ArrayList<>(Arrays.asList(result.r1, result.r2));
    Collections.sort(sorted);
    return sorted.equals(Arrays.asList("RESERVED", "SOLD_OUT")) && result.finalCount == 0;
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

import java.util.*;
import java.util.concurrent.*;

public class Main {
  static String[] runTwoConcurrent(String seatIdA, String seatIdB) throws InterruptedException {
    SeatRepository repo = new SeatRepository();
    CyclicBarrier barrier = new CyclicBarrier(2);
    SeatService svc = new SeatService(repo, barrier);
    String[] results = new String[2];

    Thread t1 = new Thread(() -> { results[0] = svc.reserveSeat(seatIdA); });
    Thread t2 = new Thread(() -> { results[1] = svc.reserveSeat(seatIdB); });
    t1.start();
    t2.start();
    t1.join();
    t2.join();
    return results;
  }

  static boolean caseP1() throws InterruptedException {
    String[] results = runTwoConcurrent("s0a", "s0b");
    return results[0].equals("RESERVED") && results[1].equals("RESERVED");
  }

  static boolean caseF1() throws InterruptedException {
    String[] results = runTwoConcurrent("s3", "s3");
    List<String> sorted = new ArrayList<>(Arrays.asList(results));
    Collections.sort(sorted);
    return sorted.equals(Arrays.asList("RESERVED", "UNAVAILABLE"));
  }

  static boolean caseF2() throws InterruptedException {
    String[] results = runTwoConcurrent("s4", "s4");
    List<String> sorted = new ArrayList<>(Arrays.asList(results));
    Collections.sort(sorted);
    return sorted.equals(Arrays.asList("RESERVED", "UNAVAILABLE"));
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

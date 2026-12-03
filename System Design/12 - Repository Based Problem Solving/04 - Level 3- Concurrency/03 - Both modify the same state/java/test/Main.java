import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;

public class Main {
  static class Req { String slotId; String userId; Req(String s, String u) { slotId = s; userId = u; } }

  static boolean runCase(List<String> slotIds, List<Req> requests, int expectedSuccesses) throws Exception {
    SlotRepository slotRepo = new SlotRepository();
    for (String s : slotIds) slotRepo.addSlot(s);
    BookingService svc = new BookingService(slotRepo, new BookingRepository());

    int n = requests.size();
    slotRepo.readBarrier = new CyclicBarrier(n);
    svc.midBarrier = new CyclicBarrier(n);

    AtomicInteger successes = new AtomicInteger(0);
    Thread[] threads = new Thread[n];
    for (int i = 0; i < n; i++) {
      final Req r = requests.get(i);
      threads[i] = new Thread(() -> {
        try {
          svc.bookSlot(r.slotId, r.userId);
          successes.incrementAndGet();
        } catch (Exception e) {
          // treated as a failed attempt
        }
      });
    }
    for (Thread t : threads) t.start();
    for (Thread t : threads) t.join();

    return successes.get() == expectedSuccesses;
  }

  public static void main(String[] args) throws Exception {
    int passed = 0, total = 3;

    boolean p1 = runCase(Arrays.asList("S0"), Arrays.asList(new Req("S0", "u1")), 1);
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList("S1"), Arrays.asList(new Req("S1", "u1"), new Req("S1", "u2"), new Req("S1", "u3")), 1);
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(Arrays.asList("S2", "S3"), Arrays.asList(new Req("S2", "u1"), new Req("S2", "u2"), new Req("S3", "u3"), new Req("S3", "u4")), 2);
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

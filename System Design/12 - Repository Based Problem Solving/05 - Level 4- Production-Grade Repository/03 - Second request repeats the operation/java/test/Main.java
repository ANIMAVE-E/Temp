import java.util.*;
import java.util.concurrent.*;

public class Main {
  static class Call { int orderId; double amount; String key; Call(int o, double a, String k) { orderId=o; amount=a; key=k; } }

  static boolean runCase(List<Call> calls, double expectedTotal) throws Exception {
    IdempotencyKeyStore keyStore = new IdempotencyKeyStore();
    PaymentService svc = new PaymentService(keyStore);

    int n = calls.size();
    keyStore.readBarrier = new CyclicBarrier(n);
    svc.midBarrier = new CyclicBarrier(n);

    Thread[] threads = new Thread[n];
    for (int i = 0; i < n; i++) {
      final Call c = calls.get(i);
      threads[i] = new Thread(() -> {
        try { svc.processPayment(c.orderId, c.amount, c.key); } catch (Exception e) { throw new RuntimeException(e); }
      });
    }
    for (Thread t : threads) t.start();
    for (Thread t : threads) t.join();

    return svc.totalCharged == expectedTotal;
  }

  public static void main(String[] args) throws Exception {
    int passed = 0, total = 3;

    boolean p1 = runCase(Arrays.asList(new Call(1,50,"k1")), 50);
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList(new Call(1,50,"k1"), new Call(1,50,"k1"), new Call(1,50,"k1")), 50);
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(Arrays.asList(new Call(2,30,"kA"), new Call(2,30,"kA"), new Call(3,20,"kB"), new Call(3,20,"kB")), 50);
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

import java.util.*;

public class Main {
  static class Call { int orderId; double amount; String key; Call(int o, double a, String k) { orderId=o; amount=a; key=k; } }

  static boolean runCase(List<Call> calls, double expectedTotal) {
    PaymentService svc = new PaymentService(new IdempotencyKeyStore());
    for (Call c : calls) svc.processPayment(c.orderId, c.amount, c.key);
    return svc.totalCharged == expectedTotal;
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(Arrays.asList(new Call(1,50,"k1")), 50);
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList(new Call(1,50,"k1"), new Call(1,50,"k1")), 50);
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(Arrays.asList(new Call(2,30,"k2"), new Call(2,30,"k2"), new Call(3,20,"k3")), 50);
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

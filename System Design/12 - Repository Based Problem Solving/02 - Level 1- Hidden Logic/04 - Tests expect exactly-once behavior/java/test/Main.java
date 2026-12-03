import java.util.*;

public class Main {
  static class Call { String userId, message, key; Call(String u, String m, String k) { userId=u; message=m; key=k; } }

  static boolean runCase(List<Call> calls, int expectedCount) {
    NotificationService svc = new NotificationService(new SentKeyStore());
    for (Call c : calls) svc.sendNotification(c.userId, c.message, c.key);
    return svc.sentCount == expectedCount;
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(Arrays.asList(new Call("u1","hi","k1")), 1);
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList(new Call("u1","hi","k1"), new Call("u1","hi","k1")), 1);
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(Arrays.asList(new Call("u2","hey","k2"), new Call("u2","hey","k2"), new Call("u3","yo","k3")), 2);
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

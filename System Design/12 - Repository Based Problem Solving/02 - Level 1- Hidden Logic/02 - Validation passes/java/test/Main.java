import java.util.*;

public class Main {
  static User attempt(RegistrationService svc, String email, String name) {
    try {
      return svc.register(email, name);
    } catch (RuntimeException e) {
      return null;
    }
  }

  static boolean runCase(List<String[]> attempts, int expectedCount) {
    UserRepository repo = new UserRepository();
    RegistrationService svc = new RegistrationService(repo);
    for (String[] a : attempts) attempt(svc, a[0], a[1]);
    return repo.users.size() == expectedCount;
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(Arrays.asList(new String[]{"a@x.com", "A"}, new String[]{"b@x.com", "B"}), 2);
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList(new String[]{"a@x.com", "A"}, new String[]{"a@x.com", "A2"}), 1);
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(Arrays.asList(new String[]{"a@x.com", "A"}, new String[]{"b@x.com", "B"}, new String[]{"a@x.com", "A2"}, new String[]{"a@x.com", "A3"}), 2);
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

public class Main {
  static boolean caseP1() {
    UserRepository repo = new UserRepository();
    EventBus bus = new EventBus();
    WelcomeEmailConsumer consumer = new WelcomeEmailConsumer(repo);
    bus.subscribe(consumer::handleEvent);
    UserService svc = new UserService(repo, bus);
    svc.registerUser("user1", "alice@example.com");
    return "alice@example.com".equals(repo.getEmail("user1"));
  }

  static boolean caseF1() {
    UserRepository repo = new UserRepository();
    EventBus bus = new EventBus();
    WelcomeEmailConsumer consumer = new WelcomeEmailConsumer(repo);
    bus.subscribe(consumer::handleEvent);
    UserService svc = new UserService(repo, bus);
    svc.registerUser("user1", "alice@example.com");
    return "alice@example.com".equals(consumer.getResult("user1"));
  }

  static boolean caseF2() {
    UserRepository repo = new UserRepository();
    EventBus bus = new EventBus();
    WelcomeEmailConsumer consumer = new WelcomeEmailConsumer(repo);
    bus.subscribe(consumer::handleEvent);
    UserService svc = new UserService(repo, bus);
    svc.registerUser("user2", "bob@example.com");
    return "bob@example.com".equals(consumer.getResult("user2"));
  }

  public static void main(String[] args) {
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

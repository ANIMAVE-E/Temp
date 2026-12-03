public class Main {
  static boolean caseP1() {
    OrderRepository repo = new OrderRepository();
    EventBus bus = new EventBus();
    ConsumerService consumer = new ConsumerService(repo);
    bus.subscribe(consumer::handleEvent);
    OrderService svc = new OrderService(repo, bus);
    svc.createOrder("order1");
    return repo.recordExists("order1");
  }

  static boolean caseF1() {
    OrderRepository repo = new OrderRepository();
    EventBus bus = new EventBus();
    ConsumerService consumer = new ConsumerService(repo);
    bus.subscribe(consumer::handleEvent);
    OrderService svc = new OrderService(repo, bus);
    svc.createOrder("order1");
    return "FOUND".equals(consumer.getResult("order1"));
  }

  static boolean caseF2() {
    OrderRepository repo = new OrderRepository();
    EventBus bus = new EventBus();
    ConsumerService consumer = new ConsumerService(repo);
    bus.subscribe(consumer::handleEvent);
    OrderService svc = new OrderService(repo, bus);
    svc.createOrder("order2");
    return "FOUND".equals(consumer.getResult("order2"));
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

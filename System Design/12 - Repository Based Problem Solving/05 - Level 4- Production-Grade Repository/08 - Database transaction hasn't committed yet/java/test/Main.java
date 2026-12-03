public class Main {
  static boolean caseP1() {
    ReservationRepository repo = new ReservationRepository();
    EventBus bus = new EventBus();
    ShippingConsumer consumer = new ShippingConsumer(repo);
    bus.subscribe(consumer::handleEvent);
    ReservationService svc = new ReservationService(repo, bus);
    svc.reserveStock("res1", "SKU-1");
    return "SKU-1".equals(repo.getSku("res1"));
  }

  static boolean caseF1() {
    ReservationRepository repo = new ReservationRepository();
    EventBus bus = new EventBus();
    ShippingConsumer consumer = new ShippingConsumer(repo);
    bus.subscribe(consumer::handleEvent);
    ReservationService svc = new ReservationService(repo, bus);
    svc.reserveStock("res1", "SKU-1");
    return "SKU-1".equals(consumer.getResult("res1"));
  }

  static boolean caseF2() {
    ReservationRepository repo = new ReservationRepository();
    EventBus bus = new EventBus();
    ShippingConsumer consumer = new ShippingConsumer(repo);
    bus.subscribe(consumer::handleEvent);
    ReservationService svc = new ReservationService(repo, bus);
    svc.reserveStock("res2", "SKU-2");
    return "SKU-2".equals(consumer.getResult("res2"));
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

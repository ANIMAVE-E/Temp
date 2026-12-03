public class Main {
  static boolean caseP1() {
    EventRepository repo = new EventRepository();
    EventService svc = new EventService(repo);
    String result = svc.notifyOrderCompletion("order1", "CONFIRMED");
    return "COMPLETED".equals(result) && "COMPLETED".equals(repo.getLastEvent("order1"));
  }

  static boolean caseF1() {
    EventRepository repo = new EventRepository();
    EventService svc = new EventService(repo);
    String result = svc.notifyOrderCompletion("order2", "CANCELLED");
    return "CANCELLED".equals(result) && "CANCELLED".equals(repo.getLastEvent("order2"));
  }

  static boolean caseF2() {
    EventRepository repo = new EventRepository();
    EventService svc = new EventService(repo);
    String result = svc.notifyOrderCompletion("order3", "CANCELLED");
    return "CANCELLED".equals(result) && "CANCELLED".equals(repo.getLastEvent("order3"));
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

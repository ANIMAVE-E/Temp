import java.util.*;

public class Main {
  static boolean runCase(List<String> preReserved, List<String> requestTickets, String expectedResult, Map<String, Boolean> expectedAvailability) {
    TicketRepository repo = new TicketRepository();
    for (String t : preReserved) repo.reserve(t);
    ReservationService svc = new ReservationService(repo);
    String result = svc.reserveTickets(requestTickets);
    if (!result.equals(expectedResult)) return false;
    for (Map.Entry<String, Boolean> e : expectedAvailability.entrySet()) {
      if (repo.isAvailable(e.getKey()) != e.getValue()) return false;
    }
    return true;
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    Map<String, Boolean> exp1 = new LinkedHashMap<>();
    exp1.put("t1", false); exp1.put("t2", false); exp1.put("t3", false);
    boolean p1 = runCase(Arrays.asList(), Arrays.asList("t1","t2","t3"), "RESERVED", exp1);
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    Map<String, Boolean> exp2 = new LinkedHashMap<>();
    exp2.put("t1", true); exp2.put("t2", true); exp2.put("t3", false);
    boolean f1 = runCase(Arrays.asList("t3"), Arrays.asList("t1","t2","t3"), "FAILED", exp2);
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    Map<String, Boolean> exp3 = new LinkedHashMap<>();
    exp3.put("t1", true); exp3.put("t2", true); exp3.put("t3", true); exp3.put("t4", false);
    boolean f2 = runCase(Arrays.asList("t4"), Arrays.asList("t1","t2","t3","t4"), "FAILED", exp3);
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

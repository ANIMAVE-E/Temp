import java.util.*;

public class Main {
  static boolean runCase(List<String> preReserved, List<String> requestRooms, String expectedResult, Map<String, Boolean> expectedAvailability) {
    RoomRepository repo = new RoomRepository();
    for (String r : preReserved) repo.reserve(r);
    BookingService svc = new BookingService(repo);
    String result = svc.bookRooms(requestRooms);
    if (!result.equals(expectedResult)) return false;
    for (Map.Entry<String, Boolean> e : expectedAvailability.entrySet()) {
      if (repo.isAvailable(e.getKey()) != e.getValue()) return false;
    }
    return true;
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    Map<String, Boolean> exp1 = new LinkedHashMap<>();
    exp1.put("r1", false); exp1.put("r2", false); exp1.put("r3", false);
    boolean p1 = runCase(Arrays.asList(), Arrays.asList("r1","r2","r3"), "RESERVED", exp1);
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    Map<String, Boolean> exp2 = new LinkedHashMap<>();
    exp2.put("r1", true); exp2.put("r2", true); exp2.put("r3", false);
    boolean f1 = runCase(Arrays.asList("r3"), Arrays.asList("r1","r2","r3"), "FAILED", exp2);
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    Map<String, Boolean> exp3 = new LinkedHashMap<>();
    exp3.put("r1", true); exp3.put("r2", true); exp3.put("r3", true); exp3.put("r4", false);
    boolean f2 = runCase(Arrays.asList("r4"), Arrays.asList("r1","r2","r3","r4"), "FAILED", exp3);
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

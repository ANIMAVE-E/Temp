import java.util.*;

public class Main {
  static boolean runCase(String reservationId, List<ResourceModel> resources, String expectedResult, Map<String, Boolean> expectedAvailability) {
    ResourceRepository resourceRepo = new ResourceRepository();
    ReservationRepository reservationRepo = new ReservationRepository();
    for (ResourceModel r : resources) resourceRepo.reserve(r.id);
    reservationRepo.createReservation(reservationId, resources);
    CancellationService svc = new CancellationService(reservationRepo, resourceRepo);
    String result = svc.cancelReservation(reservationId);
    if (!result.equals(expectedResult)) return false;
    for (Map.Entry<String, Boolean> e : expectedAvailability.entrySet()) {
      if (resourceRepo.isAvailable(e.getKey()) != e.getValue()) return false;
    }
    return true;
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    Map<String, Boolean> exp1 = new LinkedHashMap<>();
    exp1.put("room1", true);
    boolean p1 = runCase("res1", Arrays.asList(new ResourceModel("room1","room")), "CANCELLED", exp1);
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    Map<String, Boolean> exp2 = new LinkedHashMap<>();
    exp2.put("room2", true); exp2.put("parking2", true); exp2.put("breakfast2", true);
    boolean f1 = runCase("res2", Arrays.asList(new ResourceModel("room2","room"), new ResourceModel("parking2","addon"), new ResourceModel("breakfast2","addon")), "CANCELLED", exp2);
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    Map<String, Boolean> exp3 = new LinkedHashMap<>();
    exp3.put("room3", true); exp3.put("parking3", true);
    boolean f2 = runCase("res3", Arrays.asList(new ResourceModel("room3","room"), new ResourceModel("parking3","addon")), "CANCELLED", exp3);
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

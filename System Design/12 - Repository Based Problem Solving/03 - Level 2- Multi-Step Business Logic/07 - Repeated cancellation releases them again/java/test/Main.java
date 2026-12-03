import java.util.*;

public class Main {
  static boolean caseP1() {
    ResourceRepository resourceRepo = new ResourceRepository();
    ReservationRepository reservationRepo = new ReservationRepository();
    resourceRepo.reserve("seat1");
    reservationRepo.createReservation("res1", Arrays.asList("seat1"));
    CancellationService svc = new CancellationService(reservationRepo, resourceRepo);
    String result = svc.cancelReservation("res1");
    return result.equals("CANCELLED") && resourceRepo.isAvailable("seat1");
  }

  static boolean caseF1() {
    ResourceRepository resourceRepo = new ResourceRepository();
    ReservationRepository reservationRepo = new ReservationRepository();
    resourceRepo.reserve("seat1");
    reservationRepo.createReservation("res1", Arrays.asList("seat1"));
    CancellationService svc = new CancellationService(reservationRepo, resourceRepo);
    svc.cancelReservation("res1");
    resourceRepo.reserve("seat1");
    String secondResult = svc.cancelReservation("res1");
    return secondResult.equals("ALREADY_CANCELLED") && !resourceRepo.isAvailable("seat1");
  }

  static boolean caseF2() {
    ResourceRepository resourceRepo = new ResourceRepository();
    ReservationRepository reservationRepo = new ReservationRepository();
    resourceRepo.reserve("seat2");
    resourceRepo.reserve("seat3");
    reservationRepo.createReservation("res2", Arrays.asList("seat2", "seat3"));
    CancellationService svc = new CancellationService(reservationRepo, resourceRepo);
    svc.cancelReservation("res2");
    resourceRepo.reserve("seat2");
    String secondResult = svc.cancelReservation("res2");
    return secondResult.equals("ALREADY_CANCELLED") && !resourceRepo.isAvailable("seat2");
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

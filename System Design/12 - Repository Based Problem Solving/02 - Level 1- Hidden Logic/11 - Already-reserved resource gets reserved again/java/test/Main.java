import java.util.*;

public class Main {
  static boolean runCase(List<SeatModel> seats, String seatId, String userId, String expected) {
    SeatRepository repo = new SeatRepository();
    for (SeatModel s : seats) repo.save(s);
    SeatService svc = new SeatService(repo);
    String result = svc.reserveSeat(seatId, userId);
    return result.equals(expected);
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(Arrays.asList(new SeatModel("s1","AVAILABLE",null)), "s1", "u1", "RESERVED");
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList(new SeatModel("s1","RESERVED","u1")), "s1", "u2", "INVALID_STATE");
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(new ArrayList<>(), "s1", "u1", "NOT_FOUND");
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

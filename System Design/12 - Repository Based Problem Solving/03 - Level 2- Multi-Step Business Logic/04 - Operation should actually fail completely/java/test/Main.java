import java.util.*;

public class Main {
  static boolean runCase(int balance, int cost, List<String> seatIds, String expectedResult, Map<String, Boolean> expectedAvailability) {
    SeatRepository seatRepo = new SeatRepository();
    WalletRepository wallet = new WalletRepository(balance);
    SeatService seatService = new SeatService(seatRepo);
    CheckoutService checkout = new CheckoutService(seatService, wallet);
    String result = checkout.checkout(seatIds, cost);
    if (!result.equals(expectedResult)) return false;
    for (Map.Entry<String, Boolean> e : expectedAvailability.entrySet()) {
      if (seatRepo.isAvailable(e.getKey()) != e.getValue()) return false;
    }
    return true;
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    Map<String, Boolean> exp1 = new LinkedHashMap<>();
    exp1.put("s1", false); exp1.put("s2", false);
    boolean p1 = runCase(100, 100, Arrays.asList("s1","s2"), "SUCCESS", exp1);
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    Map<String, Boolean> exp2 = new LinkedHashMap<>();
    exp2.put("s1", true); exp2.put("s2", true);
    boolean f1 = runCase(50, 100, Arrays.asList("s1","s2"), "PAYMENT_FAILED", exp2);
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    Map<String, Boolean> exp3 = new LinkedHashMap<>();
    exp3.put("s3", true); exp3.put("s4", true);
    boolean f2 = runCase(30, 100, Arrays.asList("s3","s4"), "PAYMENT_FAILED", exp3);
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

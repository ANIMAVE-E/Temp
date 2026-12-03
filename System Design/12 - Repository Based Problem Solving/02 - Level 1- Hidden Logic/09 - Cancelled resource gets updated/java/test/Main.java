import java.util.*;

public class Main {
  static boolean runCase(List<OrderModel> orders, String orderId, int newAmount, String expected) {
    OrderRepository repo = new OrderRepository();
    for (OrderModel o : orders) repo.save(o);
    OrderService svc = new OrderService(repo);
    String result = svc.updateOrder(orderId, newAmount);
    return result.equals(expected);
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(Arrays.asList(new OrderModel("o1","PENDING",100)), "o1", 150, "UPDATED");
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList(new OrderModel("o1","CANCELLED",100)), "o1", 150, "INVALID_STATE");
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(new ArrayList<>(), "o1", 150, "NOT_FOUND");
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

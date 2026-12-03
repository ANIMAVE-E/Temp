import java.util.*;

public class Main {
  static OrderProcessor buildProcessor(InventoryRepository[] outRepo) {
    InventoryRepository inventoryRepository = new InventoryRepository();
    outRepo[0] = inventoryRepository;
    PaymentService paymentService = new PaymentService(new PaymentRepository());
    InventoryService inventoryService = new InventoryService(inventoryRepository);
    OrderService orderService = new OrderService(new OrderRepository());
    EventService eventService = new EventService(new EventRepository());
    return new OrderProcessor(paymentService, inventoryService, orderService, eventService);
  }

  static boolean caseP1() {
    InventoryRepository[] outRepo = new InventoryRepository[1];
    OrderProcessor processor = buildProcessor(outRepo);
    outRepo[0].setStock("sku1", 10);
    Map<String, String> result = processor.processOrder("order1", "sku1", 5, 100, true);
    return "SUCCESS".equals(result.get("paymentStatus")) && "RESERVED".equals(result.get("inventoryStatus"));
  }

  static boolean caseF1() {
    InventoryRepository[] outRepo = new InventoryRepository[1];
    OrderProcessor processor = buildProcessor(outRepo);
    outRepo[0].setStock("sku1", 10);
    Map<String, String> result = processor.processOrder("order1", "sku1", 5, 100, true);
    return "CONFIRMED".equals(result.get("orderStatus")) && "COMPLETED".equals(result.get("eventType"));
  }

  static boolean caseF2() {
    InventoryRepository[] outRepo = new InventoryRepository[1];
    OrderProcessor processor = buildProcessor(outRepo);
    outRepo[0].setStock("sku2", 5);
    Map<String, String> first = processor.processOrder("order1", "sku2", 5, 100, true);
    Map<String, String> second = processor.processOrder("order2", "sku2", 5, 100, true);
    return "RESERVED".equals(first.get("inventoryStatus")) && "INSUFFICIENT_STOCK".equals(second.get("inventoryStatus"));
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

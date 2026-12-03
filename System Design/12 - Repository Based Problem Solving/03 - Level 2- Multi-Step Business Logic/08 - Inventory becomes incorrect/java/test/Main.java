import java.util.*;

public class Main {
  static boolean runCase(List<Map<String,Object>> script, String expectedProduct, int expectedQty) {
    InventoryRepository inventory = new InventoryRepository();
    OrderService orderService = new OrderService(inventory);
    Map<Integer, Integer> orderIds = new HashMap<>();
    for (Map<String,Object> op : script) {
      String opType = (String) op.get("op");
      if (opType.equals("SET")) inventory.setStock((String) op.get("product"), (int) op.get("qty"));
      if (opType.equals("CREATE")) orderIds.put((int) op.get("label"), orderService.createOrder((String) op.get("product"), (int) op.get("qty")));
      if (opType.equals("CANCEL")) orderService.cancelOrder(orderIds.get((int) op.get("label")));
    }
    return inventory.getStock(expectedProduct) == expectedQty;
  }

  static Map<String,Object> op(String opType, Object... kv) {
    Map<String,Object> m = new HashMap<>();
    m.put("op", opType);
    for (int i = 0; i < kv.length; i += 2) m.put((String) kv[i], kv[i+1]);
    return m;
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(Arrays.asList(
      op("SET", "product","A","qty",100),
      op("CREATE", "label",1,"product","A","qty",30),
      op("CREATE", "label",2,"product","A","qty",20)
    ), "A", 50);
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList(
      op("SET", "product","A","qty",100),
      op("CREATE", "label",1,"product","A","qty",30),
      op("CREATE", "label",2,"product","A","qty",20),
      op("CANCEL", "label",1)
    ), "A", 80);
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(Arrays.asList(
      op("SET", "product","C","qty",200),
      op("CREATE", "label",1,"product","C","qty",50),
      op("CANCEL", "label",1),
      op("CREATE", "label",2,"product","C","qty",30)
    ), "C", 170);
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}

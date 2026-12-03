import java.util.*;

class OrderService {
  InventoryRepository inventoryRepository;
  Map<Integer, Order> orders = new HashMap<>();
  int nextId = 1;

  OrderService(InventoryRepository inventoryRepository) {
    this.inventoryRepository = inventoryRepository;
  }

  int createOrder(String productId, int qty) {
    inventoryRepository.reduceStock(productId, qty);
    int id = nextId++;
    orders.put(id, new Order(id, productId, qty));
    return id;
  }

  boolean cancelOrder(int orderId) {
    Order order = orders.get(orderId);
    if (order == null || order.status.equals("CANCELLED")) return false;
    order.status = "CANCELLED";
    return true;
  }
}
